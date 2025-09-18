PYTHON ?= python
APP_MODULE = app.main:app
PORT ?= 8000
IMAGE ?= fastapi-nuitka:latest

.PHONY: install dev run test nuitka docker-build docker-run clean

install:
	$(PYTHON) -m venv .venv && . .venv/bin/activate && pip install -r requirements.txt

dev:
	uvicorn $(APP_MODULE) --reload --port $(PORT)

run:
	uvicorn $(APP_MODULE) --host 0.0.0.0 --port $(PORT)

test:
	pytest -q

nuitka:
	bash build_nuitka.sh

docker-build:
	docker build -t $(IMAGE) .

docker-run:
	docker run --rm -p $(PORT):8000 $(IMAGE)

clean:
	rm -rf dist run_server.build run_server.dist run_server.bin *.dist *.build
