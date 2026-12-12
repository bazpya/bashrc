mkcd() {
  [ "$#" -eq 1 ] || { echo "usage: mkcd DIR" >&2; return 2; }
  mkdir -p -- "$1" &&
  cd -P -- "$1"
}

# Appends DIR to PATH unless it is already there.
path_append() {
  [ "$#" -eq 1 ] || { echo "usage: path_append DIR" >&2; return 2; }
  case ":$PATH:" in
    *":$1:"*) ;;
    *) export PATH="$PATH:$1" ;;
  esac
}

# Succeeds if an ssh-agent is reachable via the current SSH_AUTH_SOCK.
is_ssh_agent_running() {
  # ssh-add -l exits 2 when it cannot reach an agent (1 only means no keys)
  ssh-add -l >/dev/null 2>&1
  [ "$?" -ne 2 ]
}

# Makes sure an ssh-agent is reachable, reusing one socket across terminals,
# then adds each given key unless it is already loaded.
baz_ssh_agent() {
  [ "$#" -ge 1 ] || { echo "usage: baz_ssh_agent KEY..." >&2; return 2; }

  if ! is_ssh_agent_running; then
    export SSH_AUTH_SOCK="$HOME/.ssh/agent.sock"
    if ! is_ssh_agent_running; then
      rm -f -- "$SSH_AUTH_SOCK"   # stale socket left after a reboot
      eval "$(ssh-agent -s -a "$SSH_AUTH_SOCK")" >/dev/null || return 1
      baz_echo "Started SSH agent."
    fi
  fi

  local key fp
  for key in "$@"; do
    fp="$(ssh-keygen -lf "$key" 2>/dev/null | awk '{print $2}')"
    if [ -n "$fp" ] && ssh-add -l 2>/dev/null | grep -qF -- "$fp"; then
      continue
    fi
    if ssh-add -- "$key" >/dev/null 2>&1; then
      baz_echo "Added SSH key: $key"
    else
      baz_echo "Failed to add SSH key: $key"
    fi
  done
}
