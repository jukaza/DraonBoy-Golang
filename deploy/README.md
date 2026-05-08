# Test Deploy

Infra test cho VPS nam trong `docker-compose.test.yml`.

Chay tu thu muc nay:

```bash
docker compose -f docker-compose.test.yml up -d
docker compose -f docker-compose.test.yml ps
```

Tat infra:

```bash
docker compose -f docker-compose.test.yml down
```

DB ports chi bind vao `127.0.0.1`, nen muon xem bang Navicat thi dung SSH tunnel toi VPS.

Thong tin test:

- Username: `jukaza`
- MySQL: `127.0.0.1:3306`
- PostgreSQL: `127.0.0.1:5432`, database `admin_db`
- MongoDB: `127.0.0.1:27017`, auth database `admin`
- Redis: `127.0.0.1:6379`
- RabbitMQ: `127.0.0.1:5672`, management UI `127.0.0.1:15672`
- NATS: `127.0.0.1:4222`, monitor `127.0.0.1:8222`
