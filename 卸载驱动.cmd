@echo off
chcp 65001 >nul
setlocal EnableExtensions
title 卸载 AIC 无线驱动（aicloadfw / aicusbwifi）
color 0C
set "BASE=%~dp0"

net session >nul 2>&1
if errorlevel 1 (
  echo 正在申请管理员权限 ...
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)

cd /d "%BASE%"
echo ==========================================================
echo   卸载 AIC 无线驱动
echo   将从 DriverStore 删除 aicloadfw / aicusbwifi 两个驱动包
echo   删除后设备会消失，需要重启；之后可重新运行 一键安装.cmd
echo ==========================================================
echo.
choice /c YN /n /m "确认卸载？[Y=卸载 / N=取消] "
if errorlevel 2 goto :cancel
echo.
powershell -NoProfile -ExecutionPolicy Bypass -Command "$c=''; $t=@(); foreach($l in (pnputil /enum-drivers)){ if($l -match '(oem\d+\.inf)'){$c=$matches[1]}; if($l -match 'aicloadfw|aicusbwifi' -and $c -ne ''){ if($t -notcontains $c){$t+=$c} } }; if($t.Count -eq 0){ Write-Host '  未找到 AIC 驱动包（可能已经卸载）'; exit 1 }; foreach($f in $t){ Write-Host ('  删除 '+$f); pnputil /delete-driver $f /uninstall /force }; Write-Host ''; Write-Host '  完成。请重启电脑后再按需运行 一键安装.cmd。'; exit 0"
if errorlevel 1 echo   [提示] 未删除任何驱动包，或删除过程中有错误，请查看上方输出。
echo.
pause
exit /b

:cancel
echo 已取消。
pause
exit /b
