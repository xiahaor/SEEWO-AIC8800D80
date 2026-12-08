# 签名与哈希校验

## 1. 签名概况

| 文件 | 签名者 | 有效期 | 时间戳 |
|---|---|---|---|
| 3 个 `.cat` | **Microsoft Windows Hardware Compatibility Publisher**（Microsoft Third Party Component CA 2012/2014 → Microsoft Root CA 2010） | 1 年 | 有（Authenticode timestamp，OID `1.3.6.1.4.1.311.3.3.1`） |
| 3 个 `.sys` | **AIC Semiconductor (Shanghai) Co., Ltd.**（DigiCert Trusted G4 Code Signing RSA4096 SHA384 2021 CA1） | 2021-06-16 ~ 2024-06-19 | 有 |
| `aicloadfw.inf` / `aicusbwifi.inf` | 不单独签名，但哈希被包含在对应 `.cat` 中 | — | — |

签名证书过期不影响有效性：目录签名带 Microsoft 时间戳，Windows 按签名时有效处理。

## 2. 我们如何核对“文件没被改过”

- 对 `.sys` 计算 **Authenticode PE 哈希**（排除 PE checksum 与证书表，即目录签名实际使用的那份哈希）；
- 对 `.inf` 计算原始字节的 SHA-1 / SHA-256；
- 在对应 `.cat` 中查找这些哈希 —— **三套全部命中**。

因此 `驱动/` 下的 INF / SYS 与微软 WHQL 认证时逐字节一致。

## 3. 日常校验方法

Windows PowerShell（在本仓库根目录执行；无输出即全部一致）：

```powershell
Get-Content .\SHA256SUMS.txt -Encoding UTF8 | ForEach-Object {
  $h,$p = $_ -split '\s+',2
  if((Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash -ne $h){ "FAIL: $p" }
}
```

或者运行仓库脚本（跨平台）：

```bash
python3 tools/verify_sha256sums.py
```

CI（`.github/workflows/verify.yml`）会在每次 push / PR 时执行同样的校验。

## 4. 关键文件哈希（SHA-256）

| 文件 | SHA-256 |
|---|---|
| `驱动/aicloadfw_16.2.32.430/aicloadfw.sys` | `6e3b2bcaac08fc06692b2ff29429412707b3f4a099e342999260581e16fa87ba` |
| `驱动/aicloadfw_16.2.32.430/aicloadfw.inf` | `3b2d6ab4173eee02d9a77690702003f21fe7ac5a478d225fa2b2ac16c1603c16` |
| `驱动/aicloadfw_16.2.32.430/aicloadfw.cat` | `7d4a14c79590bcfa8735156cd74cb03974e23edf08f621aca06784c75390d04a` |
| `驱动/aicusbwifi_6.40.60.192/aicusbwifi.sys` | `ae98b8a6c58eadb46db7b7563a233dd5f02cdb7acafe1d8bf901e83b692ef1aa` |
| `驱动/aicusbwifi_6.40.60.192/aicusbwifi.inf` | `9e420c11d9f8d0742d8652da063a3a79b5a5fa553eccb77bcc99898e1590bb07` |
| `驱动/aicusbwifi_6.40.60.192/aicusbwifi.cat` | `861575dd89585a133fd700abeb3f32b41318bc92577ec71969c1ae0dbb5ea580` |
| `驱动/备用_旧版加载器_15.46.14.807/aicloadfw.sys` | `f42539de7cf5cc9adc302a60114a517525d42000a2ec13a08ff511c9a1bd49c5` |

完整清单见根目录 `SHA256SUMS.txt`。

## 5. Release 附件

| 附件 | SHA-256 |
|---|---|
| `SEEWO-MT61A-SHH_AIC8800_driver_v2_2026-12-08.zip`（主包） | `07dd4cb10a7ec3e057129d5ffeeb397cb7cf2f8d336bf6f84e9ada9c663c6ebe` |
| `AIC8800D80_original-package_20241114.zip`（原厂包） | `b050281300467702a5c75075597ad21f85537434c7316fc2ea942133eb659ecf` |

> GitHub 会改写非 ASCII 附件名（中文名会被替换），所以 Release 附件统一用 ASCII 文件名；包内文件/文件夹名不变。

### 说明

原厂包为逐字节副本（内含 Windows 7~11 `Setup.exe` 与 Linux 驱动 / 固件 / 教程），仅供备用。
