# Docker automation Makefile for Smart Online Assessment
# Usage:
#   make build   - Build all images
#   make run     - Run containers locally
#   make push    - Push images to Docker Hub
#   make all     - Build, run locally, and push to Docker Hub
#   make stop    - Stop running containers
#   make clean   - Remove containers and volumes

DOCKER_USERNAME ?= praju7022

.PHONY: all build run push stop clean logs

all: build run push

build:
	@echo "==> Building Docker images for ${DOCKER_USERNAME}..."
	docker compose build

run:
	@echo "==> Starting containers locally..."
	docker compose up -d

push:
	@echo "==> Checking Docker Hub login..."
	@docker info | grep -q "Username" || docker login
	@echo "==> Pushing images to Docker Hub (${DOCKER_USERNAME})..."
	docker compose push

stop:
	@echo "==> Stopping containers..."
	docker compose down

clean:
	@echo "==> Removing containers, networks, and volumes..."
	docker compose down -v

logs:
	docker compose logs -f
