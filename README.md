# devops-practices

Практические задания по дисциплине «Введение в DevOps».
Баранов Андрей Павлович, группа БСБО-23-25.

| Папка | Что внутри |
|---|---|
| `pz2/` | ПЗ2: Go + PostgreSQL, multi-stage Dockerfile, docker-compose |
| `runner/` | self-hosted раннер GitHub Actions (контейнер) |
| `.github/workflows/pz3-deploy.yml` | ПЗ3: деплой и тесты на self-hosted раннере |
| `pz4/legacy/docker-compose.yml` | ПЗ4: старый стек Mattermost 9.5 + MySQL 8.0 |
| `pz4/docker-compose.prod.yml` | ПЗ4: новый стек Mattermost 12.0.1 + PostgreSQL 15 |
| `pz4/migration-assist/` | ПЗ4: образ с официальной утилитой migration-assist |
| `.github/workflows/migration.yml` | ПЗ4: идемпотентная миграция MySQL → PostgreSQL (ветка `migration`) |
| `pz5/syspulse/` | ПЗ5: CLI-утилита syspulse на Go |
| `pz5/nexus/setup-nexus.sh` | ПЗ5: настройка Nexus (APT-репозиторий, пользователь deployer) через REST API |
| `.github/workflows/publish-deb.yml` | ПЗ5: сборка .deb, публикация в Nexus, проверка через apt (ветка `release`) |

Запуск ПЗ2 локально:
```
cd pz2
cp .env.example .env
docker compose up -d --build
curl http://localhost:8080/api/items
```
