# แอปลิงก์สั้น (บทที่ 4)

แอปทำงานเหมือนบทที่ 3 ทุกอย่าง สิ่งที่เพิ่มคือ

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
```

## ค่าตั้งค่า (env var)

| ตัวแปร | ค่าเริ่มต้น | ความหมาย |
|---|---|---|
| `BASE_URL` | `http://localhost:8000` | ส่วนหน้าของลิงก์สั้นที่ตอบกลับ |
| `STORAGE` | `sqlite` | ที่เก็บข้อมูล: `sqlite` หรือ `redis` |
| `DATABASE_PATH` | `links.db` (ใน image คือ `/app/data/links.db`) | ที่อยู่ไฟล์ SQLite |
| `REDIS_URL` | `redis://localhost:6379/0` | ที่อยู่ของ Redis |
| `LOG_LEVEL` | `INFO` | ระดับ log ขั้นต่ำ (`DEBUG`, `INFO`, `WARNING`, `ERROR`) |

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
