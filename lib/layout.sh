# shellcheck shell=bash
# Turns a parsed layout file into a list of tmux command lines.

layout_session() {
  yaml_get "$1" session || printf 'default\n'
}

layout_root() {
  yaml_get "$1" root || printf '%s\n' "${HOME:-/tmp}"
}

layout_plan() {
  # layout_plan <file> [session-override]
  local file="$1" override="${2:-}" session root name cmd first=1
  session="$(layout_session "$file")"
  [ -n "$override" ] && session="$override"
  root="$(layout_root "$file")"
  printf 'tmux new-session -d -s %s -c %s\n' "$session" "$root"
  while IFS="$(printf '\t')" read -r name cmd; do
    [ -n "$name" ] || continue
    if [ "$first" -eq 1 ]; then
      printf 'tmux rename-window -t %s:0 %s\n' "$session" "$name"
      printf 'tmux send-keys -t %s:0 %s C-m\n' "$session" "$cmd"
      first=0
    else
      printf 'tmux new-window -t %s -n %s -c %s\n' "$session" "$name" "$root"
      printf 'tmux send-keys -t %s:%s %s C-m\n' "$session" "$name" "$cmd"
    fi
  done < <(yaml_list "$file" windows)
  printf 'tmux select-window -t %s:0\n' "$session"
}
