pub mod refusals;
pub mod spans;

use crate::json::Value;
use crate::{base64, sha256};

pub struct Fail;
pub fn run() -> Value { Value }
