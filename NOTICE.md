# 版权、商标与免责声明（NOTICE）

## 非官方

本项目为个人 / 社区整理，与 **AIC Semiconductor（上海）**、**视源股份 / 希沃（CVTE / seewo）**、
**Microsoft** 均无隶属或授权关系，不代表上述公司的官方发布。

## 驱动文件

`驱动/` 目录下的 `.inf` / `.cat` / `.sys` 来自 AIC 原厂驱动包，版权归
**AIC Semiconductor (Shanghai) Co., Ltd.**；WHQL 目录签名由 Microsoft 签发。

本仓库**未修改**这些二进制文件，仅为设备重装系统后的驱动恢复而收集、校验、分发。
若相关权利人认为该分发方式不妥，请通过 Issue 联系，我们会立即移除相关文件。

## 商标

AIC、AIC8800、希沃 / seewo、Windows、Microsoft 等均为各自权利人的商标，
本仓库仅作描述性使用，不构成任何授权或背书。

## 脚本与文档

本仓库的脚本、文档、打包工具与整理工作采用 **MIT 许可**（见 [LICENSE](LICENSE)）。
**MIT 许可不适用于 `驱动/` 下的二进制文件**，这些文件的权利仍归其原始权利人；
`驱动/` 目录内另见 [驱动/README.md](驱动/README.md)。

## Release 附件

Release 中的 `AIC8800D80_original-package_20241114.zip`（原厂完整包）同样**不是 MIT 许可**：
其中的 Windows `Setup.exe`、Linux 驱动源码/固件等版权归 AIC Semiconductor，可能另受其原始许可约束。
本仓库仅将其作为原厂备份随 Release 提供，不做任何修改或再许可。

## 使用风险

安装内核驱动存在风险（例如设备异常、系统不稳定）。使用前请自行评估，并建议创建系统还原点。
本项目按“现状”提供，不提供任何明示或暗示的担保，不对因使用造成的任何损失负责。
