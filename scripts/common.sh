# ค่าที่ deploy.sh, smoke.sh และ rollback.sh ใช้ร่วมกัน (ไฟล์นี้ถูก source ไม่ได้รันตรงๆ)
# ทุก environment ใช้ image ชุดเดียวกันจาก registry ต่างกันแค่ชื่อโปรเจกต์ของ compose และพอร์ต

# registry ในเครื่อง (service registry ใน jenkins/compose.yaml) Jenkinsfile ตั้งค่านี้ให้เองใน environment
REGISTRY="${REGISTRY:-localhost:18500}"
IMAGE_NAME="${IMAGE_NAME:-shortener}"

# env_port <staging|prod>: พิมพ์พอร์ตบนเครื่องของ environment นั้น
env_port() {
  case "$1" in
    staging) echo 18601 ;;
    prod) echo 18602 ;;
    *) echo "environment ต้องเป็น staging หรือ prod แต่ได้ '$1'" >&2; return 1 ;;
  esac
}
