# 希沃 AIC8800D80 无线驱动包 · 分析报告

- 分析对象：`希沃AIC8800D80无线驱动.zip`（7,733,086 B，SHA-256 `13712652cccea6470af7f4d117c481b5c7ca75f96b1c329b99b4c404c0abb67d`，ZIP 为 deflate 压缩）
- 分析环境：Linux 离线分析（unzip / 7z / objdump / openssl / python），**未在 Windows 真机上安装测试**
- 分析日期：2026-12-08

---

> 说明：本文分析对象是 2026-12-08 的原始整理包（v1）。v2 已按文中建议整理，见 [CHANGELOG.md](../CHANGELOG.md)。

## 一、结论摘要

1. **这是一个“重装 Windows 后恢复无线网”的离线两步驱动包**：设备为希沃 **MT61A-SHH**，无线模块 **AIC8800**（AIC Semiconductor 上海，USB `VID_A69C`）。包内是 **固件加载器 `aicloadfw`（认 PID 8800）+ 无线网卡驱动 `aicusbwifi`（认 PID 8801&MI_02）** 两套 INF/SYS，加一个一键 CMD 和厂商原始安装包备份。
2. **驱动本体真实、未被篡改**：3 个 `.cat` 均为 **微软 WHQL 签名**（Microsoft Windows Hardware Compatibility Publisher），且带 Authenticode 时间戳；三套 **INF 与 SYS 的哈希都能在对应 `.cat` 中找到**（详见 §四），说明文件与微软认证时逐字节一致。`.sys` 另外还带 **AIC Semiconductor (Shanghai) 的 DigiCert 代码签名**。
3. **包是“手工整理”的**：CMD/说明.txt/嵌套 zip 的打包时间都是 2026-12-08，`.PNF` 是 2026-11-18 从某台已装好驱动的机器 DriverStore 里带出来的缓存 —— 符合“从一台能用的机器上抓 DriverStore + 附厂商原包”的制作方式，不是厂商原版发布结构。
4. **唯一没有数字签名的可执行文件**是 `备用_devcon.exe`（微软 DevCon 10.0.19041.1，PE 安全目录为空）。它只做一步“强制绑定”保险，脚本里也允许它不存在，**可以删除**。
5. **未发现恶意行为**：CMD 只调用 `pnputil` / `powershell` / `netsh` / `devcon`，无联网、无下载、无计划任务、无服务持久化（除驱动本身）。风险主要是“内核驱动安装”本身的权限风险，而不是可疑代码。（本报告未做多引擎病毒扫描 —— 离线环境无样本库；静态审查未发现恶意行为。）

> 一句话：**这是一套签名可验证、内容自洽的 AIC8800 两步驱动离线包，可以用；用之前建议删掉 `备用_devcon.exe` 和两个 `.PNF`，并在设备管理器里核对硬件 ID 确实是 `VID_A69C`。**

---

## 二、目录结构与清单

```
希沃无线驱动_重装系统用/
├─ 一键安装无线驱动.cmd                4,005 B   2026-12-08   UTF-8、CRLF、无 BOM
├─ 先看我_说明.txt                     2,755 B   2026-12-08   UTF-8
├─ 备用_devcon.exe                    83,456 B   2019-12-07   DevCon 10.0.19041.1（无签名）
├─ DriverStore备份/
│  ├─ aicloadfw.inf_amd64_b861a15c26c9d295/   加载器 16.2.32.430（2023-01-07）
│  │    aicloadfw.inf / .cat / .sys(427,488 B) / .PNF(8,452 B, 2026-11-18)
│  ├─ aicloadfw.inf_amd64_c8d6f781842e7881/   加载器 15.46.14.807（2022-09-01）
│  │    aicloadfw.inf / .cat / .sys(420,448 B) / .PNF(8,452 B, 2026-11-18)
│  └─ aicusbwifi.inf_amd64_47b3646cb9768f37/  网卡驱动 6.40.60.192（2024-05-08）
│       aicusbwifi.Inf / .cat / .sys(1,219,688 B)
└─ 备用_原始安装包/
   └─ 原始安装包_AIC8800D80_20241114.zip     6,601,990 B（154 个条目含目录，见 §六）
```

外层 ZIP 共 15 个文件 + 1 个目录；外层与嵌套 ZIP 的 **CRC 全部通过**。

