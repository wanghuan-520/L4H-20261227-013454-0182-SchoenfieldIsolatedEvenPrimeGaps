#!/bin/zsh
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export LEAN_PATH="$work${LEAN_PATH:+:$LEAN_PATH}"
cp "$here"/{Flexible.lean,PrimeCertificate.lean,Through800.lean,build_lean.py,extract_public.py,replay_ranges.py,certificate-data.txt,public-source-sha256.txt} "$work"
cp "$here/../../targets/proposition/Target.lean" "$work"
cd "$work"
target_hash=$(shasum -a 256 Target.lean | cut -d' ' -f1)
test "$target_hash" = c61a086a550d362d41410b577177ff0f09c8a3c1f57755864689fe69f1eba71c
repo=https://api.github.com/repos/lean4human/L4H-20261227-013454-0182-SchoenfieldIsolatedEvenPrimeGaps
curl -fsSL --retry 2 --retry-all-errors --max-time 30 "$repo/issues/2" -o issue.json
curl -fsSL --retry 2 --retry-all-errors --max-time 30 "$repo/issues/2/comments?per_page=100" -o comments.json
python3 extract_public.py
shasum -a 256 -c public-source-sha256.txt
python3 build_lean.py
for module in Target Triples Bridge CheckGap Flexible PrimeCertificate; do
  lean --trust=0 -s65536 -DwarningAsError=true -o "$module.olean" "$module.lean"
  leanchecker "$module"
done
python3 -u replay_ranges.py
python3 -u replay_ranges.py Range0 Range15 Range30 Range45 Range60 Range75   Extension0 Extension1 Extension2 Extension3 Extension4 Extension5
python3 -u replay_ranges.py Prefix Certified400
python3 -u replay_ranges.py Through800
cat Through800.log
