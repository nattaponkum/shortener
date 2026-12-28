#!/usr/bin/env bash
# smoke test: ตรวจเร็วๆ หลัง deploy ว่าแอปตอบได้ และเป็นรุ่นที่ตั้งใจ deploy จริง
# วิธีใช้:  bash scripts/smoke.sh <staging|prod> [รุ่นที่ต้องได้ เช่น 1.1.0]
# ใน Jenkins ตั้ง APP_HOST=host.docker.internal (Jenkins อยู่ใน container จึงเรียก localhost ของเครื่องไม่ได้)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/common.sh

ENV_NAME="${1:?ต้องระบุ environment: staging หรือ prod}"
EXPECTED="${2:-}"
URL="http://${APP_HOST:-localhost}:$(env_port "$ENV_NAME")"

# TODO 9: (1) curl -fsS --max-time 5 --retry 5 --retry-connrefused --retry-delay 2 "$URL/healthz" ต้องผ่าน
#         (2) อ่าน "$URL/version" แล้วดึงค่า version ออกมา ถ้าให้ EXPECTED มาแต่ไม่ตรงกันให้ exit 1
echo "TODO 9: ยังไม่ได้เขียน smoke.sh (จะตรวจ $URL รุ่น ${EXPECTED:-ใดก็ได้})" >&2
exit 1
