# syntax=docker/dockerfile:1
# Multi-stage reproducible build of QSC Mainnet clients (gqrl, beacon-chain, validator)
# Source: https://github.com/techfundoffice/qsc-node
FROM ubuntu:24.04 AS builder

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl git build-essential gcc libc6-dev \
    && rm -rf /var/lib/apt/lists/*

ARG GO_VERSION=1.27.4
ARG GO_SHA256=7226736c2339719cda28fbf3a54d71aa63bcefe376e98cef00034268dab24840
ARG GO_QRL_QSC=af2eb1cd4e4989ba304279e45d661f2649ca60d1
ARG GO_QRL_BASE=f3864c46b3f94662c514105da1efaf3466394fae
ARG QRYSM_QSC=dbf7767ebba5d63511922d849a24b80574df5e76
ARG QRYSM_BASE=4b66929ddec8e46a9053401533a8da29c70b9831
ARG LIB10=276aa9f6404af0e07ad29f0de6c35ea6bf9a72e1
ARG LIB11=0686d360c1d8a202e360342c8807621f7f94c645

WORKDIR /tmp/qsc-upgrade
RUN mkdir -p src tools out \
 && curl -sSL -o go.tgz "https://go.dev/dl/go${GO_VERSION}.linux-amd64.tar.gz" \
 && echo "${GO_SHA256}  go.tgz" | sha256sum -c \
 && tar -C tools -xzf go.tgz && rm go.tgz

ENV PATH="/tmp/qsc-upgrade/tools/go/bin:${PATH}" \
    GOROOT="/tmp/qsc-upgrade/tools/go" \
    GOMODCACHE="/tmp/qsc-upgrade/gomod" \
    GOCACHE="/tmp/qsc-upgrade/gocache" \
    GOTOOLCHAIN=local CGO_ENABLED=1 GOAMD64=v1

WORKDIR /tmp/qsc-upgrade/src
RUN git clone -q https://github.com/techfundoffice/go-qrl.git \
 && cd go-qrl && git checkout -q ${GO_QRL_BASE} && git restore --source=${GO_QRL_QSC} --worktree -- . \
 && cd .. \
 && git clone -q https://github.com/techfundoffice/qrysm.git \
 && cd qrysm && git checkout -q ${QRYSM_BASE} && git restore --source=${QRYSM_QSC} --worktree -- . \
 && cd .. \
 && git clone -q https://github.com/techfundoffice/go-qrllib.git lib \
 && mkdir -p go-qrllib-v0.10.0-qsc go-qrllib-v0.11.0-qsc \
 && git -C lib archive ${LIB10} | tar -x -C go-qrllib-v0.10.0-qsc \
 && git -C lib archive ${LIB11} | tar -x -C go-qrllib-v0.11.0-qsc \
 && rm -rf lib

RUN cd /tmp/qsc-upgrade/src/go-qrl && go build -o /tmp/qsc-upgrade/out/gqrl ./cmd/gqrl \
 && cd /tmp/qsc-upgrade/src/qrysm \
 && go build -modfile=go.local.mod -tags=http2legacy -o /tmp/qsc-upgrade/out/beacon-chain ./cmd/beacon-chain \
 && go build -modfile=go.local.mod -tags=http2legacy -o /tmp/qsc-upgrade/out/validator ./cmd/validator

COPY network/BINARIES.sha256 /tmp/qsc-upgrade/out/BINARIES.sha256
RUN cd /tmp/qsc-upgrade/out && sha256sum -c BINARIES.sha256

FROM ubuntu:24.04
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl jq openssl gzip \
    && rm -rf /var/lib/apt/lists/*
COPY --from=builder /tmp/qsc-upgrade/out/gqrl /usr/local/bin/gqrl
COPY --from=builder /tmp/qsc-upgrade/out/beacon-chain /usr/local/bin/beacon-chain
COPY --from=builder /tmp/qsc-upgrade/out/validator /usr/local/bin/validator
COPY network /network
COPY scripts /scripts
RUN chmod +x /scripts/*.sh
WORKDIR /data
