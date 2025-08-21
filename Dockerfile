# Step 1: Build the Go binary
FROM golang:1.22 AS builder

# Set working directory inside container
WORKDIR /app

# Copy go.mod and go.sum first (for caching dependencies)
COPY go.mod go.sum ./
RUN go mod download

# Copy the rest of the code
COPY . .

# Build the Go app
RUN go build -o weather-app main.go

# Step 2: Create a smaller image
FROM debian:bullseye-slim

# Install necessary certificates
RUN apt-get update && apt-get install -y ca-certificates && rm -rf /var/lib/apt/lists/*

WORKDIR /root/

# Copy binary from builder
COPY --from=builder /app/weather-app .

# Copy templates and static files
COPY --from=builder /app/templates ./templates
COPY --from=builder /app/static ./static

# Copy environment file (API key, etc.)
COPY --from=builder /app/.env .env

# Expose port
EXPOSE 8080

# Run the app
CMD ["./weather-app"]
