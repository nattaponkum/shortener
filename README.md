# แอปลิงก์สั้น (บทที่ 6)

โค้ดตั้งต้นของ lab: Jenkins + registry และ job ทั้งหมดพร้อมใช้แล้ว ส่วน CI ของ `Jenkinsfile` ทำงานได้จริง
แต่ `/version`, `Dockerfile` (APP_VERSION), stage ส่วน CD, `Jenkinsfile.rollback` และ `scripts/deploy.sh`, `smoke.sh`, `rollback.sh`
ยังเป็น TODO 1-15 ทำตามใบงาน `lab/ch06.md`

แอปต่อยอดจากบทที่ 5 (เดิมมาจากบทที่ 3 และ 4) สิ่งที่มีอยู่แล้วคือ

- เลือกที่เก็บข้อมูลได้ด้วย env var `STORAGE`: `sqlite` (ค่าเริ่มต้น) หรือ `redis`
- `RedisLinkRepository` เก็บลิงก์ใน Redis โดยไม่ต้องแก้ชั้น api หรือ service เลย
- `Dockerfile` แบบ multi-stage รันด้วย user ธรรมดา (ไม่ใช่ root) และมี `HEALTHCHECK`
- `compose.yaml` รันแอปคู่กับ Redis พร้อม named volume ให้ข้อมูลไม่หายเมื่อสร้าง container ใหม่

## โครงไฟล์

```
app/
  main.py            จุดเริ่ม: อ่าน config → ตั้ง log → เลือก repository ตาม STORAGE → ประกอบ service + api
  config.py          อ่านค่าตั้งค่าจาก env var
  logging_setup.py   log แบบ JSON บรรทัดละเหตุการณ์ ออก stdout
  api/               ชั้น api: รับ/ตอบ HTTP (links.py = REST API, web.py = หน้าเว็บและ redirect)
  service/           ชั้น service: กฎทางธุรกิจ (ตรวจ URL, สุ่มรหัส, นับคลิก)
  repository/        ชั้น repository: base.py = interface, sqlite.py = SQLite, redis_repo.py = Redis
tests/
  conftest.py              fixture ที่ใช้ร่วมกัน: repo (SQLite ชั่วคราว), service, client (TestClient)
  test_service.py          unit test ของกฎทางธุรกิจ
  test_repository.py       integration test ของ repository กับไฟล์ SQLite จริง
  test_redis_repository.py test ของ RedisLinkRepository ด้วย fakeredis (ไม่ต้องเปิด Redis จริง)
  test_config.py           test การอ่าน STORAGE และ REDIS_URL
  test_api.py              API test ผ่าน HTTP: 201, 307, 404, 422, /healthz
Dockerfile           สูตรสร้าง image แบบ multi-stage (builder → runtime)
.dockerignore        ไฟล์ที่ไม่ส่งเข้า docker build (.venv, .env, tests, ...)
compose.yaml         app + redis + named volume redis-data
VERSION              รุ่นของแอป (เช่น 1.1.0) Jenkins ฝังค่านี้ลงใน image และ /version ตอบค่านี้
Jenkinsfile          ไปป์ไลน์ CI/CD: Checkout → Lint → Test → Build Image → Push → Deploy Staging
                     → Smoke Test → รออนุมัติ → Deploy Production (deploy เฉพาะ branch main)
Jenkinsfile.rollback job rollback แบบ parameter (TAG, ENV)
scripts/
  common.sh          ค่าที่ใช้ร่วมกัน: registry, พอร์ตของแต่ละ environment (staging 18601, prod 18602)
  deploy.sh          deploy image จาก registry ด้วย docker compose -p shortener-<env>
  smoke.sh           ตรวจ /healthz และ /version หลัง deploy
  rollback.sh        ตรวจว่ามี image ใน registry แล้ว deploy รุ่นเก่าซ้ำ
jenkins/
  Dockerfile         image ของ Jenkins LTS + docker CLI + plugin
  plugins.txt        รายชื่อ plugin (pin เวอร์ชัน)
  casc.yaml          ค่าตั้งค่า Jenkins แบบ JCasC: user admin, job hello-pipeline, shortener (multibranch)
                     และ shortener-rollback
  compose.yaml       Jenkins พอร์ต 18080 + registry (registry:3) พอร์ต 18500
```

## ค่าตั้งค่า (env var)

| ตัวแปร | ค่าเริ่มต้น | ความหมาย |
|---|---|---|
| `BASE_URL` | `http://localhost:8000` | ส่วนหน้าของลิงก์สั้นที่ตอบกลับ |
| `STORAGE` | `sqlite` | ที่เก็บข้อมูล: `sqlite` หรือ `redis` |
| `DATABASE_PATH` | `links.db` (ใน image คือ `/app/data/links.db`) | ที่อยู่ไฟล์ SQLite |
| `REDIS_URL` | `redis://localhost:6379/0` | ที่อยู่ของ Redis |
| `LOG_LEVEL` | `INFO` | ระดับ log ขั้นต่ำ (`DEBUG`, `INFO`, `WARNING`, `ERROR`) |
| `APP_VERSION` | `dev` | รุ่นของแอปที่ `/version` ตอบ (ใน image ตั้งจาก `--build-arg APP_VERSION`) |

## รันบนเครื่องแบบเดิม (ไม่ใช้ Docker)

