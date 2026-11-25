# Vendored from https://github.com/PlakarKorp/plakar's own Dockerfile
# (tag v1.1.8), adapted to clone that pinned tag instead of relying on
# a local source tree, since this repo doesn't vendor plakar's source.

# Stage 1: Runtime base
FROM alpine:3.24@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf AS runtime-base

RUN apk add --no-cache ca-certificates

# /etc/passwd entry required by plakar's own user.Current() call.
RUN addgroup -S plakar && adduser -S -G plakar -h /home/plakar plakar

USER plakar
WORKDIR /home/plakar

ENTRYPOINT ["plakar"]

# Stage 2: Build from source
FROM golang:1.26-alpine@sha256:a2012b4a1d1f9f7e9f44e0d39b805a901e856b1dd80b4e6ee4338db547050308 AS builder

RUN apk add --no-cache git

WORKDIR /src
RUN git clone https://github.com/PlakarKorp/plakar.git . && git checkout v1.1.8

RUN CGO_ENABLED=0 go build -trimpath -v -o /plakar .

# Stage 3: Runtime image
FROM runtime-base

COPY --from=builder /plakar /usr/local/bin/plakar
