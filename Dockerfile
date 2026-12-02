FROM alpine:latest
RUN set -eux; \
    apk update; \
    apk upgrade; \
    apk add --no-cache ca-certificates wget tzdata; \
    rm -rf /var/cache/apk/*
RUN set -eux; \
    MARCH=$(uname -m); \
    case "$MARCH" in \
        x86_64) BIN_NAME="filebox-linux-amd64.bin" ;; \
        aarch64|arm64) BIN_NAME="filebox-linux-arm64.bin" ;; \
        *) echo "unsupported arch: $MARCH"; exit 1 ;; \
    esac; \
    mkdir -p /filerun; \
    wget -O "/filerun/filebox" "https://gitcode.com/deepumt/filebox/releases/download/v20251130-queue-limited/${BIN_NAME}"; \
    test -s /filerun/filebox; \
    chmod +x /filerun/filebox
WORKDIR /filerun
EXPOSE 8080
ENTRYPOINT ["/filerun/filebox", "-port", "8080"]
