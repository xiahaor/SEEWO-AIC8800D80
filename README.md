# AIC8800 Windows 驱动 · 希沃 MT61A-SHH

> 给重装 Windows 后无线网卡消失的 **希沃 MT61A-SHH（OPS 模块）** 用的离线恢复包。
> 无线模块为 **AIC8800（USB `VID_A69C`）**；驱动为 AIC 原厂 WHQL 签名文件，本仓库只做整理、安装脚本与校验，**未修改驱动本体**。
>
> 非官方项目，与 AIC、视源/希沃、Microsoft 均无隶属关系；详见 [NOTICE.md](NOTICE.md)。

## 适用设备

| 项 | 值 |
|---|---|
| 机型 | 希沃 MT61A-SHH（OPS / 插卡电脑） |
| 无线模块 | AIC8800（USB `VID_A69C`） |
| 系统 | Windows 10 / 11 **64 位** |
| 网卡名称 | `AIC USB WiFi` |

> 其它 AIC 芯片、或 PID 不同的设备请勿直接使用（除非确认是 `PID_8800` → `PID_8801&MI_02` 的枚举方式）。

## 为什么必须“两步安装”

AIC8800 出厂芯片里没有固件，每次开机都要由**固件加载器**把固件写进芯片，芯片才会从空片状态（`PID_8800`）变成网卡（`PID_8801`），再由**无线网卡驱动**接管：

| 步骤 | 驱动包 | 认的硬件 ID | 作用 |
|---|---|---|---|
| 1 | `aicloadfw` 16.2.32.430 | `USB\VID_A69C&PID_8800` | 灌固件 |
| 2 | `aicusbwifi` 6.40.60.192 | `USB\VID_A69C&PID_8801&MI_02` | 上网 |

少装任何一步都连不上 WiFi。市面上的“万能驱动 / 驱动精灵”带的版本只认别的 PID，装不对。

## 快速开始

1. 到本仓库右侧 **Releases** 下载 `SEEWO-MT61A-SHH_AIC8800_driver_v2_2026-12-08.zip`（GitHub 附件名为 ASCII；也可以直接 clone 本仓库用仓库文件）；
2. 解压到硬盘（例如 `D:\希沃MT61A-SHH_无线驱动_v2`），**不要**在 U 盘或压缩包里直接运行；
3. 双击 `一键安装.cmd` → 管理员弹窗点“是”；
4. 看结果：窗口显示 `[成功]`，或运行 `检查状态.cmd` 显示 `[OK]`；然后点右下角 WiFi 图标连接。

安装过程约 1–2 分钟；日志写在 `安装日志.txt`，状态报告在 `安装结果.txt`。

## 仓库结构

```
.
├─ 一键安装.cmd                  # 一键安装（主程序）
├─ 检查状态.cmd                  # 只读状态检查
├─ 卸载驱动.cmd                  # 从 DriverStore 卸载（回滚）
├─ README.txt                    # 离线包内的说明（随包分发）
├─ 版本记录.txt                  # 包内变更记录
├─ SHA256SUMS.txt                # 包内文件校验值
├─ 驱动/
│  ├─ aicloadfw_16.2.32.430/     # 固件加载器（自动安装）
│  ├─ aicusbwifi_6.40.60.192/    # 无线网卡驱动（自动安装）
│  └─ 备用_旧版加载器_15.46.14.807/  # 默认不安装
├─ docs/                         # 安装 / 排查 / 校验 / 原包分析
├─ tools/                        # 校验与打包脚本
└─ .github/                      # Issue 模板、CI
```

> **Release 附件**：主包 `SEEWO-MT61A-SHH_AIC8800_driver_v2_2026-12-08.zip`；可选原厂包 `AIC8800D80_original-package_20241114.zip`（即包内说明里的“可选_原厂包”）。GitHub 会改写非 ASCII 附件名，所以附件统一用 ASCII 文件名。

## 驱动版本

