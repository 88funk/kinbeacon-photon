#!/usr/bin/env bash
set -euo pipefail

data_dir="${PHOTON_DATA_DIR:-/var/data}"
database="$data_dir/photon_data"
dump_url="${PHOTON_DUMP_URL:-https://download1.graphhopper.com/public/africa/photon-db-africa-1.0-latest.tar.bz2}"

if [[ ! -d "$data_dir" || ! -w "$data_dir" ]]; then
  echo "Photon needs a writable persistent disk at $data_dir." >&2
  exit 1
fi

if [[ ! -d "$database" ]]; then
  # Render attaches this disk to one instance. Clear an interrupted bootstrap before retrying.
  staging="$data_dir/.photon-bootstrap"
  rm -rf -- "$staging"
  mkdir -- "$staging"
  trap 'rm -rf -- "$staging"' EXIT

  echo "Downloading the Photon search index to $data_dir. This runs once per disk."
  curl --fail --silent --show-error --location --retry 3 --connect-timeout 20 \
    --output "$staging/index.tar.bz2" "$dump_url"
  echo "Extracting the Photon search index."
  tar -xjf "$staging/index.tar.bz2" -C "$staging"

  if [[ ! -d "$staging/photon_data" ]] || [[ -z "$(ls -A "$staging/photon_data")" ]]; then
    echo "The dump did not contain a populated photon_data directory." >&2
    exit 1
  fi

  mv -- "$staging/photon_data" "$database"
  rm -rf -- "$staging"
  trap - EXIT
else
  echo "Using the Photon search index already on disk."
fi

exec java -jar /opt/photon/photon.jar serve \
  -data-dir "$data_dir" \
  -listen-ip 0.0.0.0 \
  -listen-port "${PORT:-10000}" \
  -max-results 10
