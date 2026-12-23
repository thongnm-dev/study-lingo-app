.PHONY: run worker migrate test lint build

run:
	go run ./cmd/langloop api

worker:
	go run ./cmd/langloop worker

migrate:
	go run ./cmd/langloop migrate

test:
	go test -race ./...

lint:
	golangci-lint run ./...

build:
	go build -trimpath -o bin/langloop ./cmd/langloop
