#!/usr/bin/env bash
# Part of https://github.com/rezas44/fedora-45-kde-setup (MIT License) · written with Claude Code
# Checks that every command shown in the guide parses in both bash and fish.
# Nothing is executed: `bash -n` and `fish -n` only parse.
# Usage: bash tools/check-commands.sh [files...]   (default: README.md docs/*.md)
# A command that is deliberately bash-only or fish-only must sit in a block
# fenced as ```bash or ```fish instead of ```console; those are checked with
# that one shell only.
set -u
cd "$(dirname "$0")/.." || exit 2
command -v fish >/dev/null || { echo "fish is not installed: sudo dnf install fish" >&2; exit 2; }

files=("$@")
[ ${#files[@]} -eq 0 ] && files=(README.md docs/*.md docs/deferred/*.md)

fail=0
for f in "${files[@]}"; do
    lang="" ; n=0
    while IFS= read -r raw; do
        n=$((n + 1))
        # strip list indentation and blockquote markers so nested blocks are checked too
        [[ $raw =~ ^[[:space:]\>]*(.*)$ ]]; line=${BASH_REMATCH[1]}
        if [[ $line =~ ^\`\`\`([a-z]*)$ ]]; then
            if [ -z "$lang" ]; then lang=${BASH_REMATCH[1]:-none}; else lang=""; fi
            continue
        fi
        case $lang in console|bash|fish) ;; *) continue ;; esac
        if [ "$lang" = console ]; then
            [[ $line == '$ '* ]] || continue   # only prompt lines are commands
            cmd=${line#\$ }
        else
            cmd=$line
        fi
        [ -n "${cmd// /}" ] || continue
        if [ "$lang" != fish ] && ! bash -n <<<"$cmd" 2>/dev/null; then
            echo "$f:$n: bash cannot parse: $cmd"; fail=1
        fi
        if [ "$lang" != bash ] && ! fish -n -c "$cmd" 2>/dev/null; then
            echo "$f:$n: fish cannot parse: $cmd"; fail=1
        fi
    done < "$f"
done

# Persistent settings must cover both shells: a chapter that tells you to edit
# ~/.bashrc / ~/.bashrc.d must also mention fish's conf.d (and the reverse).
for f in "${files[@]}"; do
    b=$(grep -cE '~/\.bashrc(\.d)?' "$f"); s=$(grep -cE 'fish/conf\.d|config\.fish' "$f")
    if [ "$b" -gt 0 ] && [ "$s" -eq 0 ]; then echo "$f: sets something for bash only (no fish conf.d)"; fail=1; fi
    if [ "$s" -gt 0 ] && [ "$b" -eq 0 ]; then echo "$f: sets something for fish only (no ~/.bashrc.d)"; fail=1; fi
done

[ $fail -eq 0 ] && echo "OK: every command parses in bash and fish"
exit $fail
