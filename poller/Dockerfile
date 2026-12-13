FROM --platform=$BUILDPLATFORM golang:1.27.5-alpine3.25 AS build
ARG TARGETOS
ARG TARGETARCH
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH \
    go build -trimpath -ldflags="-s -w" -o /out/repo-poller .

FROM gcr.io/distroless/static-debian13:nonroot
COPY --from=build /out/repo-poller /repo-poller
USER nonroot:nonroot
ENTRYPOINT ["/repo-poller"]
