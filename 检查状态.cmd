@echo off
chcp 65001 >nul
setlocal EnableExtensions
title 希沃 MT61A-SHH 无线网卡 状态检查
color 0B
set "BASE=%~dp0"
set "RESULT=%BASE%安装结果.txt"

net session >nul 2>&1
if errorlevel 1 (
  echo 正在申请管理员权限 ...
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)

cd /d "%BASE%"
echo ==========================================================
echo   希沃 MT61A-SHH 无线网卡 状态检查
echo   结果同时写入 安装结果.txt
echo ==========================================================
echo.
call :status
if errorlevel 1 goto :bad
echo.
echo ==========================================================
echo   [OK] 已检测到 AIC USB WiFi 网卡
echo ==========================================================
goto :end

:bad
echo.
echo ==========================================================
echo   [未检测到] 没有找到 AIC 网卡驱动
echo   请运行 一键安装.cmd，或按 README.txt 的“失败排查”检查
echo ==========================================================

:end
echo.
pause
exit /b

:status
powershell -NoProfile -ExecutionPolicy Bypass -Command "$o=@(); $o+='===== AIC 设备（VID_A69C）====='; $d=@(Get-PnpDevice -EA 0 | Where-Object {$_.InstanceId -match 'VID_A69C'}); if($d.Count -eq 0){$o+='  （未检测到）'} else {$o+=($d | ForEach-Object {'  '+$_.FriendlyName+'  |  '+$_.Status+'  |  问题码 '+$_.ProblemCode+'  |  '+$_.InstanceId})}; $o+=''; $o+='===== AIC 网卡 ====='; $a=@(Get-NetAdapter -EA 0 | Where-Object {$_.InterfaceDescription -match 'AIC'}); if($a.Count -eq 0){$o+='  （未检测到）'} else {$o+=($a | ForEach-Object {'  '+$_.Name+'  |  '+$_.InterfaceDescription+'  |  '+$_.Status+'  |  MAC '+$_.MacAddress})}; $o+=''; $o+='===== netsh wlan ====='; $o+=@(netsh wlan show interfaces | ForEach-Object {'  '+$_}); $o+=''; $o+='===== DriverStore 中的 AIC 包 ====='; $o+=@(pnputil /enum-drivers | Select-String -Pattern 'aicloadfw|aicusbwifi' | ForEach-Object {'  '+$_.Line.Trim()}); $o | ForEach-Object {Write-Host $_}; $o | Out-File -FilePath '%RESULT%' -Encoding UTF8; if($a.Count -gt 0){exit 0}else{exit 1}"
if errorlevel 1 exit /b 1
exit /b 0