### 3 套驱动包的关键信息

| 包 | INF DriverVer | 绑定硬件 ID | 说明 |
|---|---|---|---|
| aicloadfw（2023 版） | `01/07/2023, 16.2.32.430` | `USB\VID_A69C&PID_8800` | 固件加载器；SYS 的 PE 时间戳 2023-01-07 16:02:35 |
| aicloadfw（2022 版） | `09/01/2022, 15.46.14.807` | `USB\VID_A69C&PID_8800` | 同上，旧版；PE 时间戳 2022-09-01 15:45:29 |
| aicusbwifi | `05/08/2024, 6.40.60.192` | `USB\VID_A69C&PID_8801&MI_02` 等 27 条 | 无线网卡（NDIS/Net 类）；PE 时间戳 2024-05-08 17:37:25 |

- 两个加载器 INF 除 `DriverVer` 外内容完全一致，硬件 ID 相同 ⇒ 同时装进 DriverStore 时，Windows 会按驱动日期选 **16.2.32.430**，旧版只是“备用件”。
- 网卡 INF 还包含 `8d81 / 8d83 / 8d84 / 8d85 / 88dc / 88dd / 88de …` 以及 Tenda / TP-LINK / MERCURY / FAST / Ugreen 的 OEM ID，是一个**多 OEM 通用 INF**；本机需要的 `8801&MI_02` 在其中。
- INF 里 `Class=Aic`（自定义类，加载器）和 `Class=Net`（网卡）；`LayoutFile`、`OtaKey` 等是厂商模板残留，无功能影响。

---

## 三、工作原理（与包内 INF 互相印证）

说明.txt 的说法与 INF 硬件 ID **完全对得上**：

1. **出厂/开机时空片状态**：芯片以 `USB\VID_A69C&PID_8800`（引导/空片模式）枚举；
2. **第一步**：`aicloadfw` 加载器认 `8800`，把内嵌在 `aicloadfw.sys` 里的固件灌进芯片（该 SYS 的 `.data` 段约 **351 KB**（359,424 B），远大于代码段，并含 `patch version %s`、`Boot type=`、`reboot` 等日志串，符合“固件随驱动内嵌下发”的结构；因此**不需要**额外的 `.bin` 文件，INF 里也只列了 sys 一个文件）；
3. **第二步**：芯片重新枚举为 `8801`，其中 `MI_02` 接口由 `aicusbwifi` 接管，成为 **AIC USB WiFi** 网卡（`Class=Net`，`*IfType=71` 即 802.11）；
4. **每次开机都会重走** 1→3（加载器是 `SERVICE_DEMAND_START`），所以重装系统后两个包都要在 DriverStore 里；只装网卡驱动不行，只装加载器也不上网。

> 说明.txt 里“万能驱动/驱动精灵只认 88DC”这句无法离线验证真伪，但本包 INF 确实同时覆盖 `88DC` 与 `8801`，且多 OEM 通用 —— 这句更像是经验之谈，不影响使用。

---

## 四、真伪 / 完整性 / 签名验证（本报告的核心）

### 4.1 证书链

| 文件 | 签名者 | 证书有效期 | 时间戳 |
|---|---|---|---|
| 3 个 `.cat` | **Microsoft Windows Hardware Compatibility Publisher**（链到 Microsoft Third Party Component CA 2012/2014 → Microsoft Root CA 2010） | 各 1 年（2022-03、2022-06、2024-01 起） | 有（OID `1.3.6.1.4.1.311.3.3.1`） |
| 3 个 `.sys` | **AIC Semiconductor (Shanghai) Co., Ltd.**（DigiCert Trusted G4 Code Signing RSA4096 SHA384 2021 CA1） | 2021-06-16 ~ **2024-06-19** | 有 |
| 嵌套包 `Setup.exe` | 同 AIC（DigiCert） | 同上 | 有 |
| `备用_devcon.exe` | **无签名**（PE Security Directory = 0） | — | — |

结论：**WHQL 目录签名 + 微软时间戳齐全 ⇒ 即使签名证书已过期（2025-01 等），Windows 仍按签名时有效处理**；安装不受“证书过期”影响。

### 4.2 哈希一致性（这是“没被改过”的硬证据）

