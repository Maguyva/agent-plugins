# Shared repo-slug derivation for Maguyva plugin hooks.
#
# Sourced (not executed) by session-start.sh and enter-plan-mode.sh. Sets $slug
# to the `owner/repo` slug parsed from the git `origin` remote, or "" when there
# is no usable remote: non-git dir, no origin, unsupported host, or a value that
# fails the safety whitelist below. Keeping this in one file stops the two hooks
# from drifting.

# C locale so the [A-Za-z] slug whitelist matches ASCII only — UTF-8 collation
# would let accented characters through the character-class ranges.
LC_ALL=C
export LC_ALL

slug=""
remote=$(git remote get-url origin 2>/dev/null) || remote=""

host=""
path=""
case "$remote" in
  *://*)
    rest=${remote#*://}
    case "$rest" in
      */*) hostport=${rest%%/*}; path=${rest#*/} ;;
      *)   hostport=$rest ;;
    esac
    hostport=${hostport##*@}
    host=${hostport%%:*}
    ;;
  *:*)
    hostpart=${remote%%:*}
    host=${hostpart##*@}
    path=${remote#*:}
    ;;
esac

host=$(printf '%s' "$host" | tr 'A-Z' 'a-z')

case "$host" in
  github.com|*.github.com|gitlab.com|*.gitlab.com|bitbucket.org|*.bitbucket.org)
    slug=$path
    while [ "${slug%/}" != "$slug" ]; do slug=${slug%/}; done
    slug=${slug%.git}
    while [ "${slug#/}" != "$slug" ]; do slug=${slug#/}; done
    ;;
esac

case "$slug" in
  *[!A-Za-z0-9._/-]*|""|*..*|*//*|.*) slug="" ;;
esac
if [ -n "$slug" ] && [ ${#slug} -gt 120 ]; then slug=""; fi