| 包 | 版本 | 日期 | 说明 |
|---|---|---|---|
| aicloadfw | 16.2.32.430 | 2023-01-07 | 默认安装 |
| aicloadfw | 15.46.14.807 | 2022-09-01 | 备用，默认不装 |
| aicusbwifi | 6.40.60.192 | 2024-05-08 | 网卡驱动 |

## 签名与校验

- 3 个 `.cat` 为 **Microsoft WHQL 签名**（Microsoft Windows Hardware Compatibility Publisher），带 Authenticode 时间戳；
- 3 个 `.sys` 另带 **AIC Semiconductor (Shanghai)** 的 DigiCert 代码签名；
- 三套 **INF / SYS 的哈希都包含在对应 `.cat` 中**（已核对），即文件与 WHQL 认证时逐字节一致。

校验方法（Windows PowerShell，在本目录执行；无输出即全部一致）：

```powershell
Get-Content .\SHA256SUMS.txt -Encoding UTF8 | ForEach-Object {
  $h,$p = $_ -split '\s+',2
  if((Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash -ne $h){ "FAIL: $p" }
}
```

更详细的证书链与逐文件哈希见 [docs/verify.md](docs/verify.md)。CI 也会在每次 push 时校验 `SHA256SUMS.txt`。

## 文档

- [安装说明（含手动安装）](docs/install.md)
- [故障排查 / 错误码](docs/troubleshooting.md)
- [签名与哈希校验](docs/verify.md)
- [原始整理包分析报告](docs/analysis.md)
- [变更记录](CHANGELOG.md)

## 常见问题

**Q：装完还是没 WiFi？**
先看 `安装结果.txt` 和 `安装日志.txt`，再按 [故障排查](docs/troubleshooting.md) 的顺序处理；最常见的是重启一次再跑一遍。

**Q：重启后无线又没了？**
加载器每次开机都会重新灌固件，属正常现象。若设备一直停在 8800，见故障排查里的“先只装加载器”步骤。

**Q：Windows 更新后无线消失？**
Windows Update 可能推送别的 AIC 驱动覆盖本驱动。先运行 `检查状态.cmd` 确认是被换掉，再重跑 `一键安装.cmd`。

**Q：为什么包里有两个版本的加载器？**
Windows 会按 `DriverVer` 优先选新版（16.2.32.430）；旧版默认不装，只在怀疑新版加载器异常时手动对照（未验证）。

**Q：能用在别的机器上吗？**
仅适用于 `VID_A69C` 且枚举为 `8800 → 8801` 的设备（本机为希沃 MT61A-SHH）。其它设备请勿直接使用。

## 状态与限制

- 驱动本体与原始整理包逐字节相同；v2 的安装脚本为整理重写版，**尚未在全新 Windows 上做完整实测**（驱动文件来自原包，未改动）；
- 32 位系统不适用（INF 仅含 amd64）；
- 安装内核驱动有风险，请先创建系统还原点。

## 免责声明与许可

- 本项目为**非官方**整理，与 AIC Semiconductor、视源股份/希沃（CVTE/seewo）、Microsoft 均无隶属或授权关系；
- `驱动/` 内的二进制版权归 **AIC Semiconductor (Shanghai) Co., Ltd.**，WHQL 目录签名由 Microsoft 签发；本仓库未修改这些文件，仅为设备维护目的收集分发，如权利人认为不妥请联系移除；
- 本仓库的脚本与文档采用 **MIT** 许可（见 [LICENSE](LICENSE)），**不覆盖** `驱动/` 下的二进制文件；
  也不覆盖 Release 中的原厂完整包。GitHub 显示的 “MIT” 标签仅代表仓库的代码/文档部分；

- 商标归各自权利人；使用风险自负。

详细条款见 [NOTICE.md](NOTICE.md)。

## 贡献

欢迎提 Issue / PR。反馈安装问题时请附上：

1. `安装结果.txt`
2. `安装日志.txt`
3. 设备管理器里 `VID_A69C` 设备的**状态**与**问题代码**
4. `winver` 截图或版本号

Issue 模板见 [.github/ISSUE_TEMPLATE/bug_report.md](.github/ISSUE_TEMPLATE/bug_report.md)。
