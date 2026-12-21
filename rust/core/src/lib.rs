//! 洪恩识字 TV 协议核心 (Rust)。
//! 协议核心: 签名/加密/设备标识/端点表/HTTP 客户端。
//! 所有协议输出均与协议回归测试断言一致。

pub mod constants;
pub mod crypto;
pub mod device;
pub mod endpoints;
pub mod hosts;
pub mod net;
pub mod signer;
