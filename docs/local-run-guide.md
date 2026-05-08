# Hướng dẫn chạy local DragonBoy / Ngọc Rồng Online

Tài liệu này dành cho dev muốn chạy local bộ source Ngọc Rồng Online trong workspace hiện tại.

## Quick start

Nếu máy đã setup infra, `.env`, dependency và build backend:

```bash
systemctl --user start podman.socket
export DOCKER_HOST=unix:///run/user/1000/podman/podman.sock

docker start redis nats rabbitmq mysql-nro postgres mongo
./.local-run-services.sh
```

Kiểm tra:

```bash
curl -i http://127.0.0.1:3000/server/health
```

Chạy web user:

```bash
cd dragonboy-web
npm run dev
```

Chạy client Java/LibGDX:

```bash
cd ngoc-rong-online
./gradlew lwjgl3:run
```

Tắt:

```bash
./.local-stop-services.sh
DOCKER_HOST=unix:///run/user/1000/podman/podman.sock docker stop redis nats rabbitmq mysql-nro postgres mongo
```

Nếu chưa setup lần nào, làm tiếp từ mục **5. Chạy lần đầu**.

Dự án **không phải một repo server duy nhất**. Đây là hệ microservice gồm:

- Client game Java/LibGDX
- API Gateway NestJS
- Nhiều service NestJS gRPC
- Realtime game service NestJS Socket.IO
- Realtime game service Golang WebSocket
- Hạ tầng Redis, RabbitMQ, NATS, MySQL, PostgreSQL, MongoDB

## 1. Cấu trúc repo

Các repo quan trọng trong workspace:

| Đường dẫn | Vai trò |
|---|---|
| `ngoc-rong-online` | Client game desktop Java/LibGDX |
| `dragonboy-api-gateway` | API Gateway NestJS, REST entrypoint, Swagger |
| `dragonboy-auth-service` | Service auth/account qua gRPC |
| `dragonboy-user-service` | Service user/profile/game state qua gRPC |
| `dragonboy-item-service` | Service inventory/item qua gRPC |
| `dragonboy-disciple-service` | Service đệ tử qua gRPC |
| `dragonboy-pay-service` | Service payment/wallet/finance qua gRPC |
| `dragonboy-admin-service` | Service admin/editor/partner/cashier qua gRPC |
| `dragonboy-social-network-service` | Service social/chat/comment/notification qua gRPC |
| `dragonboy-game-data-service` | Service map/NPC/item-base/shop master data qua gRPC |
| `dragonboy-queue-service` | Service queue async qua RabbitMQ |
| `dragonboy-game-service` | Game service NestJS Socket.IO |
| `dragonboy-game-service-go` | Game service Go realtime low-latency |
| `dragonboy-nginx-service` | Nginx + compose infra |
| `dragonboy-web` | Web user |
| `dragonboy-web-cms` | Web admin CMS |

## 2. Công cụ cần có

Cần có:

- Node.js + npm
- Java/JDK để chạy client LibGDX
- Docker hoặc Podman
- Go để chạy `dragonboy-game-service-go`

Trên máy hiện tại, user không có quyền dùng Docker root socket `/var/run/docker.sock`, nên đã dùng Podman user socket:

```bash
systemctl --user start podman.socket
export DOCKER_HOST=unix:///run/user/1000/podman/podman.sock
```

Máy ban đầu chưa có Go, nên đã cài Go local vào:

```text
.local-bin/go
```

Dùng Go local bằng lệnh:

```bash
export PATH="$PWD/.local-bin/go/bin:$PATH"
```

## 3. File local đã tạo

Setup local đã tạo `.env` cho các service và file config cho client.

Các file quan trọng:

```text
dragonboy-api-gateway/.env
dragonboy-auth-service/.env
dragonboy-user-service/.env
dragonboy-item-service/.env
dragonboy-disciple-service/.env
dragonboy-pay-service/.env
dragonboy-admin-service/.env
dragonboy-social-network-service/.env
dragonboy-game-data-service/.env
dragonboy-game-service/.env
dragonboy-game-service-go/.env
ngoc-rong-online/core/src/main/resources/secrets.properties
```

Lưu ý: đây là file local dev. Không commit secret thật.

## 4. Port local

### HTTP service

| Service | URL |
|---|---|
| API Gateway | `http://127.0.0.1:3000` |
| Auth | `http://127.0.0.1:3001` |
| Disciple/Đệ tử | `http://127.0.0.1:3002` |
| Item | `http://127.0.0.1:3003` |
| User | `http://127.0.0.1:3004` |
| Pay | `http://127.0.0.1:3005` |
| Admin | `http://127.0.0.1:3006` |
| Social Network | `http://127.0.0.1:3007` |
| Game Data | `http://127.0.0.1:3009` |
| NestJS Game Socket.IO | `http://127.0.0.1:3010` |
| Go Game WebSocket | `ws://127.0.0.1:3011/ws-game` |

### gRPC service

