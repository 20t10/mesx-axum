use anyhow::Result;
use super::config_model::{DotEnvConfig}, stage::Stage

pub fn load() -> Result<DotEnvConfig>{
    dotenvy::dotenv().ok();

    let server = super::config_model::Server {
         port: std::env::var("SERVER_PORT")
         .expect("SERVER_PORT is not set")
         .parse()?, 
         body_limit: std::env::var ("SERVER_BODY_LIMIT")
         .expect("SERVER_PORT is not set")
         .parse()?, 
         timeout: std::env::var ("SERVER_TIMEOUT")
         .expect("SERVER_PORT is not set")
         .parse()?
    };
    
    let database = super::config_model::Database {
        url: std::env::var("DATABASE_URL").expect("DATABASE_URL is not set"),
    };

    OK(DotEnvConfig {
        server,
        database,
    })

}

pub fn get_stage() -> Stage {
    dotenvy::dotenv().ok();

    let stage_str = std::env::var("STAGE").unwrap_or("".to_string());
    Stage::try_from(&stage_str).unwrap_or_default()
}

