# nrovoz

> Dự án NRO nextjs/golang của **jukaza / Phạm Thắng** với mục đích học tập nghiên cứu. Viết lại toàn bộ game gốc theo hướng hiện đại hơn

`nrovoz` là workspace tổng hợp cho một hệ thống game online kiểu Ngọc Rồng, gồm client game Java/LibGDX, web Next.js, admin CMS, API Gateway, các microservice NestJS, realtime game service bằng Go và bộ hạ tầng Docker/Nginx. Source này đã được tách lại thành dự án của jukaza, không còn phụ thuộc vào metadata Git cũ của chủ dự án trước.

## Tổng Quan

| Hạng mục | Công nghệ chính | Vai trò |
| --- | --- | --- |
| Client game | Java, LibGDX, Gradle | Game desktop/html, assets, HUD, NPC, websocket client |
| Web người chơi | Next.js, React, Redux | Trang người chơi, đăng ký, đăng nhập, shop, nạp/quản lý tài khoản |
| Web CMS | Next.js, React | Trang quản trị, OTP, quản lý player, bài viết, acc/shop |
| Backend API | NestJS, TypeScript | API Gateway, Swagger, JWT, REST, gateway tới gRPC services |
| Microservices | NestJS, gRPC, TypeORM | Auth, user, item, disciple, pay, admin, social, game-data, queue |
| Realtime | NestJS Socket.IO, Go WebSocket | Kênh game realtime, state sync, multiplayer/session |
| Hạ tầng | Docker Compose, Nginx, Redis, NATS, RabbitMQ, MySQL, MongoDB, Postgres | Môi trường chạy local/test/deploy |

## Cấu Trúc Thư Mục

| Thư mục | Mô tả |
| --- | --- |
| `ngoc-rong-online/` | Client game Java/LibGDX. Chứa assets, màn hình game, HUD, NPC, item, websocket client, launcher desktop/html. NPC admin đã được đổi sang `admin_jukaza`, tên hiển thị `soulmate`, server `nrovoz`. |
| `dragonboy-web/` | Frontend Next.js cho người chơi. Gồm landing/user pages, shop, sự kiện, chatbot, Redux state và API calls tới backend. |
| `dragonboy-web-cms/` | Frontend Next.js cho admin/CMS. Dùng để đăng nhập OTP, quản lý người chơi, bài viết, acc và các nghiệp vụ quản trị. |
| `dragonboy-api-gateway/` | API Gateway NestJS. Là cửa ngõ REST/Swagger, xử lý JWT/guard, kết nối các gRPC service, dashboard backend, docs RAG/chatbot và các route public cho web/client. |
| `dragonboy-auth-service/` | Service xác thực tài khoản. Quản lý register/login, JWT, OTP/email template, auth database và proto `auth`. |
| `dragonboy-user-service/` | Service user/profile/game state. Lưu thông tin người chơi, data nhân vật, kết nối dữ liệu user cho game và web. |
| `dragonboy-item-service/` | Service item/inventory. Quản lý vật phẩm, inventory, item database và proto `item`. |
| `dragonboy-disciple-service/` | Service đệ tử. Tách nghiệp vụ đệ tử/pet ra khỏi user service, dùng gRPC và database riêng. |
| `dragonboy-pay-service/` | Service thanh toán/ví. Xử lý nạp tiền, giao dịch, wallet/payment flow và callback liên quan. |
| `dragonboy-admin-service/` | Service admin/editor/partner/cashier. Xử lý bài viết, editor, cashier, partner đăng bán acc, outbox/saga và các nghiệp vụ quản trị. |
| `dragonboy-social-network-service/` | Service social/chat/comment/notification. Phụ trách bài đăng, bình luận, chat nhóm, thông báo và proto social-network. |
| `dragonboy-game-data-service/` | Service master data game. Quản lý NPC base, spawn data, map/item/shop data cho client và API Gateway. |
| `dragonboy-queue-service/` | Service async queue/email. Dùng RabbitMQ và mailer để xử lý tác vụ nền như email/thông báo. |
| `dragonboy-game-service/` | Game service NestJS Socket.IO. Xử lý realtime theo hướng Node/Nest, Redis adapter, NATS/RabbitMQ và session game. |
| `dragonboy-game-service-go/` | Game service Go WebSocket low-latency. Module mới là `github.com/jukaza/game-service-go`, gồm loop realtime, hub websocket, protocol binary, Redis/NATS integration. |
| `dragonboy-nginx-service/` | Cấu hình hạ tầng Docker Compose và Nginx. Chứa MySQL init SQL, reverse proxy, Redis, RabbitMQ, Mongo, Postgres, pgAdmin, RedisInsight. |
| `deploy/` | Compose test/deploy tổng hợp để dựng nhiều service cùng lúc. Phù hợp dùng trên server staging/test. |
| `docs/` | Tài liệu chạy local và ghi chú vận hành chung cho workspace. |
| `.local-bin/`, `.local-infra/`, `.local-logs/` | Thư mục hỗ trợ local: binary, data hạ tầng local, log khi chạy service. Không nên đưa lên production artifact. |
| `.vscode/` | Cấu hình editor local. |

## Luồng Chạy Chính

1. Người chơi dùng `ngoc-rong-online` hoặc `dragonboy-web`.
2. Web/client gọi REST/WebSocket tới `dragonboy-api-gateway` hoặc game realtime service.
3. API Gateway xác thực JWT, validate request và gọi gRPC tới các service nội bộ.
4. Mỗi service sở hữu database/nghiệp vụ riêng: auth, user, item, pay, social, admin, game-data.
5. Realtime game có hai hướng: `dragonboy-game-service` bằng NestJS Socket.IO và `dragonboy-game-service-go` bằng Go WebSocket.
6. Redis, NATS, RabbitMQ được dùng cho cache, pub/sub, queue và đồng bộ trạng thái.

## Tên Và Nhận Diện Dự Án

| Trường | Giá trị |
| --- | --- |
| Chủ dự án | jukaza / Phạm Thắng |
| Tên dự án | nrovoz |
| Email hỗ trợ | `jukaza208@gmail.com` |
| Server hiển thị | `nrovoz` |
| NPC admin | `soulmate` |
| Code key NPC | `admin_jukaza` |
| GitHub/module Go | `github.com/jukaza/game-service-go` |
| Domain dự kiến | `nrovoz.com` |

## Cách Chạy Nhanh

Chạy từng service riêng lẻ:

```bash
cd dragonboy-api-gateway
npm install
npm run start:dev
```

Chạy web người chơi:

```bash
cd dragonboy-web
npm install
npm run dev
```

Chạy CMS admin:

```bash
cd dragonboy-web-cms
npm install
npm run dev
```

Build client game:

```bash
cd ngoc-rong-online
bash ./gradlew clean compileJava
```

Chạy hạ tầng local bằng compose:

```bash
cd dragonboy-nginx-service
docker compose up -d redis nats rabbitmq mysql-nro mongo postgres
```

---

Maintained by **jukaza / Phạm Thắng**.
