#!/usr/bin/env bash
# นำ image รุ่นที่ระบุจาก registry ขึ้น environment ที่ระบุ ด้วย docker compose
# วิธีใช้:  bash scripts/deploy.sh <tag> <staging|prod>
# ตัวอย่าง: bash scripts/deploy.sh 3-a1b2c3d staging
set -euo pipefail
cd "$(dirname "$0")/.."   # ทำงานที่โฟลเดอร์โปรเจกต์เสมอ (ใช้ compose.yaml ของโปรเจกต์)
source scripts/common.sh

TAG="${1:?ต้องระบุ tag ของ image เช่น 3-a1b2c3d}"
ENV_NAME="${2:?ต้องระบุ environment: staging หรือ prod}"
PORT="$(env_port "$ENV_NAME")"

# TODO 7: ตั้ง APP_IMAGE="$REGISTRY/$IMAGE_NAME:$TAG" และ APP_PORT="$PORT" (export ให้ compose.yaml อ่าน)
#         แล้วรัน docker compose -p "shortener-$ENV_NAME" -f compose.yaml up -d --no-build --wait --wait-timeout 60
echo "TODO 7: ยังไม่ได้เขียน deploy.sh (จะ deploy $TAG ขึ้น $ENV_NAME พอร์ต $PORT)" >&2
exit 1
