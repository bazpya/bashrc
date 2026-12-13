# Entry point to load bash customisation scripts.
#
# Scripts live in layers, loaded in this order:
#   layers/00-common, layers/10-os-<windows|linux>, layers/<hostname>
# Each layer has two stages:
#   anyshell.d/     all shells, must print nothing
#   interactive.d/  interactive shells only

#════════════════════════════  Primary Defs - Begin  ════════════════════════════

# Every entry point needs these even before it loads peripheral scripts

script_dir() {
  local src="${BASH_SOURCE[1]:-}"
  [ -n "$src" ] || { echo "script_dir: must be called from a script" >&2; return 2; }
  CDPATH= cd -- "$(dirname -- "$src")" && pwd -P
}

baz_echo() {
  if [ -t 1 ]; then
    printf '\033[90m%s\033[0m\n' "$*"
  else
    printf '%s\n' "$*"
  fi
}

baz_warn() {
  if [ -t 1 ]; then
    printf '\033[33m%s\033[0m\n' "$*"
  else
    printf '%s\n' "$*"
  fi
}

#════════════════════════════  Primary Defs - End  ════════════════════════════

__this_dir="$(script_dir)"
__bazrc_host="$(hostname)"
__bazrc_host="${__bazrc_host%%.*}"   # short name, without any domain
__bazrc_uname="$(uname -s)"
case "$__bazrc_uname" in
    MINGW*|MSYS*|CYGWIN*) __bazrc_os=windows ;;
    Linux)                __bazrc_os=linux ;;
    *)                    __bazrc_os=other ;;
esac
__bazrc_layers="00-common 10-os-$__bazrc_os $__bazrc_host"

#════════════════════════════  Stage 1: All Shells - Begin  ════════════════════════════

for __bazrc_l in $__bazrc_layers; do
    for __bazrc_f in "$__this_dir/layers/$__bazrc_l/anyshell.d"/*.sh; do
        [ -r "$__bazrc_f" ] && . "$__bazrc_f"
    done
done

#════════════════════════════  Stage 1: All Shells - End  ════════════════════════════

#════════════════════════════  Stage 2: Interactive Only - Begin  ════════════════════════════

case $- in *i*)
    baz_echo "Running Mod layers from:"
    baz_echo "$__this_dir"

    if [ -d "$__this_dir/layers/$__bazrc_host" ]; then
        baz_echo "Machine layer: $__bazrc_host"
    else
        baz_warn "Machine layer: Not Found ($__bazrc_host)"
    fi

    if [ -d "$__this_dir/layers/10-os-$__bazrc_os" ]; then
        baz_echo "OS layer: $__bazrc_os"
    else
        baz_warn "OS layer: Not Found ($__bazrc_uname)"
    fi

    for __bazrc_l in $__bazrc_layers; do
        for __bazrc_f in "$__this_dir/layers/$__bazrc_l/interactive.d"/*.sh; do
            [ -r "$__bazrc_f" ] && . "$__bazrc_f"
        done
    done
    ;;
esac

#════════════════════════════  Stage 2: Interactive Only - End  ════════════════════════════

unset __this_dir __bazrc_host __bazrc_uname __bazrc_os __bazrc_layers __bazrc_l __bazrc_f
