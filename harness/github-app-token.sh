#!/usr/bin/env bash
# Mint a one-hour installation token for a GitHub App, so an agent can act on
# GitHub under the app's identity instead of the person's.
#
# The app's private key is read from the macOS Keychain (stored base64-encoded)
# and never written to disk. Nothing is cached: every call mints a new token.
#
# Usage:
#   github-app-token.sh token            print a token (for GH_TOKEN)
#   github-app-token.sh gh <args>        run gh as the app
#   github-app-token.sh git-credential   act as a git credential helper
#   github-app-token.sh wire <repo-dir> <app-slug> <client-id> <installation-id> [keychain-service]
#                                        make one clone commit, push and run gh as the app
#
# Settings, from the environment or from git config (section "githubapp"):
#   GITHUB_APP_CLIENT_ID          githubapp.clientId         the app's Client ID
#   GITHUB_APP_INSTALLATION_ID    githubapp.installationId   its installation id
#   GITHUB_APP_KEYCHAIN_SERVICE   githubapp.keychainService  Keychain item name
set -euo pipefail

setting() {
  local env_name="$1" git_key="$2" value="${!1:-}"
  if [ -z "$value" ]; then
    value="$(git config --get "githubapp.$git_key" 2>/dev/null || true)"
  fi
  if [ -z "$value" ]; then
    echo "github-app-token: missing $env_name (or git config githubapp.$git_key)" >&2
    exit 1
  fi
  printf '%s' "$value"
}

b64url() { openssl base64 -A | tr '+/' '-_' | tr -d '='; }

mint() {
  local client installation service now header payload unsigned signature response token
  client="$(setting GITHUB_APP_CLIENT_ID clientId)"
  installation="$(setting GITHUB_APP_INSTALLATION_ID installationId)"
  service="$(setting GITHUB_APP_KEYCHAIN_SERVICE keychainService)"

  now="$(date +%s)"
  header="$(printf '{"alg":"RS256","typ":"JWT"}' | b64url)"
  payload="$(printf '{"iat":%d,"exp":%d,"iss":"%s"}' "$((now - 60))" "$((now + 540))" "$client" | b64url)"

  # The text to sign is not secret; the key goes to openssl on standard input.
  unsigned="$(mktemp "${TMPDIR:-/tmp}/github-app-token.XXXXXX")"
  # shellcheck disable=SC2064  # expand the path now: the variable is local to this function
  trap "rm -f '$unsigned'" EXIT
  printf '%s.%s' "$header" "$payload" >"$unsigned"
  signature="$(security find-generic-password -s "$service" -w | base64 -d |
    openssl dgst -sha256 -sign /dev/stdin -binary "$unsigned" | b64url)"

  response="$(curl -sS -X POST \
    -H "Authorization: Bearer $header.$payload.$signature" \
    -H "Accept: application/vnd.github+json" \
    "https://api.github.com/app/installations/$installation/access_tokens")"
  token="$(printf '%s' "$response" | jq -r '.token // empty')"
  if [ -z "$token" ]; then
    echo "github-app-token: GitHub refused: $(printf '%s' "$response" | jq -r '.message // "unknown error"')" >&2
    exit 1
  fi
  printf '%s' "$token"
}

case "${1:-}" in
  token)
    mint
    echo
    ;;
  git-credential)
    # git calls the helper with get, store or erase; only get needs an answer.
    if [ "${2:-}" = "get" ]; then
      token="$(mint)"
      printf 'username=x-access-token\npassword=%s\n' "$token"
    fi
    ;;
  gh)
    # Run gh as the app: github-app-token.sh gh pr create ...
    shift
    GH_TOKEN="$(mint)" exec gh "$@"
    ;;
  wire)
    # Make one clone act as the app: commits, pushes and `git agent-gh`.
    # github-app-token.sh wire <repo-dir> <app-slug> <client-id> <installation-id> [keychain-service]
    if [ "$#" -lt 5 ]; then
      echo "usage: github-app-token.sh wire <repo-dir> <app-slug> <client-id> <installation-id> [keychain-service]" >&2
      exit 2
    fi
    repo="$2" slug="$3" client="$4" installation="$5" service="${6:-$3-private-key}"
    self="$(cd "$(dirname "$0")" && pwd)/$(basename "$0")"
    bot_id="$(curl -sS "https://api.github.com/users/$slug%5Bbot%5D" | jq -r '.id // empty')"
    if [ -z "$bot_id" ]; then
      echo "github-app-token: no bot user found for app $slug" >&2
      exit 1
    fi
    # Tokens work over HTTPS only, so an SSH remote is rewritten.
    url="$(git -C "$repo" remote get-url origin | sed -E 's#^git@github\.com:#https://github.com/#')"
    git -C "$repo" config --local remote.origin.url "$url"
    git -C "$repo" config --local githubapp.clientId "$client"
    git -C "$repo" config --local githubapp.installationId "$installation"
    git -C "$repo" config --local githubapp.keychainService "$service"
    git -C "$repo" config --local user.name "$slug[bot]"
    git -C "$repo" config --local user.email "$bot_id+$slug[bot]@users.noreply.github.com"
    # An empty value drops the system helpers, which would store the short-lived token.
    git -C "$repo" config --local --replace-all credential.helper ""
    git -C "$repo" config --local --add credential.helper "!$self git-credential"
    git -C "$repo" config --local alias.agent-gh "!$self gh"
    echo "wired $repo as $slug[bot]"
    ;;
  *)
    echo "usage: github-app-token.sh token | gh <args> | wire <repo-dir> ... | git-credential <get|store|erase>" >&2
    exit 2
    ;;
esac
