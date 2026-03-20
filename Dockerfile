FROM golang:alpine AS builder
ARG CGO_ENABLED=0
WORKDIR /go/src/github.com/rclone/rclone/
RUN echo "**** Set Go Environment Variables ****" && \
    go env -w GOCACHE=/root/.cache/go-build
RUN echo "**** Install Dependencies ****" && \
    apk add --no-cache \
        make \
        bash \
        gawk \
        git
COPY go.mod .
COPY go.sum .
COPY lib/ ./lib/
COPY patches/session_ibmi_patch.go /tmp/session_ibmi.go
RUN rm -rf patches/
RUN echo "**** Download Go Dependencies ****" && \
    go mod download -x
RUN echo "**** Verify Go Dependencies ****" && \
    go mod verify
COPY . .
#### Patch go-smb2 for IBM i
RUN echo "**** Update go-smb2 to latest ****" && \
    go get github.com/cloudsoda/go-smb2@main && \
    go mod tidy
RUN echo "**** Patch go-smb2 for IBM i ****" && \
    SMB2DIR=$(go list -m -f '{{.Dir}}' github.com/cloudsoda/go-smb2) && \
    chmod -R u+w "$SMB2DIR" && \
    cp /tmp/session_ibmi.go "$SMB2DIR/session.go"
##end patch
RUN --mount=type=cache,target=/root/.cache/go-build,sharing=locked \
    echo "**** Build Binary ****" && \
    make
RUN echo "**** Print Version Binary ****" && \
    ./rclone version
# Begin final image
FROM alpine:latest
RUN echo "**** Install Dependencies ****" && \
    apk add --no-cache \
        ca-certificates \
        fuse3 \
        tzdata && \
    echo "Enable user_allow_other in fuse" && \
    echo "user_allow_other" >> /etc/fuse.conf
COPY --from=builder /go/src/github.com/rclone/rclone/rclone /usr/local/bin/
RUN addgroup -g 1009 rclone && adduser -u 1009 -Ds /bin/sh -G rclone rclone
ENTRYPOINT [ "rclone" ]
WORKDIR /data
ENV XDG_CONFIG_HOME=/config