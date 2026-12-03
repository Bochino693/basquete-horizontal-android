@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"
title Gravar serial da maquina - Lazer ^& Sport

echo(
echo ============================================================
echo    GRAVAR O SERIAL DESTA MAQUINA
echo ============================================================
echo(
echo    1^) Gere o serial no site (admin ^> Licencas de maquinas).
echo    2^) Cole o serial abaixo e tecle ENTER.
echo(
set "SERIAL="
set /p "SERIAL=   Serial (XXXX-XXXX-XXXX-XXXX): "

if not defined SERIAL (
  echo(
  echo    Nada foi digitado. Nada foi gravado.
  echo(
  pause
  exit /b 1
)

echo(
echo    Gravando o serial...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\preparar_licenca.ps1" -Serial "%SERIAL%"
if errorlevel 1 (
  echo(
  echo    ERRO ao gravar. Confira o serial e tente de novo.
  echo(
  pause
  exit /b 1
)

echo(
echo ============================================================
echo    SERIAL GRAVADO!  Agora:
echo      1^) Monte o APK como sempre (o GERAR_APK do jogo).
echo      2^) Suba o APK no site (admin ^> Licencas de maquinas).
echo      3^) Rode:  git checkout export_presets.cfg licenca_local.gd
echo ============================================================
echo(
pause
