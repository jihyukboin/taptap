#!/bin/bash
# Root-owned forced SSH command. Accept only a TapTap digest and a short-lived pull token.
set -euo pipefail
cd /opt/taptap
exec 9>.deploy.lock
flock -w 180 9
read -r digest
[[ $digest =~ ^sha256:[0-9a-f]{64}$ ]] || exit 2
image="ghcr.io/jihyukboin/taptap-web@$digest"
export DOCKER_CONFIG
DOCKER_CONFIG=$(mktemp -d)
trap 'rm -rf "$DOCKER_CONFIG"' EXIT
docker login ghcr.io -u jihyukboin --password-stdin
docker pull "$image"

activate() {
  TAPTAP_IMAGE="$1" docker compose up -d --pull never --wait --wait-timeout 75 &&
    curl -fsS --max-time 10 http://127.0.0.1:3020/ | grep '>TapTap</h1>' >/dev/null
}

if ! activate "$image"; then
  echo 'TapTap failed its health check' >&2
  if [[ -s current ]]; then
    activate "$(cat current)"
  fi
  exit 1
fi
echo "$image" > current.new
mv current.new current
