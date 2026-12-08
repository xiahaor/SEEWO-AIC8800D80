@echo off
chcp 65001 >nul
setlocal EnableExtensions
title 希沃 MT61A-SHH 无线网卡 一键安装 v2
color 0B
set "BASE=%~dp0"
set "LOG=%BASE%安装日志.txt"
set "RESULT=%BASE%安装结果.txt"
set "HASDEV=1"
set "OK=0"

net session >nul 2>&1
if errorlevel 1 (
  echo 正在申请管理员权限，请在弹窗里点“是” ...
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)

cd /d "%BASE%"
>>"%LOG%" echo.
>>"%LOG%" echo ===== AIC8800 install start %date% %time% =====

echo ==========================================================
echo   希沃 MT61A-SHH  无线网卡  一键安装  v2
echo   设备：USB\VID_A69C  AIC8800   适用于 Windows 10/11 64 位
echo ==========================================================
echo   安装日志：安装日志.txt     状态报告：安装结果.txt
echo.

if not exist "驱动\aicloadfw_16.2.32.430\aicloadfw.inf" goto :bad_struct
if not exist "驱动\aicusbwifi_6.40.60.192\aicusbwifi.inf" goto :bad_struct

echo [0/4] 检查设备 ...
powershell -NoProfile -Command "if((Get-PnpDevice -EA 0 | Where-Object {$_.InstanceId -match 'VID_A69C'}).Count -gt 0){exit 0}else{exit 1}"
if errorlevel 1 goto :no_dev
echo     检测到 AIC 设备（VID_A69C）
goto :install_loader

:no_dev
set "HASDEV=0"
echo     [提示] 当前未检测到 VID_A69C 设备，可能未开机或未接好。
echo            仍会安装驱动包，重启后自动生效；也可稍后重跑本程序。
goto :install_loader

:install_loader
echo.
echo [1/4] 安装固件加载器 aicloadfw 16.2.32.430 ...
>>"%LOG%" echo [1/4] pnputil add-driver aicloadfw
pnputil /add-driver "驱动\aicloadfw_16.2.32.430\aicloadfw.inf" /install >>"%LOG%" 2>&1
if errorlevel 1 (echo     [警告] pnputil 返回非 0，请查看 安装日志.txt) else (echo     完成)
echo.

echo [2/4] 等待固件写入芯片，最长 60 秒 ...
if "%HASDEV%"=="0" goto :skip_wait
powershell -NoProfile -Command "$ok=$false; for($n=1;$n -le 12;$n++){ pnputil /scan-devices | Out-Null; if((Get-PnpDevice -EA 0 | Where-Object {$_.InstanceId -match 'PID_8801'}).Count -gt 0){$ok=$true; break}; Write-Host ('    第 '+$n+' 次检查：还没有 8801，5 秒后再试 ...'); Start-Sleep -Seconds 5 }; if($ok){Write-Host '    芯片已唤醒：8801 已出现'; exit 0}else{Write-Host '    60 秒内没检测到 8801，继续安装网卡驱动'; exit 1}"
if errorlevel 1 echo     [提示] 如最终失败，请重启一次后再运行本程序。
goto :install_wifi

:skip_wait
echo     跳过等待（当前未检测到设备；重启后会自动走固件加载流程）。
goto :install_wifi

:install_wifi
echo.
echo [3/4] 安装无线网卡驱动 aicusbwifi 6.40.60.192 ...
>>"%LOG%" echo [3/4] pnputil add-driver aicusbwifi
pnputil /add-driver "驱动\aicusbwifi_6.40.60.192\aicusbwifi.inf" /install >>"%LOG%" 2>&1
if errorlevel 1 (echo     [警告] pnputil 返回非 0，请查看 安装日志.txt) else (echo     完成)
pnputil /scan-devices >nul 2>&1
ping -n 6 127.0.0.1 >nul 2>&1
echo.

echo [4/4] 检查结果并生成 安装结果.txt ...
call :status
if errorlevel 1 goto :fail
goto :success

:success
echo.
echo ==========================================================
echo   [成功] 已检测到 AIC USB WiFi 网卡
echo   请点右下角网络图标连接 WiFi。
echo ==========================================================
>>"%LOG%" echo ===== result: SUCCESS =====
set "OK=1"
goto :finish

:fail
echo.
echo ==========================================================
echo   [未确认成功] 未检测到 AIC USB WiFi 网卡
echo   请看 安装结果.txt 和 安装日志.txt，并按 README.txt 排查
echo   最常见处理：重启一次，再运行本程序。
echo ==========================================================
>>"%LOG%" echo ===== result: NOT CONFIRMED =====

:finish
echo.
pause
exit /b %OK%

:bad_struct
echo [错误] 找不到驱动文件；请确认整个文件夹完整复制到硬盘后再运行。
>>"%LOG%" echo [ERROR] driver files missing
pause
exit /b 2

:status
powershell -NoProfile -ExecutionPolicy Bypass -Command "$o=@(); $o+='===== AIC 设备（VID_A69C）====='; $d=@(Get-PnpDevice -EA 0 | Where-Object {$_.InstanceId -match 'VID_A69C'}); if($d.Count -eq 0){$o+='  （未检测到）'} else {$o+=($d | ForEach-Object {'  '+$_.FriendlyName+'  |  '+$_.Status+'  |  问题码 '+$_.ProblemCode+'  |  '+$_.InstanceId})}; $o+=''; $o+='===== AIC 网卡 ====='; $a=@(Get-NetAdapter -EA 0 | Where-Object {$_.InterfaceDescription -match 'AIC'}); if($a.Count -eq 0){$o+='  （未检测到）'} else {$o+=($a | ForEach-Object {'  '+$_.Name+'  |  '+$_.InterfaceDescription+'  |  '+$_.Status+'  |  MAC '+$_.MacAddress})}; $o+=''; $o+='===== netsh wlan ====='; $o+=@(netsh wlan show interfaces | ForEach-Object {'  '+$_}); $o+=''; $o+='===== DriverStore 中的 AIC 包 ====='; $o+=@(pnputil /enum-drivers | Select-String -Pattern 'aicloadfw|aicusbwifi' | ForEach-Object {'  '+$_.Line.Trim()}); $o | ForEach-Object {Write-Host $_}; $o | Out-File -FilePath '%RESULT%' -Encoding UTF8; if($a.Count -gt 0){exit 0}else{exit 1}"
if errorlevel 1 exit /b 1
exit /b 0
