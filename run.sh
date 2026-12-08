#!/usr/bin/env bash
set -euo pipefail
umask 077
if (( $# < 1 || $# > 2 )); then
  printf 'Usage: %s <Canton 3.8.0 archive> [first port, default 43810]\n' "$0" >&2
  exit 2
fi
here=$(cd -- "$(dirname -- "$0")" && pwd -P)
archive=$(realpath -- "$1")
expected=31905988ae3d3470ee0412ee912a03a78c72236737f925d08c401cc342e040c7
actual=$(sha256sum -- "$archive")
if [[ ${actual%% *} != "$expected" ]]; then
  printf 'Canton archive SHA-256 mismatch\n' >&2
  exit 1
fi
base=${2:-43810}
if [[ ! "$base" =~ ^[1-9][0-9]{3,4}$ ]] || (( base < 1024 || base > 65531 )); then
  printf 'Choose five consecutive free ports between 1024 and 65535\n' >&2
  exit 2
fi
printf -v POC_LOOPBACK '%d.%d.%d.%d' 127 0 0 1
export POC_LOOPBACK POC_SEQUENCER_PUBLIC=$base POC_SEQUENCER_ADMIN=$((base+1))
export POC_MEDIATOR_ADMIN=$((base+2)) POC_PARTICIPANT_ADMIN=$((base+3)) POC_LEDGER=$((base+4))
export JAVA_OPTS='-XX:ActiveProcessorCount=4 -Xmx4g'
work=$(mktemp -d "${TMPDIR:-/tmp}/canton-pq-local.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
cd -- "$work"
tar -xzf "$archive"
if timeout -k 15s 220s canton-open-source-3.8.0/bin/canton run "$here/proof.canton" \
    -c "$here/canton.conf" --log-file-name proof.log > console.log 2>&1; then
  grep '^POC ' console.log
else
  grep "^POC " console.log || true
  sed '/ with payload /d' console.log | tail -n 70 | cut -c 1-300 >&2
  exit 1
fi
