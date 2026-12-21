//! 设备标识 / UA / 服务器时钟 —— 逐行对应 legacy_flutter/lib/core/device/device_identity.dart。

use rand::Rng;

/// a0.g(): 36位 deviceid = uuid32 + 随机2 + 校验2。
/// 校验位 = 前34字节的和 % 256 再 XOR 0xFF。
pub fn generate_device_id() -> String {
    let mut rng = rand::thread_rng();
    let mut base = String::with_capacity(32);
    for _ in 0..32 {
        base.push(char::from_digit(rng.gen_range(0..16), 16).unwrap());
    }
    let extra = format!("{:02x}", rng.gen_range(0..256u32));
    let core = format!("{}{}", base, extra);
    let sum: u32 = core.bytes().map(|b| b as u32).sum();
    let check = format!("{:02x}", (sum % 256) ^ 0xFF);
    format!("{}{}{}", base, extra, check)
}

/// o.a(): UA 构造 —— 非法字符 (<=0x1F 或 >=0x7F) 替换为 '0'。
pub fn build_user_agent(
    app_name: &str,
    app_version: &str,
    sdk_version: &str,
    appid: &str,
    brand: &str,
    model: &str,
    os_release: &str,
    device_type: &str,
    build_display: &str,
    lang_region: &str,
) -> String {
    let ua = format!(
        "{}/{} (android: {} ; {}:{}; device:{}; {}; {}; {}; {})",
        app_name,
        app_version,
        os_release,
        brand,
        model,
        device_type,
        build_display,
        lang_region,
        appid,
        sdk_version
    );
    ua.chars()
        .map(|c| {
            let code = c as u32;
            if code > 0x1F && code < 0x7F {
                c
            } else {
                '0'
            }
        })
        .collect()
}

/// m1.d(): 服务器时钟偏移（可被 /currenttime 校准）。
pub struct ServerClock {
    offset: i64,
    pub use_local: bool,
    pub calibrated: bool,
}

impl ServerClock {
    pub fn new() -> Self {
        ServerClock {
            offset: 0,
            use_local: false,
            calibrated: false,
        }
    }

    fn now_seconds() -> i64 {
        std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .map(|d| d.as_secs() as i64)
            .unwrap_or(0)
    }

    pub fn timestamp(&self) -> i64 {
        let local = Self::now_seconds();
        if self.use_local {
            local
        } else {
            local - self.offset
        }
    }

    /// /currenttime 返回后校准（非法值防御）。
    pub fn calibrate(&mut self, server_seconds: i64) {
        if server_seconds <= 0 {
            return;
        }
        self.offset = Self::now_seconds() - server_seconds;
        self.calibrated = true;
    }
}

impl Default for ServerClock {
    fn default() -> Self {
        Self::new()
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn device_id_shape() {
        let id = generate_device_id();
        assert_eq!(id.len(), 36);
        let core = &id[..34];
        let sum: u32 = core.bytes().map(|b| b as u32).sum();
        let check = format!("{:02x}", (sum % 256) ^ 0xFF);
        assert_eq!(&id[34..], check);
    }

    #[test]
    fn user_agent_sanitizes_control_chars() {
        let ua = build_user_agent(
            "HongenWords",
            "4.5.3",
            "6.7.87",
            "1",
            "Brand\nBad",
            "Model",
            "12",
            "phone",
            "",
            "zh-CN",
        );
        assert!(!ua.contains('\n'));
        assert!(ua.contains("Brand0Bad"));
    }

    #[test]
    fn clock_calibration() {
        let mut c = ServerClock::new();
        let now = ServerClock::now_seconds();
        c.calibrate(now - 100);
        assert!(c.calibrated);
        // calibrate 后 timestamp 等于服务器时间(offset = 本地 - 服务器),即 now-100。
        assert!((c.timestamp() - (now - 100)).abs() <= 2);
        c.calibrate(0);
        assert!(c.calibrated); // 非法值不改状态
    }
}
