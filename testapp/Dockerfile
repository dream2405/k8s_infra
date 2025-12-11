# Build stage
FROM golang:1.21-alpine AS builder
WORKDIR /app
COPY src/main.go .
RUN go build -o testapp main.go

# Final stage
FROM alpine:latest
WORKDIR /app
COPY --from=builder /app/testapp .
EXPOSE 8080
CMD ["./testapp"]
