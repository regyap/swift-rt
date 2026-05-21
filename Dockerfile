# Build stage
FROM swift:5.9 AS builder

WORKDIR /app

COPY Package.swift .
COPY Sources/ Sources/

RUN swift build --configuration release

# Run stage
FROM swift:5.9-slim

WORKDIR /app

COPY --from=builder /app/.build/release/swift-rt .

CMD ["./swift-rt"]
