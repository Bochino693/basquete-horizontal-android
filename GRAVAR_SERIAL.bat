@echo off
chcp 65001 >nul
setlocal EnableExtensions
cd /d "%~dp0"
title Gravar serial e montar o APK - Lazer ^& Sport

echo(
echo ============================================================
echo    PREPARAR ESTA MAQUINA  ^(gravar o serial e montar o APK^)
echo ============================================================
echo(
echo    1^) Gere o serial no site ^(admin ^> Licencas de maquinas^).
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
  echo    ERRO ao gravar o serial. Confira o serial e tente de novo.
  echo(
  pause
  exit /b 1
)
echo(
echo    Serial gravado com sucesso.

set "MONTADOR=%~dp0GERAR_APK_AGORA.bat"
if not exist "%MONTADOR%" (
  echo(
  echo    Nao achei o montador do APK aqui. Monte o APK como voce ja faz.
  goto fim_ok
)

echo(
echo    Vou montar o APK ^(igual ao GERAR_APK do jogo^).
choice /C SN /T 8 /D S /M "   Montar agora? S = sim, N = so gravar"
if errorlevel 2 goto fim_ok

echo(
echo    Montando o APK...
call "%MONTADOR%"
set "RC=%ERRORLEVEL%"
if not "%RC%"=="0" echo    Aviso: a montagem retornou codigo %RC% ^(veja as mensagens acima^).

:fim_ok
echo(
echo ============================================================
echo    Quando o APK estiver pronto:
echo      1^) Suba o APK no site ^(admin ^> Licencas de maquinas^).
echo      2^) Rode:  git checkout export_presets.cfg licenca_local.gd
echo ============================================================
echo(
pause
