use axum::{
    routing::get,
    Router,
};

#[tokio::main]

async fn main() {

    let app = Router::new().route("/heath_check", get(|| async { "I am ReallyReallyyy ReallyGood!" }));
    let listener = tokio::net::TcpListener::bind("0.0.0.0:3000").await.unwrap();
    axum::serve(listener, app).await.unwrap();
}