| Service | Address |
|---|---|
| Auth | `127.0.0.1:50051` |
| User | `127.0.0.1:50052` |
| Item | `127.0.0.1:50053` |
| Disciple/Đệ tử | `127.0.0.1:50054` |
| Pay | `127.0.0.1:50055` |
| Admin | `127.0.0.1:50056` |
| Social Network | `127.0.0.1:50057` |
| Game Data | `127.0.0.1:50059` |

### Infra

| Service | Address |
|---|---|
| Redis | `127.0.0.1:6379` |
| RabbitMQ | `127.0.0.1:5674` |
| RabbitMQ Management | `http://127.0.0.1:15674` |
| NATS | `127.0.0.1:4222` |
| MySQL | `127.0.0.1:3306` |
| PostgreSQL | `127.0.0.1:5432` |
| MongoDB | `127.0.0.1:27017` |

## 5. Chạy lần đầu

### Bước 1: Bật Podman socket nếu cần

```bash
systemctl --user start podman.socket
export DOCKER_HOST=unix:///run/user/1000/podman/podman.sock
```

### Bước 2: Start infra

Nếu container đã tồn tại:

```bash
DOCKER_HOST=unix:///run/user/1000/podman/podman.sock docker start redis nats rabbitmq mysql-nro postgres mongo
```

Nếu container chưa tồn tại, có thể tạo phần lớn infra bằng compose:

```bash
DOCKER_HOST=unix:///run/user/1000/podman/podman.sock docker compose -f dragonboy-nginx-service/docker-compose.yml up -d redis nats rabbitmq postgres mongo
```

Với MySQL, local nên chạy không dùng `configAdmin.sql` vì script gốc có thể lỗi SELinux/Podman hoặc lỗi `No database selected`:

```bash
DOCKER_HOST=unix:///run/user/1000/podman/podman.sock docker run -d \
  --name mysql-nro \
  -p 127.0.0.1:3306:3306 \
  -e MYSQL_ROOT_PASSWORD='duc thang' \
  -e MYSQL_DATABASE=local_bootstrap \
  mysql:8.0
```

Tạo database local:

```bash
DOCKER_HOST=unix:///run/user/1000/podman/podman.sock docker exec mysql-nro mysql -uroot -p'duc thang' -e "
CREATE DATABASE IF NOT EXISTS auth_db;
CREATE DATABASE IF NOT EXISTS user_db;
CREATE DATABASE IF NOT EXISTS item_db;
CREATE DATABASE IF NOT EXISTS detu_db;
CREATE DATABASE IF NOT EXISTS pay_db;
CREATE DATABASE IF NOT EXISTS game_data_db;
CREATE DATABASE IF NOT EXISTS social_db;
CREATE DATABASE IF NOT EXISTS admin_mysql_db;
SHOW DATABASES;
"
```

### Bước 3: Cài dependency Node

```bash
for d in \
  dragonboy-auth-service \
  dragonboy-user-service \
  dragonboy-item-service \
  dragonboy-disciple-service \
  dragonboy-pay-service \
  dragonboy-game-data-service \
  dragonboy-social-network-service \
  dragonboy-admin-service \
  dragonboy-queue-service \
  dragonboy-game-service \
  dragonboy-api-gateway \
  dragonboy-web \
  dragonboy-web-cms
 do
   echo "=== npm ci $d ==="
   (cd "$d" && npm ci)
 done
```

### Bước 4: Cài dependency Go

Nếu dùng Go local:

```bash
export PATH="$PWD/.local-bin/go/bin:$PATH"
```

Sau đó:

```bash
cd dragonboy-game-service-go
go mod download
go build ./cmd/api
cd ..
```

### Bước 5: Build backend

```bash
for d in \
  dragonboy-auth-service \
  dragonboy-user-service \
  dragonboy-item-service \
  dragonboy-disciple-service \
  dragonboy-pay-service \
  dragonboy-game-data-service \
  dragonboy-social-network-service \
  dragonboy-admin-service \
  dragonboy-queue-service \
  dragonboy-game-service \
  dragonboy-api-gateway
 do
   echo "=== build $d ==="
   (cd "$d" && npm run build)
 done
```

## 6. Start services

Script chạy toàn bộ backend:

```text
.local-run-services.sh
```

Chạy:

```bash
./.local-run-services.sh
```

Log nằm ở:

```text
.local-logs/
```

Ví dụ xem log gateway:

```bash
tail -f .local-logs/dragonboy-api-gateway.log
```

## 7. Stop services

Tắt app services Node/Go:

```bash
./.local-stop-services.sh
```

Tắt infra containers:

```bash
DOCKER_HOST=unix:///run/user/1000/podman/podman.sock docker stop redis nats rabbitmq mysql-nro postgres mongo
```

## 8. Kiểm tra health

Chạy:

```bash
for url in \
 http://127.0.0.1:3000/ \
 http://127.0.0.1:3000/server/health \
 http://127.0.0.1:3001/health \
 http://127.0.0.1:3002/health \
 http://127.0.0.1:3003/health \
 http://127.0.0.1:3004/health \
 http://127.0.0.1:3005/health \
 http://127.0.0.1:3006/health \
 http://127.0.0.1:3007/health \
 http://127.0.0.1:3009/health
 do
   echo "--- $url"
   curl -sS -m 5 -i "$url" | head -20
 done
```

