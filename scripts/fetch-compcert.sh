#!/bin/sh
# Fetch the CompCert files Verown's core depends on, and nothing else.
#
# Only the files in compcert-files.txt are extracted, and each one must carry
# an LGPL notice in its header. CompCert's non-commercial-only files never
# reach the build.
set -eu

version=3.18
sha256=564b312b3ed3162f02605f0108feb555bd28fe7a80b97ea269c546bcc60c1cf0
url=https://github.com/AbsInt/CompCert/archive/refs/tags/v$version.tar.gz

root=$(cd "$(dirname "$0")/.." && pwd)
list=$root/scripts/compcert-files.txt
dest=$root/_compcert

if [ -e "$dest" ]; then
  echo "$dest already exists; remove it to fetch again." >&2
  exit 0
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

curl -fsSL -o "$tmp/compcert.tar.gz" "$url"
echo "$sha256  $tmp/compcert.tar.gz" | sha256sum -c - >/dev/null

mkdir "$tmp/out"
sed "s|^|CompCert-$version/|" "$list" > "$tmp/members"
echo "CompCert-$version/LICENSE" >> "$tmp/members"
tar -xzf "$tmp/compcert.tar.gz" -C "$tmp/out" --strip-components=1 -T "$tmp/members"

while read -r f; do
  if ! head -n 25 "$tmp/out/$f" | grep -q 'Lesser General Public'; then
    echo "error: $f has no LGPL notice in its header" >&2
    exit 1
  fi
done < "$list"

mv "$tmp/out" "$dest"
echo "Fetched $(wc -l < "$list") files from CompCert $version into $dest"
