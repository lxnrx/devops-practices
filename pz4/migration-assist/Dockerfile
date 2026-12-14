# Образ с официальной утилитой Mattermost migration-assist
FROM golang:1.24-alpine AS build
RUN apk add --no-cache git
ENV CGO_ENABLED=0
RUN go install github.com/mattermost/migration-assist/cmd/migration-assist@latest

FROM alpine:3.20
RUN apk add --no-cache git ca-certificates
COPY --from=build /go/bin/migration-assist /usr/local/bin/migration-assist
WORKDIR /work
ENTRYPOINT ["migration-assist"]
