//! 全局常量 —— 全部来自逆向确证(legacy_flutter/lib/core/constants/app_constants.dart)。

pub const APP_ID: &str = "1";
pub const APP_KEY_PRODUCTION: &str = "XEiZxtAXZVvL8yAiPVGe1jPYcazuhxx7";
pub const APP_KEY_STAGING: &str = "qwertyusdfghjklzxcvbnm1234567890";
pub const APP_NAME: &str = "HongenWords";
pub const SDK_VERSION: &str = "6.7.87";
pub const APP_VERSION: &str = "4.5.3";
pub const APP_CHANNEL: &str = "default";
pub const PLATFORM: &str = "android";

/// 生产公钥 (1024bit X.509 SPKI) —— 紧凑格式等价 Dart 常量。
pub const PUBLIC_KEY_PRODUCTION: &str = concat!(
    "-----BEGIN PUBLIC KEY-----",
    "MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQCc8LE29SmBELWQjrwICXl/nS/",
    "KBhN/Bm9H+uLI4txnbLReCdDm5YLk9kJz2RcTjG0KgB2yJV+0e95tVwJfWRTcGbj3ispCex0XmgFry0MND/Go+qrKJINz5MK",
    "HgiwfLI/tHQXCPUaOYQx7Uo+VPnjASgTCcL0tHJswBWF6UOip5wIDAQAB",
    "-----END PUBLIC KEY-----"
);

pub const PUBLIC_KEY_STAGING: &str = concat!(
    "-----BEGIN PUBLIC KEY-----",
    "MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQC1ZIPEQHPHNiE4pB/4m+PPacXV",
    "TXcQ2gytTPNOfwcwCG477uaNG8ByB1tpDZ2bGur/nf23lMiBu83J9K/c6ZO9AIwis1iw6uh63PReTQPY65PrXF+x6zVrT",
    "j4WpQ8bXHar6CALyWG7UyzY28pv/V3cJDciaqN+N6Ne5eSL2gi0RwIDAQAB",
    "-----END PUBLIC KEY-----"
);

pub const LOG_DB_PASSWORD: &str = "kjas9kffv$%^!zxg.,";
pub const LOG_DB_NAME: &str = "data_log.db";
pub const SYNC_DB_PASSWORD: &str = "kjasdj343$%^!zxg.,";
pub const SYNC_DB_NAME: &str = "data_sync.db";
pub const IFLYTEK_APP_ID: &str = "5f9a77d2";
