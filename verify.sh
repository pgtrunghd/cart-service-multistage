#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p evidence
docker build --progress=plain -f Dockerfile.single -t cart-service:single .
docker build --progress=plain -f Dockerfile -t cart-service:multi .

echo '=== Actual docker images output ==='
docker images --filter 'reference=cart-service:*' \
  --format 'table {{.Repository}}\t{{.Tag}}\t{{.ID}}\t{{.Size}}' | tee evidence/docker-images.txt
docker image inspect cart-service:single cart-service:multi > evidence/images.json
python3 - <<'PY' | tee evidence/size-report.md
import json
from pathlib import Path
single, multi = json.loads(Path('evidence/images.json').read_text())
a, b = single['Size'], multi['Size']
assert b < a, f'Multi-stage must be smaller: {b} >= {a}'
print('# Image size comparison')
print('\nMeasured using docker image inspect; decimal MB = bytes / 1,000,000.\n')
print('| Image | Bytes | MB |')
print('|---|---:|---:|')
print(f'| Single-stage (JDK + build files) | {a} | {a/1e6:.2f} |')
print(f'| Multi-stage (JRE + app.jar) | {b} | {b/1e6:.2f} |')
print(f'\nReduction: **{(a-b)/1e6:.2f} MB ({(a-b)/a*100:.2f}%)**.')
print(f'\nPlatform: {multi["Os"]}/{multi["Architecture"]}.')
print('\nThe 150 MB figure in the assignment is an estimate, not a fixed threshold.')
print('\nThese are the API Size values. See docker-images.txt for the separate Docker CLI display; do not mix these metrics.')
PY

# Prove raw project source and build tools do not remain in the runtime image.
docker run --rm --entrypoint sh cart-service:multi -ec \
  'test -f /app/app.jar; test ! -e /app/src; test ! -e /app/gradlew; ! command -v javac'

container=$(docker run -d --rm -p 127.0.0.1::8080 cart-service:multi)
cleanup() { docker rm -f "$container" >/dev/null 2>&1 || true; }
trap cleanup EXIT
port=$(docker port "$container" 8080/tcp | awk -F: '{print $NF}')
if ! curl --fail --silent --show-error --retry 30 --retry-delay 1 \
  --retry-all-errors --max-time 3 "http://127.0.0.1:$port/cart" > evidence/cart-response.json; then
  docker logs "$container"
  exit 1
fi
python3 - <<'PY'
import json
from pathlib import Path
data = json.loads(Path('evidence/cart-response.json').read_text())
assert data == {'items': [], 'total': 0}, data
print('Runtime smoke test passed:', data)
PY
docker logs "$container" > evidence/runtime.log 2>&1
echo 'MULTISTAGE_OK'