```bash
make install    # สร้าง .venv และติดตั้ง dependency + เครื่องมือทดสอบ
make run        # รันด้วย SQLite เหมือนบทที่ 3
make lint test  # ruff + pytest (coverage ต้อง ≥ 80%) test ของ Redis ใช้ fakeredis จึงไม่ต้องเปิด Redis
```

## รันด้วย Docker Compose

```bash
docker compose up -d --build        # build image แล้วเปิด app + redis (หรือ make up)
docker compose ps                   # รอให้ทั้งสองตัวขึ้น (healthy)
curl -s -X POST localhost:8000/api/links -H 'Content-Type: application/json' \
     -d '{"url": "https://example.com"}'
docker compose exec redis redis-cli KEYS 'link:*'   # ดูข้อมูลที่อยู่ใน Redis
docker compose logs -f app          # ดู log ของแอป (หรือ make logs)
docker compose down                 # หยุดและลบ container ข้อมูลใน volume ยังอยู่
docker compose down -v              # ลบ volume ด้วย (ข้อมูลหายหมด)
```

พอร์ต 8000 ชนกับโปรแกรมอื่น เปลี่ยนได้ด้วย `APP_PORT=8080 docker compose up -d`

ตรวจ image:

```bash
docker image ls shortener:ch04                               # ขนาดควรไม่เกิน 250MB
docker image inspect -f '{{.Config.User}}' shortener:ch04    # ต้องได้ app ไม่ใช่ค่าว่าง (root)
```

## CI ด้วย Jenkins (บทที่ 5)

```bash
# ครั้งแรก: ทำโฟลเดอร์นี้เป็น git repo (Jenkins ดึงเฉพาะงานที่ commit แล้วบน branch main)
git init -b main && git add -A && git commit -m "feat: เริ่ม CI ด้วย Jenkins"

export DOCKER_GID=$(stat -c %g /var/run/docker.sock)   # gid ของ docker.sock ให้ Jenkins สั่ง docker ได้
export JENKINS_ADMIN_PASSWORD=เปลี่ยนเป็นรหัสของตัวเอง       # ถ้าไม่ตั้ง ค่าเริ่มต้นคือ admin123
make jenkins-up                                        # หรือ docker compose -f jenkins/compose.yaml up -d --build
```

เปิด http://localhost:18080 เข้าด้วย `admin` แล้วกด **Scan Multibranch Pipeline Now** ที่ job `shortener`
Jenkins จะสร้าง job ย่อยของแต่ละ branch (เช่น `shortener » main`) และ build ให้เอง
ผลทดสอบดูได้ที่หน้า **Test Result** ของแต่ละ build และได้ image `shortener:<เลข build>-<commit สั้น>`

ใช้ repo บน GitHub แทน repo บนเครื่อง:

```bash
APP_REPO_URL=https://github.com/<ชื่อบัญชี>/<ชื่อ repo>.git make jenkins-up
```

ตรวจ Jenkinsfile ก่อน commit ด้วย declarative linter ของ Jenkins (ใช้ API token จากหน้า admin → Security):

```bash
curl -u admin:<API token> -X POST -F "jenkinsfile=<Jenkinsfile" http://localhost:18080/pipeline-model-converter/validate
```

หยุด Jenkins: `make jenkins-down` (ประวัติ build ยังอยู่) หรือ `docker compose -f jenkins/compose.yaml down -v` (ลบทั้งหมด)

**ข้อควรระวัง:** Jenkins ที่ mount `/var/run/docker.sock` สั่ง Docker ของเครื่องได้ทุกอย่าง เท่ากับมีสิทธิ์ root บนเครื่อง
ใช้วิธีนี้เฉพาะเครื่องเรียน/ทดลอง ระบบจริงควรใช้ agent แยกเครื่อง

## CD: registry, staging, production และ rollback (บทที่ 6)

`make jenkins-up` เปิด registry ในเครื่อง (`localhost:18500`) คู่กับ Jenkins ด้วย
build ของ branch `main` จะ push image เข้า registry → deploy ขึ้น staging → smoke test → **หยุดรอคนกดอนุมัติ** → deploy ขึ้น production
branch อื่นหยุดที่ Push (ไม่ deploy)

| environment | โปรเจกต์ของ compose | URL |
|---|---|---|
| staging | `shortener-staging` | http://localhost:18601 |
| production | `shortener-prod` | http://localhost:18602 |

```bash
make versions      # ดูว่าแต่ละ environment รันรุ่นไหน เช่น staging: {"version":"1.1.0"}
make registry-ls   # ดู tag ของ image ใน registry (tag ที่ใช้ rollback ได้)
```

ออกรุ่นใหม่: แก้ `VERSION` แล้ว commit บน `main` จากนั้นกด **Scan Multibranch Pipeline Now** ที่ job `shortener` และกด **อนุมัติ** ที่ stage Deploy Production

ย้อนกลับ: เปิด job `shortener-rollback` → **Build with Parameters** ใส่ `TAG` ของ image รุ่นเก่า (เช่น `1-a1b2c3d`) และเลือก `ENV`
หรือรันเองบนเครื่อง: `bash scripts/rollback.sh 1-a1b2c3d prod`

เก็บกวาด: `make envs-down` (ลบ staging และ production) แล้ว `docker compose -f jenkins/compose.yaml down -v` (ลบ Jenkins และ registry)
