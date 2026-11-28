FROM alpine:latest

ARG GO_VERSION=1.23.5
ARG GOPROXY=https://goproxy.cn,direct
ARG GIT_REPO=https://gitee.com/zxc72/filebox.git

RUN set -eux; \
    apk update; \
    apk upgrade; \
    apk add --no-cache ca-certificates wget git; \
    \
    # 识别架构
    MARCH=$(uname -m); \
    case "$MARCH" in \
        x86_64) GOARCH=amd64 ;; \
        aarch64|arm64) GOARCH=arm64 ;; \
        *) echo "unsupported arch $MARCH"; exit 1 ;; \
    esac; \
    GO_PKG="go${GO_VERSION}.linux-${GOARCH}.tar.gz"; \
    \
    # 下载Go，解压到 /root/go
    wget -O "/tmp/${GO_PKG}" "https://dl.google.com/go/${GO_PKG}"; \
    mkdir -p /root/go; \
    tar -C /root/go --strip-components=1 -xzf "/tmp/${GO_PKG}"; \
    export PATH="/root/go/bin:$PATH"; \
    export GOPROXY=${GOPROXY}; \
    \
    # 拉源码到root下编译
    git clone --depth=1 ${GIT_REPO} /root/src; \
    cd /root/src; \
    CGO_ENABLED=0 GOOS=linux GOARCH=${GOARCH} go build -ldflags="-s -w" -o /filebox/filebox .; \
    test -s /filebox/filebox; \
    chmod +x /filebox/filebox; \
    \
    # 编译完成：清空/root全部内容、删除临时文件、卸载编译依赖
    rm -rf /root/* /tmp/*; \
    apk del git wget; \
    rm -rf /var/cache/apk/*

WORKDIR /filebox
EXPOSE 29344
ENTRYPOINT ["/filebox/filebox"]
