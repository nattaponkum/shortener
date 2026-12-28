#!/usr/bin/env bash
# ย้อนกลับ (rollback) environment ไปใช้ image รุ่นเก่าที่เคยผ่าน pipeline และอยู่ใน registry แล้ว
# วิธีใช้:  bash scripts/rollback.sh <tag> <staging|prod>
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/common.sh

TAG="${1:?ต้องระบุ tag ที่จะย้อนกลับไป เช่น 1-a1b2c3d}"
ENV_NAME="${2:?ต้องระบุ environment: staging หรือ prod}"
env_port "$ENV_NAME" >/dev/null   # ตรวจชื่อ environment ก่อนทำอะไร

# TODO 12: (1) ตรวจว่า TAG มีแค่ตัวอักษร ตัวเลข . _ - เท่านั้น
#          (2) docker pull "$REGISTRY/$IMAGE_NAME:$TAG" ถ้าไม่มีใน registry ให้แจ้งและ exit 1
#          (3) เรียก bash scripts/deploy.sh "$TAG" "$ENV_NAME"
echo "TODO 12: ยังไม่ได้เขียน rollback.sh (จะย้อน $ENV_NAME ไปที่ $TAG)" >&2
exit 1