方法：对 `.sys` 计算 **Authenticode PE 哈希**（排除 PE checksum 与证书表，这正是目录签名使用的那份哈希）；对 `.inf` 计算原始字节的 SHA1/SHA256；再到对应 `.cat` 中查找。

| 包 | INF 哈希在 Cat 中 | SYS Authenticode 哈希在 Cat 中 |
|---|---|---|
| aicloadfw 16.2.32.430 | ✅ SHA1 + SHA256 | ✅ SHA1 + SHA256 |
| aicloadfw 15.46.14.807 | ✅ SHA1 + SHA256 | ✅ SHA1 + SHA256 |
| aicusbwifi 6.40.60.192 | ✅ SHA1 + SHA256 | ✅ SHA1 + SHA256 |

⇒ 三套 INF/SYS 与 **微软 WHQL 认证时的文件逐字节一致**，包括 INF 本身（INF 没被改过，也就没有偷偷改硬件 ID、服务或文件路径）。

### 4.3 完整性

- 外层 ZIP `testzip()`：通过；嵌套 ZIP：通过。
- 未发现追加文件、双扩展名、隐藏数据流（Linux 环境无 ADS 概念，但 ZIP 条目清单只有上述 15 个文件）。

---

## 五、一键安装 CMD 逐段审查

| 步骤 | 实际命令 | 评价 |
|---|---|---|
| 提权 | `net session` 检测 → `powershell Start-Process -Verb RunAs` | ✅ 正确；`cd /d "%~dp0"` 处理了中文路径和空格 |
| 1/5 装加载器 | 对 `DriverStore备份\aicloadfw.inf_amd64_*` 逐个 `pnputil /add-driver … /install` | ✅ 命令正确；❌ **装了两个版本**（见问题 2） |
| 2/5 等芯片唤醒 | 每 5 秒 `pnputil /scan-devices` + PowerShell 查 `PID_8801`，最多 12 次（60 秒） | ✅ 合理；超时后仍继续（说明.txt 也提示“重启一次”） |
| 3/5 装网卡 | `pnputil /add-driver "aicusbwifi.Inf" /install` | ✅ 正确 |
| 4/5 强制绑定 | `devcon update "…\aicusbwifi.Inf" "USB\VID_A69C&PID_8801&MI_02"` | ⚠️ 可选步骤；devcon 无签名（见问题 1） |
| 5/5 结果检查 | PowerShell 汇总 `Get-PnpDevice` / `Get-NetAdapter` / `netsh wlan show interfaces` 写入 `安装结果.txt` | ✅ 设计不错，“日志可判” |

其他已核对项：UTF-8 无 BOM（`@echo off` 不会被 BOM 破坏）、`chcp 65001` 在中文行之前、`for /d` 通配与 `%%~fD`/`%%~nxD` 用法正确、带引号路径正确、无任何联网/下载/计划任务/注册表持久化操作。

### 发现的问题（按重要度）

1. **`备用_devcon.exe` 无 Authenticode 签名**（唯一未签名可执行文件）。它是微软 DevCon 10.0.19041.1（2019-12-07 构建），版本资源写 Microsoft，但没有 PE 签名；脚本以管理员权限执行它。**建议：直接删掉它**（第 4 步会自动跳过），`pnputil` 已经足够；或先核对 SHA-256 再保留。
   - 该文件 SHA-256：`40ac07fec5d9204cbb87d52bce95aaec67d37233bc3ffd9e9baf02d0b55ab912`
2. **两个版本的加载器同时安装**：二者硬件 ID 相同，Windows 按 `DriverVer` 会选 2023 版；旧版留在 DriverStore 里。正常无副作用，但排障时会看到两个 `oemXX.inf` 容易混。**建议只保留 `16.2.32.430` 一份**；若怀疑加载器不兼容，再考虑“只装旧版”的对照（未验证的必要性）。
3. **`.PNF` 是多余的机器缓存**：两个加载器目录各带一个 `.PNF`（日期 2026-11-18）是某台机器上 SetupAPI 生成的预编译缓存，跨机器/跨 Windows 版本没有意义；`pnputil` 会重建。**建议删除**，包更干净。
4. **不检查 `pnputil` 退出码**：脚本不会因某一步失败而停止；是否真正装上只能靠第 5 步输出判断。**建议**把每步输出重定向到日志（`>>安装日志.txt 2>&1`），便于远程排障。
5. **无卸载脚本**、无“系统还原点/导出旧驱动”提示：驱动类操作建议先建还原点。
6. **没有处理 Windows Update 覆盖**：日后 Windows Update 可能推送另一个 AIC 驱动并改变绑定（这是这类机器常见的“用一阵又没了”的原因之一，属经验判断，未在本机验证）。
7. 说明.txt 说“不要清理 DriverStore/INF”——保险，但表述过强；真正需要保留的是**这个文件夹**，DriverStore 本身可以被 Windows 管理。

