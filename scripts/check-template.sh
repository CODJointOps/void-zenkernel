#!/bin/sh
# Fail when do_install copies a source path the new kernel tree no longer has
# (7.3 removed arch/x86/ras/ and the install broke after a full build).
# Usage: check-template.sh <template> <kernel-src>
# shortcut: paths with shell variables are skipped; a real xbps-src build is the full proof.
set -eu
t=$1 src=$2
rc=0
for p in $(sed -n '/^do_install()/,/^}/p' "$t" | grep -E '^[[:space:]]*(cp|install)[[:space:]]' |
	grep -oE '(^|[[:space:]])(arch|drivers|net|fs|kernel|security|tools|include)/[^[:space:];]*' |
	grep -v '\$' | sort -u); do
	case $p in
	*/asm-offsets.s | */boot/bzImage | tools/objtool/objtool) continue ;; # build outputs
	esac
	# shellcheck disable=SC2086 # globs like drivers/md/*.h must expand
	set -- "$src"/$p
	[ -e "$1" ] || { echo "MISSING in $(basename "$src"): $p ($t)" >&2; rc=1; }
done
exit $rc
