FROM alpine:latest

ARG GO_VERSION=1.23.5
ARG GOPROXY=https://goproxy.cn,direct
ARG GIT_REPO=https://gitee.com/zxc72/filebox.git

RUN set -eux; \
    apk update; \
    apk upgrade; \
    apk add --no-cache ca-certificates wget git; \
    \
    MARCH=$(uname -m); \
    case "$MARCH" in \
        x86_64) GOARCH=amd64 ;; \
        aarch64|arm64) GOARCH=arm64 ;; \
        *) echo "unsupported arch $MARCH"; exit 1 ;; \
    esac; \
    GO_PKG="go${GO_VERSION}.linux-${GOARCH}.tar.gz"; \
    \
    wget -O "/tmp/${GO_PKG}" "https://dl.google.com/go/${GO_PKG}"; \
    mkdir -p /root/go; \
    tar -C /root/go --strip-components=1 -xzf "/tmp/${GO_PKG}"; \
    export PATH="/root/go/bin:$PATH"; \
    export GOPROXY=${GOPROXY}; \
    \
    git clone --depth=1 ${GIT_REPO} /root/src; \
    cd /root/src; \
    CGO_ENABLED=0 GOOS=linux GOARCH=${GOARCH} go build -trimpath -buildvcs=false -ldflags="-s -w -buildid=" -o /filerun/filebox .; \
    test -s /filerun/filebox; \
    chmod +x /filerun/filebox; \
    \
    # 重点：连隐藏文件一起清空 /root
    rm -rf /root/{,.[!.],..?}* /tmp/*; \
    apk del git wget; \
    rm -rf /var/cache/apk/*

WORKDIR /filerun
EXPOSE 29344
ENTRYPOINT ["/filebox/filebox"]
