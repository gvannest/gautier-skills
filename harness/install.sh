#!/bin/bash
# Installs gautier-skills packs into non-Claude agent harnesses: Codex,
# OpenCode, Pi, Cursor, Gemini CLI, Delta, Freehand (and any agent the two tools
# below know).
# Claude Code keeps using the plugin marketplace; this is the path for the rest.
#
#   harness/install.sh [options] <profile|pack>...
#
#   <profile>   a name from cloud/profiles/ (notes, react-native, ...)
#   <pack>      a single pack name (design, diagrams, context7, ...)
#
#   -g, --global      install for the user instead of the current project
#   -a, --agents "x y" target agents (default: codex opencode pi cursor gemini-cli delta freehand)
#   -n, --dry-run     print the commands without running them
#   -h, --help        show this help
#
# Each part of a pack goes where every harness can read it:
#   skills  -> npx skills add      (vercel-labs/skills; .agents/skills or each
#                                   agent's own skills folder)
#   MCP     -> npx add-mcp         (neon-solutions/add-mcp; each agent's MCP config)
# The two npx tools don't know Delta and Freehand, so with -g the script itself
# links own skills into the personal skills folder each one reads
# (~/.agents/skills, also read by Claude Code and Codex, and ~/.freehand/skills).
# In a project, both read the skills other agents install in .agents/skills.
#
# With -g it also links global/AGENTS.md as the personal instructions of Claude
# Code, Codex, Delta and Freehand. Links point into this checkout: keep it in
# place, and run this again if it moves.
#
# Environment:
#   GAUTIER_SKILLS_SOURCE  where own packs come from (default gvannest/gautier-skills;
#                          set to a local checkout path to test unpushed changes)
#   SKILLS_CLI, ADD_MCP_CLI  npx package specs (default skills@latest, add-mcp@latest)

set -u

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OWN="${GAUTIER_SKILLS_SOURCE:-gvannest/gautier-skills}"
SKILLS_CLI="${SKILLS_CLI:-skills@latest}"
ADD_MCP_CLI="${ADD_MCP_CLI:-add-mcp@latest}"
AGENTS="codex opencode pi cursor gemini-cli delta freehand"
GLOBAL=""
DRY=""
NAMES=""

usage() { sed -n '2,/^$/p' "$0" | sed 's/^# \{0,1\}//'; }

while [ $# -gt 0 ]; do
  case "$1" in
    -g|--global) GLOBAL="-g" ;;
    -a|--agents) AGENTS="$2"; shift ;;
    -n|--dry-run) DRY=1 ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "unknown option: $1" >&2; usage >&2; exit 2 ;;
    *) NAMES="$NAMES $1" ;;
  esac
  shift
done
[ -n "$NAMES" ] || { usage >&2; exit 2; }

# Opt out of both tools' anonymous usage telemetry.
export DISABLE_TELEMETRY=1 DO_NOT_TRACK=1

FAILED=""
run() {
  echo "+ $*"
  [ -n "$DRY" ] && return 0
  "$@" || { echo "  failed: $*" >&2; FAILED="$FAILED|$*"; }
}

# Flags for the npx tools, minus the agents they don't know.
agent_flags() {
  for a in $AGENTS; do
    case "$a" in delta|freehand) ;; *) printf -- '-a\n%s\n' "$a" ;; esac
  done
}

# link <source> <target>   never replaces a real file or folder
link() {
  if [ -e "$2" ] && [ ! -L "$2" ]; then
    echo "  $2 exists and is not a link: move it away first" >&2
    FAILED="$FAILED|link $2"; return
  fi
  echo "+ link $2 -> $1"
  [ -n "$DRY" ] && return
  mkdir -p "$(dirname "$2")" && ln -sfn "$1" "$2" || FAILED="$FAILED|link $2"
}

link_instructions() {
  local target
  for target in "$HOME/.claude/CLAUDE.md" "${CODEX_HOME:-$HOME/.codex}/AGENTS.md" \
                "$HOME/.config/delta/AGENTS.md" "${FREEHAND_HOME:-$HOME/.freehand}/AGENTS.md"; do
    link "$ROOT/global/AGENTS.md" "$target"
  done
}

