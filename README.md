# devops-practices

Практические задания по дисциплине «Введение в DevOps».
Баранов Андрей Павлович, группа БСБО-23-25.

| Папка | Что внутри |
|---|---|
| `pz2/` | ПЗ2: Go + PostgreSQL, multi-stage Dockerfile, docker-compose |
| `runner/` | self-hosted раннер GitHub Actions (контейнер) |
| `.github/workflows/pz3-deploy.yml` | ПЗ3: деплой и тесты на self-hosted раннере |

Запуск ПЗ2 локально:
```
cd pz2
cp .env.example .env
docker compose up -d --build
curl http://localhost:8080/api/items
```
