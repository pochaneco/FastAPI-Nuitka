# syntax=docker/dockerfile:1

# ---- Builder Stage ----
FROM python:3.11-slim AS builder
WORKDIR /app
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1

# system deps (if needed)
RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        curl \
        patchelf \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt

COPY pyproject.toml ./
COPY src ./src
COPY build_nuitka.sh ./
RUN chmod +x build_nuitka.sh && ./build_nuitka.sh

# ---- Runtime Stage ----
FROM python:3.11-slim AS runtime
WORKDIR /app
ENV PATH="/app:${PATH}" \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

# minimal shell utilities (bash) for startup wrapper
RUN apt-get update && apt-get install -y --no-install-recommends bash && rm -rf /var/lib/apt/lists/*

# copy compiled standalone directory (not onefile) contents
COPY --from=builder /app/dist /app/dist
WORKDIR /app/dist
EXPOSE 8000

# run_server.*.dist のディレクトリと実行ファイルを検出
CMD ["bash","-lc","DIR=$(find . -maxdepth 1 -type d -name 'run_server*.dist' -print -quit); cd \"$DIR\"; BIN=$(find . -maxdepth 1 -type f -perm -111 -name 'run_server*' | head -n1); echo '[INFO] starting' $BIN; exec $BIN"]