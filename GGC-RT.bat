@echo off
setlocal EnableExtensions DisableDelayedExpansion
chcp 65001 >nul
title Rostelecom GGC - Windows Firewall
rem Source https://ntc.party/t/ggc-на-ростелеком/25962/7 (2026-09-18)
set "GGCS=svo8 svo7 led4 led5 led6 arh2 mmk2 scw2 scw1 kgd3 asf1 ogz2 vog3 krr2 krr4 krr5 mcx2 nal1 rov2 rov4 stw2 esl2 ijk1 ijk4 ijk2 kzn1 kzn2 kvx1 kvx2 goj4 goj5 pez1 pez2 pee1 kuf4 kuf5 skx1 uly2 uly1 jok1 svx2 kro1 kro2 noj2 sgc2 cek2 cek4 cek3 aba2 bax1 bax2 rgk1 ikt2 kja3 kja4 noz1 ovb4 ovb3 ovb5 tof2 uud2 uud3 vvo3 vvo4 pkc1 khv2 yks2"
echo 1 — Блокировать известные адреса GGC Ростелекома до снятия правил
echo 2 — Снять блокировку
echo 0 — Выйти
choice /c 120 /n /m "Выберите действие: "
if errorlevel 3 exit /b
if not errorlevel 1 exit /b
if errorlevel 2 (set "OP=remove") else (set "OP=block")
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -Command ^
 "$ErrorActionPreference='Stop'; $tag='ALT11W-RT-GGC-67-v1'; $names=@(($tag+'-TCP'), ($tag+'-UDP'));" ^
 "function ClearRules { foreach ($n in $names) { Get-NetFirewallRule -Name $n -ErrorAction SilentlyContinue | Remove-NetFirewallRule } };" ^
 "if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {throw 'Запустите BAT от имени администратора.'};" ^
 "if ($env:OP -eq 'remove') {ClearRules; Write-Host 'Правила GGC сняты.'; exit 0};" ^
 "if (Get-NetFirewallRule -Name $names -ErrorAction SilentlyContinue) {throw 'Правила уже установлены. Для обновления сначала снимите их пунктом 2.'};" ^
 "Write-Host 'Получаю адреса 67 узлов через DNS...'; $ok=0; $ips=@(foreach ($code in $env:GGCS.Split(' ')) {" ^
 "$fqdn='r1.rostelecom-'+$code+'.googlevideo.com'; $found=$false; try { $items=[Net.Dns]::GetHostAddresses($fqdn) } catch {continue};" ^
 "foreach ($item in $items) { $ip=$item.IPAddressToString; if ($item.AddressFamily -eq 'InterNetwork') {" ^
 "if ($ip -match '^(0|10|127|169\.254|172\.(1[6-9]|2[0-9]|3[01])|192\.168|100\.(6[4-9]|[7-9][0-9]|1[01][0-9]|12[0-7])|198\.1[89]|192\.0\.2|198\.51\.100|203\.0\.113|22[4-9]|23[0-9]|24[0-9]|25[0-5])\.') {continue}" ^
 "} elseif ($ip -notmatch '^[23][0-9a-f]{3}:' -or $ip -match '^2001:db8:') {continue}; $found=$true; $ip }; if ($found) {$ok++} });" ^
 "$ips=@($ips | Sort-Object -Unique); if (!$ips.Count) {throw 'Нет публичных IP. Проверьте DNS без прокси. Правила не созданы.'};" ^
 "try { foreach ($proto in 'TCP','UDP') { $id=$tag+'-'+$proto; New-NetFirewallRule -Name $id -DisplayName $id -Direction Outbound -Action Block -Protocol $proto -RemotePort 80,443 -RemoteAddress $ips -Profile Any | Out-Null } } catch {ClearRules; throw};" ^
 "Write-Host 'Найдено узлов:' $ok 'из 67. Заблокировано IP:' $ips.Count; Write-Host 'Закройте браузер и откройте снова. Для отмены запустите BAT и нажмите 2.'"
if errorlevel 1 echo Проверьте ошибку выше.
pause
