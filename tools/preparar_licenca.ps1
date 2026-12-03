# ======================================================================
#  PREPARAR LICENCA — Lazer & Sport  (rode ANTES de montar o APK)
# ======================================================================
#  Uso normal (so a senha desta maquina):
#     powershell -ExecutionPolicy Bypass -File tools\preparar_licenca.ps1 -Serial ABCD-EFGH-IJKL-MNOP
#
#  O que faz por padrao:
#     grava res://licenca_local.gd com o HASH do serial desta maquina (o
#     serial em si NAO fica no APK, so o hash + um sal aleatorio). Isso ja
#     faz a trava da senha: o jogo so abre com o serial certo e fica preso
#     aquele aparelho. Funciona com o Godot NORMAL (templates padrao).
#
#  Criptografia (anti-reverso) — OPCIONAL, com -Criptografar:
#     powershell ... -File tools\preparar_licenca.ps1 -Serial XXXX -Criptografar
#     Liga script_export_mode=2 + a chave no export_presets.cfg. ATENCAO:
#     a criptografia do Godot 3.6 SO FUNCIONA com export templates que voce
#     compilou com essa MESMA chave (SCRIPT_AES256_ENCRYPTION_KEY). Com os
#     templates padrao baixados pelo GERAR_APK, o APK sai CRIPTOGRAFADO mas
#     NAO ABRE. So use -Criptografar depois de instalar os templates proprios.
#
#  A chave fica em tools\.chave_cripto.txt (NAO vai pro GitHub). Tem que ser
#  a MESMA chave usada pra compilar os templates.
#
#  Depois de montar o APK, pra nao commitar a chave/serial sem querer:
#     git checkout export_presets.cfg licenca_local.gd
# ======================================================================

param(
    [Parameter(Mandatory = $true)][string]$Serial,
    [switch]$Criptografar
)
$ErrorActionPreference = "Stop"

# raiz do projeto = pasta de cima de tools\
$raiz = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$utf8 = New-Object Text.UTF8Encoding($false)

# --- hash do serial desta maquina -----------------------------------------
$norm = ($Serial.Trim().ToUpper() -replace '[- ]', '')
if ($norm.Length -lt 4) { throw "Serial muito curto. Exemplo: ABCD-EFGH-IJKL-MNOP" }

$sb = New-Object byte[] 16
[Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($sb)
$salt = ($sb | ForEach-Object { '{0:x2}' -f $_ }) -join ''

$sha = [Security.Cryptography.SHA256]::Create()
$hash = (($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($salt + ':' + $norm))) | ForEach-Object { '{0:x2}' -f $_ }) -join ''

$embut = "extends Reference`nfunc hash_serial() -> String: return ""$hash""`nfunc salt() -> String: return ""$salt""`n"
[IO.File]::WriteAllText((Join-Path $raiz "licenca_local.gd"), $embut, $utf8)

Write-Host ""
Write-Host "OK! Serial desta maquina embutido (hash)." -ForegroundColor Green

# --- criptografia (opcional) ----------------------------------------------
if ($Criptografar) {
    $arqChave = Join-Path $PSScriptRoot ".chave_cripto.txt"
    if (-not (Test-Path -LiteralPath $arqChave)) {
        throw "Pra criptografar, crie tools\.chave_cripto.txt com a MESMA chave (64 hex) que voce usou pra compilar os export templates. Sem templates proprios, NAO use -Criptografar."
    }
    $chave = ((Get-Content -LiteralPath $arqChave -Raw).Trim())
    if ($chave -notmatch '^[0-9a-fA-F]{64}$') {
        throw "A chave em tools\.chave_cripto.txt precisa ter 64 caracteres hex (0-9 a-f)."
    }
    $preset = Join-Path $raiz "export_presets.cfg"
    if (-not (Test-Path -LiteralPath $preset)) { throw "Nao achei export_presets.cfg na raiz do jogo." }
    $t = [IO.File]::ReadAllText($preset)
    $t = [Regex]::Replace($t, '(?m)^script_export_mode=.*$', 'script_export_mode=2')
    $t = [Regex]::Replace($t, '(?m)^script_encryption_key=.*$', 'script_encryption_key="' + $chave + '"')
    [IO.File]::WriteAllText($preset, $t, $utf8)
    Write-Host "Criptografia LIGADA (script_export_mode=2 + chave)." -ForegroundColor Green
    Write-Host "So vai abrir se os export templates foram compilados com essa MESMA chave!" -ForegroundColor Yellow
}
else {
    Write-Host "Criptografia NAO ligada (modo normal, templates padrao)." -ForegroundColor DarkGray
}

Write-Host "Agora monte o APK normalmente (o GERAR_APK do jogo)." -ForegroundColor Green
Write-Host "Depois, pra nao commitar a senha:  git checkout export_presets.cfg licenca_local.gd" -ForegroundColor DarkGray