# link_skills <folder> <skill>...   link own skills from this checkout
link_skills() {
  local dest="$1" name dir; shift
  for name in "$@"; do
    for dir in "$ROOT"/plugins/*/skills/"$name"; do
      [ -f "$dir/SKILL.md" ] || continue
      link "$dir" "$dest/$name"
    done
  done
}

# skills <source> <skill>...   ('*' = every skill the source holds)
skills() {
  local src="$1"; shift
  if [ -n "$GLOBAL" ] && [ "$src" = "$OWN" ]; then
    case " $AGENTS " in *" delta "*) link_skills "$HOME/.agents/skills" "$@" ;; esac
    case " $AGENTS " in *" freehand "*) link_skills "${FREEHAND_HOME:-$HOME/.freehand}/skills" "$@" ;; esac
  fi
  local flags=(); while IFS= read -r f; do flags+=("$f"); done < <(agent_flags)
  [ ${#flags[@]} -gt 0 ] || { echo "  skills from $src: npx skills skipped, it doesn't know $AGENTS"; return 0; }
  run npx -y "$SKILLS_CLI" add "$src" --skill "$@" "${flags[@]}" $GLOBAL -y
}

# mcp <name> <url-or-command> [extra add-mcp flags]
mcp() {
  local name="$1" target="$2"; shift 2
  local flags=(); while IFS= read -r f; do flags+=("$f"); done < <(agent_flags)
  [ ${#flags[@]} -gt 0 ] || { echo "  MCP server $name: skipped for $AGENTS"; return 0; }
  run npx -y "$ADD_MCP_CLI" "$target" --name "$name" "$@" "${flags[@]}" $GLOBAL -y
}

# What each pack becomes outside Claude Code. Keep in step with
# .claude-plugin/marketplace.json and the bundles in plugins/*/plugin.json.
install_pack() {
  case "$1" in
    design)  skills "$OWN" engineering-design feature-design-approach gardening gautier-implement-feature agent-text-audit pull-request ;;
    react)   skills "$OWN" react-best-practices ;;
    diagrams) skills "$OWN" diagrams ;;
    pocock)  skills mattpocock/skills '*' ;;
    railway) skills https://github.com/railwayapp/railway-skills/tree/main/plugins/railway '*' ;;
    security) skills trailofbits/skills-curated openai-security-best-practices openai-security-ownership-map ;;
    security-audit) skills cloudflare/security-audit-skill security-audit ;;
    callstack) skills callstackincubator/agent-skills \
                 create-react-native-library react-native-best-practices react-native-tv-best-practices \
                 react-navigation upgrading-react-native assess-react-native-migration \
                 react-native-brownfield-migration github-actions react-native-testing ;;
    vercel)  skills vercel-labs/agent-skills vercel-react-best-practices vercel-composition-patterns web-design-guidelines ;;
    vercel-react-native) skills vercel-labs/agent-skills vercel-react-native-skills vercel-composition-patterns ;;
    nextjs)  skills https://github.com/vercel/next.js/tree/canary/skills '*' ;;
    impeccable) skills pbakaus/impeccable impeccable ;;
    ibelick) skills ibelick/skills '*' ;;
    pstack)  skills https://github.com/cursor/plugins/tree/main/pstack/skills '*' ;;
    modern-web) skills GoogleChrome/modern-web-guidance modern-web-guidance chrome-extensions ;;
    postgres)
      skills timescale/pg-aiguide '*'
      mcp pg-aiguide "https://mcp.tigerdata.com/docs?disable_mcp_skills=1" ;;
    context7) mcp context7 https://mcp.context7.com/mcp ;;
    # add-mcp can't reference a token env var for these agents, so it would
    # write a server with no auth. Leave GitHub to each agent's own setup.
    github)  echo "  github: skipped; add GitHub's MCP server (https://api.githubcopilot.com/mcp/) with your agent's own token setting" ;;
    playwright) mcp playwright "npx @playwright/mcp@latest" ;;
    *) echo "unknown pack: $1" >&2; FAILED="$FAILED|unknown pack $1" ;;
  esac
}

# Expand profile names into packs; anything else is taken as a pack name.
PACKS=""
for n in $NAMES; do
  if [ -f "$ROOT/cloud/profiles/$n.env" ]; then
    PACKS_BEFORE="${PACKS}"; PACKS=""
    . "$ROOT/cloud/profiles/$n.env"
    PACKS="$PACKS_BEFORE $PACKS"
  else
    PACKS="$PACKS $n"
  fi
done
PACKS="$(echo $PACKS | tr ' ' '\n' | awk 'NF && !seen[$0]++' | tr '\n' ' ')"
echo "== packs: $PACKS| agents: $AGENTS | scope: $([ -n "$GLOBAL" ] && echo global || echo project)"

[ -n "$GLOBAL" ] && link_instructions
for p in $PACKS; do install_pack "$p"; done

if [ -n "$FAILED" ]; then
  echo "== done with failures:"; echo "$FAILED" | tr '|' '\n' | sed '/^$/d;s/^/  /'
  exit 1
fi
echo "== done"
