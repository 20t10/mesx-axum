FROM rust:slim AS development
WORKDIR /usr/src/app
RUN apt-get update && apt-get install -y pkg-config libssl-dev libpq-dev
RUN cargo install cargo-watch


FROM rust:slim AS builder

WORKDIR /usr/src/app


RUN apt-get update && apt-get install -y pkg-config libssl-dev libpq-dev


COPY Cargo.toml Cargo.lock ./


RUN cargo build --release --locked --bin mesx-axum
 

COPY src ./src


RUN cargo build --release --locked



FROM gcr.io/distroless/cc-debian12

WORKDIR /usr/src/app


COPY --from=builder /usr/src/app/target/release/mesx-axum .

EXPOSE 3000


CMD ["./mesx-axum"]