> 总体：脚本逻辑正确、没有恶意行为，属于“能跑通”的水平；上面 1–4 是卫生问题，不影响首次安装成功。

---

## 六、嵌套的“原始安装包”内容

`原始安装包_AIC8800D80_20241114.zip`（6.6 MB，154 条目，AIC 官方风格的多平台包）：

- **Windows**：`Windows 7~11/Setup.exe`（3.29 MB，Inno Setup，32 位，版本资源 `FileVersion=1.0.0.10`、`FileDescription=AicDriver Setup`、`CompanyName=Ugreen`）。**注意**：版本资源里的公司名是 **Ugreen（绿联）** —— 这套安装器原本是 AIC 为绿联 AIC8800D80 网卡做的 OEM 安装器（网卡 INF 里确实有 `Ugreen WiFi6 Wireless USB NIC` 的 `8d85` 条目），AIC 签名后作为通用包发布。因 Inno 压缩，**离线无法列出其内部驱动文件版本**（见 §九局限）。
- **Linux**：`aic8800_linux_drvier/` 完整源码（`rwnx v6.4.3.0`，release `2024_0420`）、`fw/aic8800D80/` 固件（`fmacfw_8800d80_u02.bin` 324 KB、`lmacfw_rf_…` 228 KB、`fw_patch_…` 25 KB 等）、`.deb`（`aic8800d80fdrvpackage_2024_1022.deb`）、安装脚本、教程 PDF、Kali headers 脚本。
- **release_note.txt** 最新条目：`2024.10.22 更新驱动`；上一版 `2024.5.15 更新驱动，提供驱动安装包`。

> 这个嵌套包只作“万一要用”的备份；**日常重装直接用 `一键安装无线驱动.cmd` 即可**。它的存在也说明本包的驱动文件来源于 AIC 官方渠道。

---

## 七、使用与排障建议

**安装前**
1. 设备管理器 → 无线网卡/未知设备 → 属性 → 详细信息 → 硬件 ID，确认含 `VID_A69C`（`PID_8800` 或 `8801`）；型号确认 MT61A-SHH。
2. 把整个 `希沃无线驱动_重装系统用` 文件夹**复制到硬盘**（说明.txt 也这么写），不要在 U 盘上直接跑。
3. 建议先创建系统还原点。

**安装**
4. 双击 `一键安装无线驱动.cmd` → 管理员弹窗点“是”。
5. 成功后：设备管理器出现 **AIC USB WiFi**；`netsh wlan show interfaces` 能看到 `Physical address`（MAC）。包内 `安装结果.txt` 会给出同样的判定信息。

**失败排查顺序**
- 先看同目录的 `安装结果.txt` 与 `Get-PnpDevice` 里 `VID_A69C` 设备的 **Status/ProblemCode**；
- 设备长时间停在 `8800`（加载器没生效）→ 检查第 1 步是否成功（可手动 `pnputil /add-driver …\aicloadfw.inf /install` 看报错）、确认签名策略未拦（本包是 WHQL，正常不拦）；
- 出现 `8801` 但没有网卡 → 手动 `pnputil /add-driver …\aicusbwifi.Inf /install`，再 `pnputil /scan-devices`；
- 重启一次（每次开机加载器都会重灌固件）；
- 仍不行再考虑“只装旧版加载器 15.46.14.807”做对照（**未验证**，属排障选项）。

---

## 八、全部文件哈希（SHA-256）

