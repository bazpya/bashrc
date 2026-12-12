# Entry point to load bash customisation scripts.
#
# Scripts live in profiles: profiles/00-common, then profiles/<hostname>.
# Each profile has two stages:
#   env.d/          all shells, must print nothing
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

#════════════════════════════  Primary Defs - End  ════════════════════════════

__this_dir="$(script_dir)"
__bazrc_host="$(hostname)"
__bazrc_profiles="00-common $__bazrc_host"

#════════════════════════════  Stage 1: All Shells - Begin  ════════════════════════════

for __bazrc_p in $__bazrc_profiles; do
    for __bazrc_f in "$__this_dir/profiles/$__bazrc_p/env.d"/*.sh; do
        [ -r "$__bazrc_f" ] && . "$__bazrc_f"
    done
done

#════════════════════════════  Stage 1: All Shells - End  ════════════════════════════

#════════════════════════════  Stage 2: Interactive Only - Begin  ════════════════════════════

case $- in *i*)
    baz_echo "Running Mod scripts from:"
    baz_echo "$__this_dir"

    if [ -d "$__this_dir/profiles/$__bazrc_host" ]; then
        baz_echo "Machine profile: $__bazrc_host"
    else
        baz_echo "No machine profile found for: $__bazrc_host"
    fi

    for __bazrc_p in $__bazrc_profiles; do
        for __bazrc_f in "$__this_dir/profiles/$__bazrc_p/interactive.d"/*.sh; do
            [ -r "$__bazrc_f" ] && . "$__bazrc_f"
        done
    done
    ;;
esac

#════════════════════════════  Stage 2: Interactive Only - End  ════════════════════════════

unset __this_dir __bazrc_host __bazrc_profiles __bazrc_p __bazrc_f
