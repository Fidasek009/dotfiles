#!/bin/sh
set -eu

repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
sources="$repo_dir/packages/flatpak-sources.tsv"

if ! command -v flatpak >/dev/null 2>&1; then
	printf 'flatpak is required. Install it and configure Flathub, then rerun this script.\n' >&2
	exit 1
fi

awk '
	/^#/ || NF == 0 { next }
	NF != 2 || seen[$1]++ || $2 ~ /^-/ ||
		($2 ~ /:\/\// && $2 !~ /^https:\/\/.*\.flatpak(ref)?(\?.*)?$/) {
			print FILENAME ":" FNR ": invalid or duplicate Flatpak source" > "/dev/stderr"
			exit 1
		}
' "$sources"

tmpdir=
trap 'if [ -n "$tmpdir" ]; then rm -rf "$tmpdir"; fi' EXIT
trap 'exit 130' INT
trap 'exit 143' HUP TERM

while IFS= read -r app || [ -n "$app" ]; do
	[ -n "$app" ] || continue
	if flatpak info --user "$app" >/dev/null 2>&1; then
		continue
	fi
	location=$(awk -v app="$app" '$1 == app { print $2 }' "$sources")
	location=${location:-flathub}

	case "${location%%\?*}" in
		https://*.flatpakref)
			flatpak install -y --user --from "$location" < /dev/null
			;;
		https://*.flatpak)
			if ! command -v curl >/dev/null 2>&1; then
				printf 'curl is required to download Flatpak bundles.\n' >&2
				exit 1
			fi
			[ -n "$tmpdir" ] || tmpdir=$(mktemp -d)
			curl -fL "$location" -o "$tmpdir/app.flatpak"
			flatpak install -y --user --bundle "$tmpdir/app.flatpak" < /dev/null
			;;
		*)
			flatpak install -y --user "$location" "$app" < /dev/null
			;;
	esac
done < "$repo_dir/packages/flatpak.txt"