| 文件 | SHA-256 |
|---|---|
| 外层 zip | `13712652cccea6470af7f4d117c481b5c7ca75f96b1c329b99b4c404c0abb67d` |
| 一键安装无线驱动.cmd | `0cdd77bd5cc5fc095024356cc8977ebb040933de7937dcb726b3601ffc0d13b6` |
| 先看我_说明.txt | `69ed5afb015785e0fcd751d2719cea28b6847292913ec2dbbd9260ae3a67ab49` |
| 备用_devcon.exe | `40ac07fec5d9204cbb87d52bce95aaec67d37233bc3ffd9e9baf02d0b55ab912` |
| 原始安装包_AIC8800D80_20241114.zip | `b050281300467702a5c75075597ad21f85537434c7316fc2ea942133eb659ecf` |
| 嵌套包内 Windows/Windows 7~11/Setup.exe | `56abf6b041c19b240bb415c54f2b53ca88955babcc3e05cc71fd5cc0953b303a` |
| aicloadfw 16.2.32.430 .cat | `7d4a14c79590bcfa8735156cd74cb03974e23edf08f621aca06784c75390d04a` |
| aicloadfw 16.2.32.430 .inf | `3b2d6ab4173eee02d9a77690702003f21fe7ac5a478d225fa2b2ac16c1603c16` |
| aicloadfw 16.2.32.430 .PNF | `d13c60e6d195913ced0a89376c7912b01836a0d094bc6e5f4815e02c3af72d20` |
| aicloadfw 16.2.32.430 .sys | `6e3b2bcaac08fc06692b2ff29429412707b3f4a099e342999260581e16fa87ba` |
| aicloadfw 15.46.14.807 .cat | `d64b061e5b6e237b9dd91cc4c92f4e3fc89bcf8e630b5ffa018b17b5fd93c49e` |
| aicloadfw 15.46.14.807 .inf | `2d83890609fdc62203e79df9f35302badd4409d9f02891adf4230219e062d2cc` |
| aicloadfw 15.46.14.807 .PNF | `fe4b49ab46aa7ac50344aaa95a1d1f1fc233fe2368f5e232a410a18b61e650ae` |
| aicloadfw 15.46.14.807 .sys | `f42539de7cf5cc9adc302a60114a517525d42000a2ec13a08ff511c9a1bd49c5` |
| aicusbwifi .cat | `861575dd89585a133fd700abeb3f32b41318bc92577ec71969c1ae0dbb5ea580` |
| aicusbwifi .Inf | `9e420c11d9f8d0742d8652da063a3a79b5a5fa553eccb77bcc99898e1590bb07` |
| aicusbwifi .sys | `ae98b8a6c58eadb46db7b7563a233dd5f02cdb7acafe1d8bf901e83b692ef1aa` |

---

## 九、分析局限（未验证的部分，明确列出）

1. **未在 Windows 真机安装**：签名、哈希、文件结构、脚本逻辑是离线可验证的；但“装完能不能上网”需真机验收（判定标准见 §七）。
2. **硬件 ID 以说明.txt 与 INF 为准**：`USB\VID_A69C&PID_8800 → 8801&MI_02` 的映射与包内 INF 自洽，但“这台 MT61A-SHH 实际是否如此枚举”未在设备上验证。
3. **嵌套 `Setup.exe` 内部文件无法离线解包**（Inno Setup + 压缩），因此无法逐版本比对它带的驱动与 `DriverStore备份` 是否完全同一版本。
4. `备用_devcon.exe` 的“官方来源”无法离线证明（无签名，只能说明它是 Microsoft DevCon 版本资源）。
5. **未做多引擎病毒扫描**（离线环境、无样本库）；但静态审查**未发现任何恶意行为**：CMD 只调用 `pnputil`/`powershell`/`netsh`/`devcon`，无联网、无下载、无计划任务，三个驱动均有 WHQL 目录签名且哈希与目录一致。本报告只把“内容审查 + 签名/哈希验证”作为技术证据。


---

## 十、v2 整理包

基于本报告的建议，本仓库同时提供 v2 整理包：

- 删除 `备用_devcon.exe` 与两个 `.PNF`；
- 旧版加载器不再自动安装；
- 安装脚本重写（日志 / 硬件预检 / 结果判定 / 退出码），新增检查与卸载脚本；
- 驱动文件逐字节未改；
- 主包与校验值见 Release 页面。

详见 [CHANGELOG.md](../CHANGELOG.md)。
