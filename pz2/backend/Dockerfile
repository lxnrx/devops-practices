# ---------- Этап 1: сборка ----------
# берём образ с компилятором Go только для сборки, в итоговый образ он не попадёт
FROM golang:1.22-alpine AS builder
WORKDIR /build
# сначала копируем только файлы зависимостей: этот слой закэшируется,
# и при правке main.go модули не будут качаться заново
COPY go.mod go.sum ./
RUN go mod download
# потом исходники и сборка статического бинарника (CGO выключен, -s -w убирает отладочную инфу)
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -ldflags="-s -w" -o /out/app .

# ---------- Этап 2: запуск ----------
# distroless/static: нет shell и пакетного менеджера, запуск не от root (nonroot)
FROM gcr.io/distroless/static-debian12:nonroot
WORKDIR /app
COPY --from=builder /out/app /app/app
EXPOSE 8080
USER nonroot:nonroot
ENTRYPOINT ["/app/app"]
