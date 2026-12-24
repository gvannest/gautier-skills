# gautier-skills

My agent skills, published as a Claude Code plugin marketplace. Each skill set is a pack, and each project turns on only the packs it needs. For Codex, OpenCode, Pi, Cursor, Gemini CLI, Delta and Freehand, use the installer described in [Other harnesses](#other-harnesses).

## Packs

Own skills:

| Pack | Skills |
|---|---|
| `design` | engineering-design, feature-design-approach, gardening, gautier-implement-feature, agent-text-audit, pull-request |
| `react` | react-best-practices |
| `mermaid` | mermaid-diagrams, plus a diagrams-first rule (see below) |

Third-party skills, always fetched from their authors (nothing is copied here):

| Pack | What it pulls in | Extra marketplace to declare |
|---|---|---|
| `pocock` | `mattpocock-skills@claude-plugins-official` | none |
| `railway` | `railway@claude-plugins-official` | none |
| `security` | `openai-security-best-practices`, `openai-security-ownership-map` from Trail of Bits | `skills-curated` → `trailofbits/skills-curated` |
| `security-audit` | Cloudflare's `security-audit` skill from `cloudflare/security-audit-skill/skills`: diff review per pull request, incremental and full source-first audits, threat model drafts. Needs Node 18+ and git; a full audit starts many agents and costs about $15-50 per service | none |
| `callstack` | Callstack's building, migrating and testing React Native plugins | `callstack-agent-skills` → `callstackincubator/agent-skills` |
| `playwright` | `playwright@claude-plugins-official` (Microsoft's Playwright MCP server) | none |
| `vercel` | Vercel's web skills: react-best-practices (React/Next.js performance), composition-patterns, web-design-guidelines | none |
| `vercel-react-native` | Vercel's react-native-skills, composition-patterns | none |
| `nextjs` | Official Next.js workflow skills from `vercel/next.js/skills`: cache components and partial prefetching (adoption + optimizer), bundle optimizer, dev loop | none |
| `impeccable` | `impeccable@impeccable` (Paul Bakaus's frontend design skill) | `impeccable` → `pbakaus/impeccable` |
| `ibelick` | `skills@ibelick` (Julien Thibeaut's UI and product-media skills: extract-taste, refine-taste, create-canvas, component-canvas, create-design-md, improve-ui, baseline-ui, fixing-accessibility, fixing-metadata, fixing-motion-performance, device-frames, filming-software, photographing-software, session-reels, ui-skills-root) | `ibelick` → `ibelick/skills` |
| `pstack` | `pstack@cursor-plugins` (Lauren Tan's workflow + engineering-principle skills and agents) | `cursor-plugins` → `cursor/plugins` |
| `modern-web` | `modern-web-guidance@googlechrome` (Google Chrome's Modern Web Guidance: modern HTML/CSS/client-side JS patterns fetched on demand through `npx modern-web-guidance`, plus a Chrome extensions skill) | `googlechrome` → `GoogleChrome/modern-web-guidance` |
| `github` | `github@claude-plugins-official` (GitHub MCP server, needs `GITHUB_PERSONAL_ACCESS_TOKEN`) | none |
| `context7` | Upstash Context7 MCP server (up-to-date library docs) at `https://mcp.context7.com/mcp`. Sends `CONTEXT7_API_KEY` when set (higher rate limits), anonymous otherwise. Declared here rather than depending on `context7@claude-plugins-official`, whose URL requires an OAuth sign-in | none |
| `postgres` | Timescale's pg-aiguide `postgres` router skill (its topics load on demand: table design, migrations, schema exploration, hybrid and vector search, TimescaleDB, PostGIS) + docs search MCP server (`mcp.tigerdata.com`) | none |

### Diagrams-first rule

The `mermaid` pack also carries a `SessionStart` hook ([`plugins/mermaid/hooks/`](plugins/mermaid/hooks/)) that tells the agent to answer concisely in clear, correct sentences, and to explain with diagrams first, using text only to support them. Short facts, code changes and yes/no answers are the exceptions. The agent draws SVG diagrams with the visualize tools (`read_me`, then `show_widget`), and falls back to a Mermaid block plus the `mermaid-diagrams` skill only when that tool is absent, as in cloud sessions, the bare CLI or evals. The rule also makes the agent pick the diagram shape from the question (sequence for interactions, state for lifecycles, Gantt for schedules, ER for data models, and so on) instead of drawing a flowchart by default.

| Hook | When | What it injects |
|---|---|---|
| `SessionStart` | startup, resume, `/clear`, after compaction | the full rule |

The pack is enabled at user scope on the laptop, so the rule applies in every local repo. Every core cloud profile includes `mermaid`. SVG diagrams render inline only where the visualize tools exist (the desktop app and claude.ai), and the Mermaid fallback shows up as raw source in a plain terminal, so the rule suits those clients better than the bare CLI.

An eval suite in [`plugins/mermaid/evals/`](plugins/mermaid/evals/) checks both sides of the rule through the Mermaid fallback (the evals run without the visualize tools): an explanation gets a Mermaid block, while a short fact, a yes/no answer, a commit message and a code edit don't. Two more cases check the type choice: an OAuth login gets a `sequenceDiagram`, a migration plan a `gantt`. Rerun it after changing the rule:

```bash
claude plugin eval plugins/mermaid -j 8
```

Each case runs with and without the pack. Expect every case at 1.00 with the pack, and `explanation` at 0.00 without it: that gap is the hooks at work.

## Adding a pack

| The author publishes | Add to this repo |
|---|---|
| A Claude plugin in their own marketplace | A bundle: `plugins/<pack>/.claude-plugin/plugin.json` with `dependencies: [{name, marketplace}]`, an entry in `marketplace.json`, and their marketplace name in `allowCrossMarketplaceDependenciesOn` |
| Skill folders only | A `marketplace.json` entry with a `git-subdir` source pointing at their folder |
| Your own skill | The skill folder under `plugins/<pack>/skills/` |

Then run `claude plugin validate .`, push, and add a `cloud/profiles/<pack>.env` if cloud sessions need it.

MCP servers travel the same way: a plugin can carry them (as `github`, `playwright` and `postgres` do), or a pack can hold just a `.mcp.json`.

A bundle installs its dependencies only when their marketplace is known, so declare the extra marketplace in the same settings file.

## Use in a project

Add to the project's `.claude/settings.json`, keeping only the packs it needs:

```json
{
  "extraKnownMarketplaces": {
    "gautier-skills": {
      "source": { "source": "github", "repo": "gvannest/gautier-skills" }
    },
    "skills-curated": {
      "source": { "source": "github", "repo": "trailofbits/skills-curated" }
    }
  },
  "enabledPlugins": {
    "design@gautier-skills": true,
    "mermaid@gautier-skills": true,
    "security@gautier-skills": true
  }
}
```

Claude Code offers to install the packs once you trust the folder. Skills appear with their pack as a prefix, such as `/design:engineering-design`.

Or install one by hand:

```bash
claude plugin marketplace add gvannest/gautier-skills
claude plugin install design@gautier-skills --scope project
```

## Updating

Packs don't pin a `version`, so each push to `main` is a new version.

- **Local**: add `"autoUpdate": true` to each marketplace under `extraKnownMarketplaces`, and Claude Code updates packs in the background, applied on `/reload-plugins` or the next session. To update right away: `claude plugin marketplace update gautier-skills`, then `claude plugin update <pack>@gautier-skills --scope <scope>`.
- **Cloud**: see [cloud/README.md](cloud/README.md#when-a-profile-changes). Environments pick up new commits when their setup reruns.

## Secrets for MCP packs

Packs reference keys by variable name only; values never go in this repo.

| Variable | Pack | Laptop | Cloud |
|---|---|---|---|
| `CONTEXT7_API_KEY` (optional) | context7 | `env` block of `~/.claude/settings.json` | environment's **Environment variables** |
| `GITHUB_PERSONAL_ACCESS_TOKEN` | github | `env` block of `~/.claude/settings.json` | not used in cloud |

The desktop app doesn't read shell files like `.zshrc`, so put laptop values in `~/.claude/settings.json`.

## Other harnesses

[`harness/install.sh`](harness/install.sh) installs packs into Codex, OpenCode, Pi, Cursor, Gemini CLI, Delta and Freehand. It uses the same profile names as cloud ([`cloud/profiles/`](cloud/profiles/)) or single pack names, and works per project by default:

```bash
git clone https://github.com/gvannest/gautier-skills.git ~/gautier-skills
cd ~/code/my-app
~/gautier-skills/harness/install.sh react-nextjs design
```

Each part of a pack goes where those harnesses read it:

| Pack part | Tool | Lands in (project scope) |
|---|---|---|
| Skills, own and upstream | [`npx skills`](https://github.com/vercel-labs/skills) | `.agents/skills/` (all of them read it), plus `skills-lock.json` |
| MCP servers (`context7`, `postgres`, `playwright`) | [`npx add-mcp`](https://github.com/neon-solutions/add-mcp) | `.codex/config.toml`, `opencode.jsonc`, `.pi/mcp.json`, `.cursor/mcp.json`, `.gemini/settings.json` |
| Answer-style and diagrams-first rules (`mermaid`) | the script itself | a marked block in `AGENTS.md` and `GEMINI.md`, replaced on rerun |

Options: `-g` installs for the user instead of the project (skills in `~/.agents/skills`, the rule in each agent's global instructions file; Cursor has none, so paste it into its settings). `-a "codex pi"` limits the agents. `-n` prints the commands without running them. With `-g`, Delta gets the rule (`~/.config/delta/AGENTS.md`) and own skills (`~/.agents/skills/`), and Freehand gets the rule (`~/.freehand/AGENTS.md`) and own skills (`~/.freehand/skills/`). Codex also reads `~/.agents/skills/`, and so does Claude Code where `~/.claude/skills` links to it, so a skill they already have from a plugin is listed twice there. `GAUTIER_SKILLS_SOURCE=~/gautier-skills` installs own packs from a local checkout, to try unpushed changes.

Bundles are resolved to their upstream repos inside the script, so keep its `install_pack` table in step with `marketplace.json` when you add a pack. Update installed skills with `npx skills update`.

What doesn't carry over from Claude Code:

- **Hooks**: the other harnesses have no shared hook format, so the diagrams-first rule lives in `AGENTS.md` instead. It's read once at session start, with no reminder on every message.
- **Secrets in MCP configs**: `add-mcp` can't point these agents at an env var, so `context7` installs anonymous (lower rate limits), and `github` is skipped. Add GitHub's server with each agent's own token setting.
- **pstack agents**: only pstack's skills install.

Codex can also read the marketplace directly (`codex plugin marketplace add gvannest/gautier-skills`), but it ignores plugin `dependencies`, so bundle packs install empty that way. The installer covers them.

### Changing the answer-style and diagrams-first rules

[`plugins/mermaid/hooks/diagrams-first.sh`](plugins/mermaid/hooks/diagrams-first.sh) is the only file to edit. Then:

1. Commit and push.
2. Delta and Freehand: from this repository, run `harness/install.sh -g -a "delta freehand" mermaid`.
3. Claude Code: run `claude plugin marketplace update gautier-skills`, then `claude plugin update mermaid@gautier-skills`.
4. Codex: run `codex plugin marketplace upgrade gautier-skills`. Codex skips the hook until you trust it with `/hooks`, and asks again if the hook definition changes.

Start new sessions to pick up the change.

## License

MIT.