Kỳ vọng: các endpoint trả `HTTP/1.1 200 OK`.

## 9. Chạy client Java/LibGDX

File config client:

```text
ngoc-rong-online/core/src/main/resources/secrets.properties
```

Giá trị local mẫu:

```properties
google.client.id=local-google-client
google.client.secret=local-google-secret
api.base.url=http://127.0.0.1:3000
ws.nestjs.url=http://127.0.0.1:3010
ws.go.url=ws://127.0.0.1:3011/ws-game
```

Chạy client:

```bash
cd ngoc-rong-online
./gradlew lwjgl3:run
```

## 10. Các lỗi local đã gặp và cách xử lý

### Docker permission denied

Nếu không có quyền dùng `/var/run/docker.sock`, dùng Podman user socket:

```bash
systemctl --user start podman.socket
export DOCKER_HOST=unix:///run/user/1000/podman/podman.sock
```

### MySQL init script lỗi

`dragonboy-nginx-service/configAdmin.sql` có thể lỗi local do SELinux/Podman mount label hoặc do SQL không chọn database.

Cách đơn giản cho local: chạy MySQL không mount script đó, rồi tạo DB thủ công.

### Một số `start:prod` trỏ sai

Một số service build ra `dist/src/main.js` nhưng `start:prod` ban đầu trỏ `dist/main`.

Các service đã patch:

- `dragonboy-pay-service/package.json`
- `dragonboy-game-data-service/package.json`
- `dragonboy-queue-service/package.json`
- `dragonboy-social-network-service/package.json`

Script đúng:

```json
"start:prod": "node dist/src/main"
```

### Auth service thiếu biến RMQ

`dragonboy-auth-service` cần thêm:

```env
RABBIT_USER_SERVICE=RABBIT_USER_SERVICE
RABBIT_USER_QUEUE=user_queue
GOOGLE_GAME_CLIENT_ID=local-google-game-client
```

Nếu thiếu có thể gặp lỗi:

```text
TypeError: metatype is not a constructor
```

### Gateway lỗi Gemini 403

`dragonboy-api-gateway` có thể tự build Gemini RAG embeddings khi start nếu thiếu `docs/index.json`.

Nếu không có Gemini API key sẽ lỗi:

```text
GoogleGenerativeAIFetchError: 403 Forbidden
```

Để boot local không cần AI indexing:

```bash
echo '[]' > dragonboy-api-gateway/docs/index.json
```

## 11. Lưu ý CPU/RAM

Chạy full stack khá nặng.

Một lần full run sẽ bật khoảng:

- 11 service NestJS/Node
- 1 service Go realtime
- Redis
- RabbitMQ
- NATS
- MySQL
- PostgreSQL
- MongoDB
- VS Code language servers nếu đang mở workspace

CPU cao là bình thường. Nếu máy nóng hoặc lag, tắt hết:

```bash
./.local-stop-services.sh
DOCKER_HOST=unix:///run/user/1000/podman/podman.sock docker stop redis nats rabbitmq mysql-nro postgres mongo
```

Khi dev nên chỉ bật service cần test, không nên lúc nào cũng bật full stack.

## 12. Lệnh debug hữu ích

Xem app process:

```bash
ps -ef | grep -E 'node dist/src/main|go run ./cmd/api|/exe/api|npm run start:prod' | grep -v grep
```

Xem port đang listen:

```bash
ss -ltnp | grep -E ':(3000|3001|3002|3003|3004|3005|3006|3007|3009|3010|3011|50051|50052|50053|50054|50055|50056|50057|50059)\b'
```

Xem infra containers:

```bash
DOCKER_HOST=unix:///run/user/1000/podman/podman.sock docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}'
```

Xem CPU/RAM container:

```bash
DOCKER_HOST=unix:///run/user/1000/podman/podman.sock docker stats --no-stream --format 'table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}'
```

Xem process ăn CPU cao:

```bash
ps -eo pid,ppid,pcpu,pmem,comm,args --sort=-pcpu | head -25
```

## 13. Trạng thái lần chạy thành công

Backend stack đã start thành công và các endpoint sau trả `200 OK`:

```text
http://127.0.0.1:3000/
http://127.0.0.1:3000/server/health
http://127.0.0.1:3001/health
http://127.0.0.1:3002/health
http://127.0.0.1:3003/health
http://127.0.0.1:3004/health
http://127.0.0.1:3005/health
http://127.0.0.1:3006/health
http://127.0.0.1:3007/health
http://127.0.0.1:3009/health
```

Lưu ý: health OK chỉ chứng minh service boot được. Muốn chơi game end-to-end vẫn cần seed data production/local cho map, NPC, item, user, inventory. Nếu client mở được nhưng game thiếu map/NPC/item hoặc không vào được gameplay, bước tiếp theo là kiểm tra seed data trong MySQL.
