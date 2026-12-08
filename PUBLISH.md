# 发布到 GitHub 的准备清单

> **当前状态（2026-12-08）**：仓库已创建并完成首次推送 —— `main` 含 v2 提交，
> tag `v2` 已推送，CI 校验通过；**Release v2 已发布（两个附件已上传）**。
> 剩余：补充仓库 topics。以下步骤保留作为记录 / 后续版本参考。

## 0. 需要你决定 / 补充

- [x] **仓库名**：`SEEWO-AIC8800D80`（已完成）
- [x] **公开 / 私有**：已建为公开仓库；分发声明见 [NOTICE.md](NOTICE.md)
- [x] **LICENSE 版权人**：`aic8800d80-win-driver contributors`（MIT，仅脚本+文档）
- [x] **git 提交身份**：`xiahaor <122138998+xiahaor@users.noreply.github.com>`

## 1. 首次提交（已完成：commit `b26bf7f`）

```bash
cd aic8800d80-win-driver
git config user.name  "你的名字或 GitHub 用户名"
git config user.email "你的邮箱（建议用 GitHub 的 noreply 邮箱）"
git commit -m "v2: AIC8800 Windows driver pack for Seewo MT61A-SHH"
```

## 2. 创建 GitHub 仓库

**方式 A：网页**

1. GitHub → New repository
2. 名称填 `aic8800d80-win-driver`
3. **不要**勾选 “Add a README / .gitignore / license”（本仓库已有）
4. Create repository

**方式 B：gh CLI（需已登录）**

```bash
gh repo create aic8800d80-win-driver --public --source=. --remote=origin --push
```

> 若用方式 B，第 3 步的推送可跳过。

## 3. 推送（已完成：`main` 与 tag `v2`）

```bash
git remote add origin https://github.com/<你的用户名>/<仓库名>.git
git branch -M main
git push -u origin main
```

## 4. 发布 Release（已完成：v2，附件已上传）

`dist/` 已被 `.gitignore` 忽略，里面的文件只用于上传：

- `dist/SEEWO-MT61A-SHH_AIC8800_driver_v2_2026-12-08.zip` —— 主包（约 1.1 MB，由 `tools/pack.py` 确定性构建）
- `dist/AIC8800D80_original-package_20241114.zip` —— 原厂完整包（约 6.6 MB，可选下载）

> ⚠️ **GitHub 会改写非 ASCII 附件名**（实测 `测试.zip` → `default.zip`），所以 Release 附件必须用 ASCII 文件名；`tools/pack.py` 已按 ASCII 输出。

**方式 A：网页**

1. 仓库页 → Releases → Draft a new release
2. Tag：`v2`，Title：`v2 — 希沃 MT61A-SHH 无线驱动（AIC8800）`
3. 上传上面两个 zip
4. 描述可直接粘贴 `dist/RELEASE_NOTES-v2.md` 的内容
5. Publish release

**方式 B：gh CLI**

```bash
gh release create v2 dist/SEEWO-MT61A-SHH_AIC8800_driver_v2_2026-12-08.zip dist/AIC8800D80_original-package_20241114.zip \
  --title "v2 — 希沃 MT61A-SHH 无线驱动（AIC8800）" \
  --notes-file dist/RELEASE_NOTES-v2.md
```

## 5. 仓库设置（建议）

- **Description**：`希沃 MT61A-SHH（AIC8800）Windows 10/11 无线驱动离线安装包（非官方；原厂 WHQL 签名）`
- **Topics**：`aic8800`, `aic8800d80`, `seewo`, `mt61a-shh`, `windows-driver`, `wifi-driver`, `whql`
- 开启 **Issues**；wiki / projects 可关
- 可选：在仓库 About 里勾选 **Releases**、**Packages** 不必要

## 6. 以后更新版本

1. 修改脚本 / 文档后，重新生成 `SHA256SUMS.txt`：
   ```bash
   python3 tools/pack.py --update       # 更新校验清单
   python3 tools/pack.py                # 重新生成 dist/ 主包 zip
   ```
   （`pack.py` 会先校验清单与文件是否一致，再打包；可选 `--original <路径>` 复制原厂包到 dist）
2. 提交并推送；
3. 新建 tag（如 `v3`）并上传新 zip 到 Release；
4. 更新 `CHANGELOG.md`。

## 7. 检查清单（推送前）

- [ ] `python3 tools/verify_sha256sums.py` 全部通过
- [ ] 仓库内没有个人路径 / 隐私信息（`grep -r "home/"` 应为空）
- [ ] `dist/` 没有被提交（`git status` 里不出现）
- [ ] README 里的 Release 链接（“右侧 Releases”）可用
- [ ] 公开前已确认驱动二进制的分发许可（见 NOTICE.md）
