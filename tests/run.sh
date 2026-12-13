# Local tests for bashrc.sh. Run from anywhere: bash tests/run.sh
# Each test sources bashrc.sh in a fresh shell with a temporary HOME,
# without reading ~/.bashrc, and with hostname, uname, ssh-add and
# ssh-agent replaced by stubs. Exits non-zero if any test fails.

set -u

REPO="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
TMP_HOME="$(mktemp -d)"
trap 'rm -rf -- "$TMP_HOME"' EXIT

# A machine layer that exists in the repo, used as the "known host"
KNOWN_HOST="$(cd "$REPO/layers" && ls -d [!0-9]*/ 2>/dev/null | head -1)"
KNOWN_HOST="${KNOWN_HOST%/}"

PASS=0
FAIL=0

# Colours only when printing to a terminal
if [ -t 1 ]; then
  GREEN=$'\033[32m'; RED=$'\033[31m'; RESET=$'\033[0m'
else
  GREEN=""; RED=""; RESET=""
fi

# run_shell MODE HOST UNAME BODY
#   MODE is "i" for interactive, "n" for non-interactive.
#   BODY runs after the stubs are defined; $REPO is available inside it.
run_shell() {
  local mode="$1" host="$2" uname_s="$3" body="$4" flags=""
  [ "$mode" = i ] && flags="--norc -i"
  local stubs="
    hostname() { echo '$host'; }
    uname()    { echo '$uname_s'; }
    ssh-add()  { echo ssh-add >> \"\$HOME/calls\"; return 0; }
    ssh-agent(){ echo ssh-agent >> \"\$HOME/calls\"; return 0; }
  "
  rm -f -- "$TMP_HOME/calls"
  HOME="$TMP_HOME" REPO="$REPO" PATH="/usr/bin:/bin" \
    bash $flags -c "$stubs $body" 2>/dev/null
}

check() {
  local name="$1" expected="$2" actual="$3"
  if [ "$expected" = "$actual" ]; then
    PASS=$((PASS + 1)); echo "${GREEN}PASS${RESET}  $name"
  else
    FAIL=$((FAIL + 1)); echo "${RED}FAIL${RESET}  $name"
    echo "      expected: [$expected]"
    echo "      actual:   [$actual]"
  fi
}

SRC='. "$REPO/bashrc.sh"'

#════════════════════════════  Non-interactive  ════════════════════════════

check "non-interactive: prints nothing" "" \
  "$(run_shell n "$KNOWN_HOST" MINGW64_NT "$SRC")"

check "non-interactive: no aliases" "0" \
  "$(run_shell n "$KNOWN_HOST" MINGW64_NT "$SRC; alias | wc -l | tr -d ' '")"

check "non-interactive: ssh not called" "none" \
  "$(run_shell n "$KNOWN_HOST" MINGW64_NT "$SRC; cat \"\$HOME/calls\" 2>/dev/null || echo none")"

check "non-interactive: anyshell functions defined" "function" \
  "$(run_shell n "$KNOWN_HOST" MINGW64_NT "$SRC; type -t path_append")"

check "non-interactive: machine PATH entry added once after 3 loads" "1" \
  "$(run_shell n "$KNOWN_HOST" MINGW64_NT "$SRC; $SRC; $SRC; echo \"\$PATH\" | tr : '\n' | grep -c claude-wd/coding")"

check "non-interactive: no leftover variables" "0" \
  "$(run_shell n "$KNOWN_HOST" MINGW64_NT "$SRC; set | grep -c '^__bazrc\|^__this'")"

#════════════════════════════  Interactive  ════════════════════════════

check "interactive: aliases loaded" "yes" \
  "$(run_shell i "$KNOWN_HOST" MINGW64_NT "$SRC >/dev/null; [ \$(alias | wc -l) -gt 0 ] && echo yes")"

check "interactive: no leftover variables" "0" \
  "$(run_shell i "$KNOWN_HOST" MINGW64_NT "$SRC >/dev/null; set | grep -c '^__bazrc\|^__this'")"

check "interactive: known host and Windows" \
  "Machine layer: $KNOWN_HOST|OS layer: windows" \
  "$(run_shell i "$KNOWN_HOST" MINGW64_NT "$SRC" | grep 'layer:' | paste -sd'|')"

check "interactive: host with domain matches short name" \
  "Machine layer: $KNOWN_HOST" \
  "$(run_shell i "$KNOWN_HOST.corp.local" MINGW64_NT "$SRC" | grep 'Machine layer:')"

check "interactive: Linux" "OS layer: linux" \
  "$(run_shell i "$KNOWN_HOST" Linux "$SRC" | grep 'OS layer:')"

check "interactive: unknown host and OS" \
  "Machine layer: Not Found (nohost)|OS layer: Not Found (Darwin)" \
  "$(run_shell i nohost Darwin "$SRC" | grep 'layer:' | paste -sd'|')"

check "interactive: common layer loads for unknown host and OS" "yes" \
  "$(run_shell i nohost Darwin "$SRC >/dev/null; [ \$(alias | wc -l) -gt 0 ] && echo yes")"

#════════════════════════════  Summary  ════════════════════════════

echo
echo "$PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
