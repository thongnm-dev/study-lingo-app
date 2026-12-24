.PHONY: run worker migrate sqlc lessons test lint build

run:
	go run ./cmd/langloop api

worker:
	go run ./cmd/langloop worker

migrate:
	go run ./cmd/langloop migrate

sqlc:
	go run github.com/sqlc-dev/sqlc/cmd/sqlc@v1.31.1 generate

lessons:
	go run ./cmd/lessoncheck $(FILES)

test:
	go test -race ./...

lint:
	golangci-lint run ./...

build:
	go build -trimpath -o bin/langloop ./cmd/langloop
