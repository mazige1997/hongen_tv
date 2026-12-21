//! 洪恩识字 TV 协议核心 (Rust)。
//! 由 Flutter 版 lib/core 完整移植: 签名/加密/设备标识/端点表/HTTP 客户端。
//! 所有协议输出均与 legacy_flutter/test/protocol_test.dart 的断言一致。

pub mod constants;
pub mod crypto;
pub mod device;
pub mod endpoints;
pub mod hosts;
pub mod net;
pub mod signer;
