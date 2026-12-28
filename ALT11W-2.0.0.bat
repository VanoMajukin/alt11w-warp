@echo off
setlocal EnableExtensions DisableDelayedExpansion
chcp 65001 >nul
title ALT11W - Flowseal 2.0.0
cd /d "%~dp0" || exit /b 1
set "PS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if not exist "bin\winws2.exe" goto folder
if not exist "lua\blobs.lua" goto folder
if not exist "service.bat" goto folder
"%SystemRoot%\System32\findstr.exe" /L /C:"LOCAL_VERSION=2.0.0" service.bat >nul || goto folder
set "WCLI=%ProgramFiles%\Cloudflare\Cloudflare WARP\warp-cli.exe"
if not exist "%WCLI%" set "WCLI=%ProgramFiles%\Cloudflare\Cloudflare One Client\warp-cli.exe"
if not exist "%WCLI%" (
 echo Установите Cloudflare WARP и откройте его один раз. Не найден warp-cli.exe.
 goto fail
)
"%PS%" -NoProfile -Command "if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {exit 1}"
if errorlevel 1 (
 echo Нажмите правой кнопкой на BAT и выберите «Запуск от имени администратора».
 goto fail
)
call service.bat load_game_filter
call service.bat load_youtube_ws
call service.bat load_user_lists
cd /d "%~dp0bin" || goto fail
if not defined GameFilterTCP goto fail
if not defined GameFilterUDP goto fail
rem Based on Flowseal 2.0.0 ALT11 and discussion 19142, attachment 35878025.
rem Use only the companion WARP ranges (35878050), respecting IP exclusions.
set "FARGS=--wf-tcp-out=80,443,2053,2083,2087,2096,8443,%GameFilterTCP% --wf-udp-out=443,500,1701,2408,4500,19294-19344,50000-50100,%GameFilterUDP% %YoutubeWSOptions%"
set "FARGS=%FARGS% --blob=zero4:0x00000000"
set "FARGS=%FARGS% --lua-init=@"..\lua\blobs.lua""
set "FARGS=%FARGS% --lua-init=@"..\lua\zapret-lib.lua""
set "FARGS=%FARGS% --lua-init=@"..\lua\zapret-antidpi.lua""
set "FARGS=%FARGS% --template=i"
set "FARGS=%FARGS% --ipset-exclude="..\lists\ipset-exclude.txt" --ipset-exclude="..\lists\ipset-exclude-user.txt""
set "FARGS=%FARGS% --new"
set "FARGS=%FARGS% --template=h"
set "FARGS=%FARGS% --hostlist-exclude="..\lists\list-exclude.txt" --hostlist-exclude="..\lists\list-exclude-user.txt""
set "FARGS=%FARGS% --import=i"
set "FARGS=%FARGS% --new"
set "FARGS=%FARGS% %YoutubeWSProfile%"
set "FARGS=%FARGS% --name="Domain Quic""
set "FARGS=%FARGS% --filter-udp=443"
set "FARGS=%FARGS% --hostlist="..\lists\list-general.txt"         --hostlist="..\lists\list-general-user.txt""
set "FARGS=%FARGS% --import=h"
set "FARGS=%FARGS% --payload=quic_initial"
set "FARGS=%FARGS% --lua-desync=fake:blob=quic_google2:repeats=4"
set "FARGS=%FARGS% --lua-desync=fake:blob=quic_google3:repeats=1"
set "FARGS=%FARGS% --lua-desync=udplen:increment=32:min=1200:max=1300"
set "FARGS=%FARGS% --new"
set "FARGS=%FARGS% --name="Discord Voice""
set "FARGS=%FARGS% --filter-udp=19294-19344,50000-50100"
set "FARGS=%FARGS% --filter-l7=discord,stun"
set "FARGS=%FARGS% --payload=discord_ip_discovery,stun"
set "FARGS=%FARGS% --lua-desync=fake:blob=ACTIVE_DISCORD:repeats=6"
set "FARGS=%FARGS% --new"
set "FARGS=%FARGS% --name="Discord Media""
set "FARGS=%FARGS% --filter-tcp=2053,2083,2087,2096,8443"
set "FARGS=%FARGS% --hostlist-domains=discord.media"
set "FARGS=%FARGS% --payload=tls_client_hello"
set "FARGS=%FARGS% --lua-desync=fake:blob=tls_google:tcp_ts=-600000:repeats=8"
set "FARGS=%FARGS% --lua-desync=multisplit:pos=1:seqovl=681:seqovl_pattern=tls_google"
set "FARGS=%FARGS% --new"
set "FARGS=%FARGS% --name="Youtube""
set "FARGS=%FARGS% --filter-tcp=443"
set "FARGS=%FARGS% --hostlist="..\lists\list-google.txt""
set "FARGS=%FARGS% --payload=tls_client_hello"
set "FARGS=%FARGS% --lua-desync=fake:blob=zero4:tcp_seq=-10000:tcp_ack=-66000:ip_id=zero:repeats=7"
set "FARGS=%FARGS% --lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=www.google.com:tcp_seq=-10000:tcp_ack=-66000:ip_id=zero:repeats=6"
set "FARGS=%FARGS% --lua-desync=multisplit:pos=sld,sld+3,endhost-1:seqovl=600:seqovl_pattern=tls_google3:ip_id=zero"
set "FARGS=%FARGS% --new"
set "FARGS=%FARGS% --name="Domain TLS""
set "FARGS=%FARGS% --filter-tcp=80,443"
set "FARGS=%FARGS% --hostlist="..\lists\list-general.txt"         --hostlist="..\lists\list-general-user.txt""
set "FARGS=%FARGS% --import=h"
set "FARGS=%FARGS% --payload=tls_client_hello"
set "FARGS=%FARGS% --lua-desync=fake:blob=stun2:tcp_ts=-600000:repeats=8"
set "FARGS=%FARGS% --lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=8"
set "FARGS=%FARGS% --lua-desync=multisplit:pos=1:seqovl=661:seqovl_pattern=tls_sferum"
set "FARGS=%FARGS% --payload=http_req"
set "FARGS=%FARGS% --lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=8"
set "FARGS=%FARGS% --lua-desync=multisplit:pos=1:seqovl=661:seqovl_pattern=tls_sferum"
set "FARGS=%FARGS% --new"
set "FARGS=%FARGS% --name="IP Quic""
set "FARGS=%FARGS% --ipset-ip=162.159.192.0/24,162.159.193.0/24,162.159.195.0/24,188.114.96.0/24,188.114.97.0/24,188.114.98.0/24,188.114.99.0/24"
set "FARGS=%FARGS% --filter-udp=443"
set "FARGS=%FARGS% --ipset="..\lists\ipset-all.txt""
set "FARGS=%FARGS% --import=h"
set "FARGS=%FARGS% --payload=quic_initial"
set "FARGS=%FARGS% --lua-desync=fake:blob=quic_google:repeats=11"
set "FARGS=%FARGS% --new"
set "FARGS=%FARGS% --name="IP TLS""
set "FARGS=%FARGS% --filter-tcp=80,443,8443"
set "FARGS=%FARGS% --ipset="..\lists\ipset-all.txt""
set "FARGS=%FARGS% --import=h"
set "FARGS=%FARGS% --payload=tls_client_hello"
set "FARGS=%FARGS% --lua-desync=fake:blob=stun2:tcp_ts=-600000:repeats=8"
set "FARGS=%FARGS% --lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=8"
set "FARGS=%FARGS% --lua-desync=multisplit:pos=1:seqovl=661:seqovl_pattern=tls_sferum"
set "FARGS=%FARGS% --payload=http_req"
set "FARGS=%FARGS% --lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=8"
set "FARGS=%FARGS% --lua-desync=multisplit:pos=1:seqovl=661:seqovl_pattern=tls_sferum"
set "FARGS=%FARGS% --new"
set "FARGS=%FARGS% --name="WARP""
set "FARGS=%FARGS% --filter-udp=500,1701,2408,4500"
set "FARGS=%FARGS% --ipset-ip=162.159.192.0/24,162.159.193.0/24,162.159.195.0/24,188.114.96.0/24,188.114.97.0/24,188.114.98.0/24,188.114.99.0/24"
set "FARGS=%FARGS% --import=i"
set "FARGS=%FARGS% --out-range=-n4"
set "FARGS=%FARGS% --payload=all"
set "FARGS=%FARGS% --lua-desync=fake:blob=quic_google:repeats=10:payload=all"
set "FARGS=%FARGS% --new"
set "FARGS=%FARGS% --name="GameFilter TCP""
set "FARGS=%FARGS% --filter-tcp=%GameFilterTCP%"
set "FARGS=%FARGS% --ipset="..\lists\ipset-all.txt""
set "FARGS=%FARGS% --import=i"
set "FARGS=%FARGS% --out-range=-n4"
set "FARGS=%FARGS% --payload=tls_client_hello"
set "FARGS=%FARGS% --lua-desync=fake:blob=stun2:tcp_ts=-600000:repeats=8"
set "FARGS=%FARGS% --lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=8"
set "FARGS=%FARGS% --lua-desync=multisplit:pos=1:seqovl=661:seqovl_pattern=tls_sferum"
set "FARGS=%FARGS% --payload=http_req"
set "FARGS=%FARGS% --lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=8"
set "FARGS=%FARGS% --lua-desync=multisplit:pos=1:seqovl=661:seqovl_pattern=tls_sferum"
set "FARGS=%FARGS% --payload=unknown"
set "FARGS=%FARGS% --lua-desync=fake:blob=stun2:tcp_ts=-600000:repeats=8:payload=all"
set "FARGS=%FARGS% --lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=8:payload=all"
set "FARGS=%FARGS% --lua-desync=multisplit:pos=1:seqovl=661:seqovl_pattern=tls_sferum:payload=all"
set "FARGS=%FARGS% --new"
set "FARGS=%FARGS% --name="GameFilter UDP""
set "FARGS=%FARGS% --filter-udp=%GameFilterUDP%"
set "FARGS=%FARGS% --ipset="..\lists\ipset-all.txt""
set "FARGS=%FARGS% --import=i"
set "FARGS=%FARGS% --out-range=-n4"
set "FARGS=%FARGS% --payload=all"
set "FARGS=%FARGS% --lua-desync=fake:blob=ACTIVE_GAME:repeats=10:payload=all"
echo Проверка параметров ALT11W...
"%CD%\winws2.exe" --dry-run %FARGS%
if errorlevel 1 goto fail
"%PS%" -NoProfile -Command ^
 "$ErrorActionPreference='Stop'; $exe=(Resolve-Path -LiteralPath '.\winws2.exe').Path; $restore=$false; $p=$null; $disconnect=$false; $h2=$false; $rc=0;" ^
 "try { $svc=Get-Service -Name zapret -ErrorAction SilentlyContinue; if ($svc -and $svc.Status -eq 'Running') {" ^
 "$info=Get-CimInstance Win32_Service -Filter 'Name=''zapret'''; if (-not ($info.PathName.TrimStart([char]34).StartsWith($exe,[StringComparison]::OrdinalIgnoreCase))) {throw 'Запущена служба из другой папки. Остановите её вручную.'};" ^
 "Write-Host 'Временно останавливаю службу zapret...'; Stop-Service -Name zapret; $restore=$true; Start-Sleep -Seconds 1 };" ^
 "if (Get-Process -Name winws,winws2 -ErrorAction SilentlyContinue) {throw 'Закройте окно предыдущей стратегии zapret и повторите запуск.'};" ^
 "$p=Start-Process -FilePath $exe -ArgumentList $env:FARGS -WorkingDirectory $PWD.Path -PassThru -WindowStyle Minimized; Start-Sleep -Seconds 2; if ($p.HasExited) {throw 'winws2 завершился при запуске.'};" ^
 "$before=(& $env:WCLI status | Out-String); if ($LASTEXITCODE -ne 0) {throw 'Откройте приложение WARP и завершите первую настройку.'};" ^
 "if ($before -match '(?im)^\s*(?:Status update:\s*)?Connected\b') { Write-Host 'WARP уже подключён. Оставляю текущий режим.' } else {" ^
 "$disconnect=$true; & $env:WCLI disconnect; if ($LASTEXITCODE -ne 0) {throw 'Не удалось остановить предыдущее подключение WARP.'};" ^
 "& $env:WCLI tunnel protocol set MASQUE; if ($LASTEXITCODE -ne 0) {throw 'Клиент не принял MASQUE. Проверьте версию WARP.'};" ^
 "& $env:WCLI tunnel masque-options reset; if ($LASTEXITCODE -ne 0) {throw 'Не удалось включить обычный режим MASQUE. Обновите WARP.'};" ^
 "function TryWarp { & $env:WCLI connect | Out-Host; if ($LASTEXITCODE -ne 0) {return $false};" ^
 "for ($i=0; $i -lt 15; $i++) { Start-Sleep -Seconds 2; if ($p.HasExited) {throw 'winws2 остановлен.'}; $state=(& $env:WCLI status | Out-String);" ^
 "if ($LASTEXITCODE -eq 0 -and $state -match '(?im)^\s*(?:Status update:\s*)?Connected\b') {return $true} }; return $false };" ^
 "Write-Host 'Подключаю WARP через MASQUE. Ожидание до 30 секунд...'; if (-not (TryWarp)) {" ^
 "Write-Host 'Нет подключения. Пробую MASQUE через HTTP/2 ещё 30 секунд...'; & $env:WCLI disconnect; if ($LASTEXITCODE -ne 0) {throw 'Не удалось перезапустить подключение.'};" ^
 "& $env:WCLI tunnel masque-options set h2-only; if ($LASTEXITCODE -ne 0) {throw 'Эта версия WARP не приняла h2-only.'}; $h2=$true;" ^
 "if (-not (TryWarp)) { & $env:WCLI status; throw 'Обе попытки подключения WARP не удались.' }; Write-Host 'WARP подключён через h2-only.' } else {Write-Host 'WARP подключён через MASQUE.'} };" ^
 "Write-Host 'Оставьте это окно открытым.';" ^
 "while (-not $p.HasExited) { $answer=Read-Host 'Enter — показать статус, 0 и Enter — закончить и вернуть службу'; if ($answer -eq '0') {break}; & $env:WCLI status }" ^
 "} catch { Write-Host $_.Exception.Message; $rc=1 } finally {" ^
 "try { if ($disconnect) { & $env:WCLI disconnect }; if ($h2) { & $env:WCLI tunnel masque-options reset; if ($LASTEXITCODE -ne 0) {Write-Warning 'Не удалось вернуть обычный режим MASQUE.'; $rc=1} } } finally {" ^
 "try { if ($p -and -not $p.HasExited) { $p.Kill(); $p.WaitForExit() } } finally { if ($restore) { Start-Service -Name zapret; Write-Host 'Служба zapret запущена снова.' } } } }; exit $rc"
if errorlevel 1 goto fail
exit /b 0
:folder
echo Положите BAT рядом с service.bat в распакованную папку Flowseal 2.0.0.
:fail
echo Не удалось запустить ALT11W. Проверьте сообщение выше.
pause
exit /b 1
