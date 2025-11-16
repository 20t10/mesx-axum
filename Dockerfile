# Stage 1: Development Environment (for docker-compose)
# This stage includes cargo-watch for hot-reloading.
FROM rust:slim AS development
WORKDIR /usr/src/app
RUN apt-get update && apt-get install -y pkg-config libssl-dev libpq-dev
RUN cargo install cargo-watch

# Stage 2: Production Builder
# This stage is optimized for creating a small, release-ready binary.
FROM rust:slim AS builder

WORKDIR /usr/src/app

# Install build dependencies required by some crates (e.g., diesel/postgres).
RUN apt-get update && apt-get install -y pkg-config libssl-dev libpq-dev

# Copy dependency manifests.
COPY Cargo.toml Cargo.lock ./

# Build only the dependencies to leverage Docker layer caching.
# This step is skipped if Cargo.lock hasn't changed.
RUN cargo build --release --locked --bin mesx-axum
 
# Copy the application source code.
COPY src ./src

# Build the application binary.
# This will be fast if dependencies are already cached.
RUN cargo build --release --locked

# Stage 3: Final Production Image
# Use a minimal "distroless" image for a smaller and more secure final image.
FROM gcr.io/distroless/cc-debian12

WORKDIR /usr/src/app

# Copy only the compiled binary from the 'builder' stage.
COPY --from=builder /usr/src/app/target/release/mesx-axum .

EXPOSE 3000

# Set the command to run the application binary.
CMD ["./mesx-axum"]