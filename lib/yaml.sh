# shellcheck shell=bash
# Flat, line-oriented YAML reader for layout files.
# Handles top-level scalars and "  - name: command" list items only.

yaml_clean() {
  # strip trailing comment and trailing whitespace
  local line="$1"
  line="${line%%#*}"
  printf '%s' "$line" | sed 's/[[:space:]]*$//'
}

yaml_get() {
  # yaml_get <file> <key> -> first top-level scalar value
  local file="$1" key="$2" line value
  [ -r "$file" ] || return 1
  while IFS= read -r line || [ -n "$line" ]; do
    line="$(yaml_clean "$line")"
    case "$line" in
      "$key":*)
        value="${line#"$key":}"
        printf '%s\n' "$(printf '%s' "$value" | sed 's/^[[:space:]]*//')"
        return 0
        ;;
    esac
  done < "$file"
  return 1
}

yaml_list() {
  # yaml_list <file> <section> -> name<TAB>command rows
  local file="$1" section="$2" line item name cmd inside=0
  [ -r "$file" ] || return 1
  while IFS= read -r line || [ -n "$line" ]; do
    line="$(yaml_clean "$line")"
    [ -z "$line" ] && continue
    case "$line" in
      "$section":) inside=1; continue ;;
      [![:space:]]*) inside=0; continue ;;
    esac
    [ "$inside" -eq 1 ] || continue
    case "$line" in
      "- "*)
        item="${line#- }"
        name="${item%%:*}"
        cmd="${item#*:}"
        name="$(printf '%s' "$name" | tr -d '[:space:]')"
        cmd="$(printf '%s' "$cmd" | sed 's/^[[:space:]]*//')"
        [ -n "$name" ] || continue
        printf '%s\t%s\n' "$name" "$cmd"
        ;;
    esac
  done < "$file"
}
