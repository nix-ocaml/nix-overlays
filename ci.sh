#!/usr/bin/env bash
set -euo pipefail

report_dir=nix-ci-build-report
signing_key="${HOME}/.nix/nix-cache-key.sec"
cache="s3://overlays?endpoint=https://7a53c28e9b7a91239f9ed42da04276bc.r2.cloudflarestorage.com&region=auto&compression=zstd&parallel-compression=true&secret-key=${signing_key}"

if [[ ${1:-} == --finish-uploads ]]; then
  events="$report_dir/events.jsonl"
  [[ -s "$events" && -s "$signing_key" ]] || exit 0

  # nix-ci-build appends events and flushes each one. Since the latest plan,
  # paths queued without a final upload were waiting or in flight. A hard
  # stop can truncate the last line.
  pending=$(
    jq -Rnr '
      reduce (inputs | fromjson?) as $event ({};
        if $event.type == "plan" then {}
        elif $event.type == "upload-queued" then .[$event.path] = true
        elif $event.type == "upload" then del(.[$event.path])
        else . end)
      | keys[]
      | select(test("^/nix/store/[0-9a-z]{32}-[A-Za-z0-9+._?=-]+\\z"))
    ' "$events" |
      while IFS= read -r path; do
        # The build process has released its temporary GC roots.
        if [[ -e "$path" || -L "$path" ]]; then printf '%s\n' "$path"; fi
      done
  )
  [[ -n "$pending" ]] || exit 0
  exec nix copy --keep-going --stdin --to "$cache" <<< "$pending"
fi

args=(
  --flake ".#hydraJobs.${1}.${2}"
  --jobs 4
  --report-dir "$report_dir"
  --copy-to "$cache"
  # --http-connections 50
  # --no-link
  # --skip-cached
  # --no-nom
  # --option allow-import-from-derivation false
  # --eval-max-memory-size "12000"
  # --quiet-build
)

OCAMLRUNPARAM=b exec nix run .#ocaml-ng.ocamlPackages_5_5.nix-ci-build -- "${args[@]}"
