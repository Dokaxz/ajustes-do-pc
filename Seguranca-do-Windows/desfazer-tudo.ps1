# desfazer-tudo.ps1 - volta UAC, SmartScreen e Windows Update como estavam antes, e desliga anuncios/sugestoes.
# Rode como administrador e depois REINICIE.
# Se der erro, mostra a mensagem e espera, para a janela nao fechar sem dar tempo de ler.
trap {
    Write-Host "`nERRO: $($_.Exception.Message)" -ForegroundColor Red
    Read-Host 'Aperte Enter para fechar'
    exit 1
}
$souAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $souAdmin) {
    Write-Host "Este script precisa ser aberto COMO ADMINISTRADOR. Nada foi alterado." -ForegroundColor Red
    Write-Host "Veja o passo a passo em 'Como usar' no README."
    Read-Host 'Aperte Enter para fechar'
    exit 1
}

$ErrorActionPreference = 'Stop'
$bk = Join-Path $PSScriptRoot 'backup-reg'
$estadoArq = Join-Path $bk 'estado-original.json'

Write-Host "[1/3] Voltando UAC, SmartScreen e Windows Update do backup..." -ForegroundColor Cyan
if (Test-Path $estadoArq) {
    $estado = Get-Content -Path $estadoArq -Raw | ConvertFrom-Json
    foreach ($v in $estado.Valores) {
        if ($v.Existia) {
            if (-not (Test-Path $v.Chave)) { New-Item $v.Chave -Force | Out-Null }
            Set-ItemProperty $v.Chave -Name $v.Nome -Value $v.Valor -Type $v.Tipo
        } else {
            # Nao existia antes do ativar-seguranca: apaga.
            Remove-ItemProperty $v.Chave -Name $v.Nome -ErrorAction SilentlyContinue
        }
    }
    Set-Service wuauserv -StartupType $estado.ServicoWindowsUpdate
    if ($estado.ServicoWindowsUpdate -eq 'Disabled') { Stop-Service wuauserv -Force -ErrorAction SilentlyContinue }
} elseif (Test-Path "$bk\UAC.reg") {
    # Backup feito por uma versao antiga do ativar-seguranca (so arquivos .reg).
    Write-Host "      Backup antigo (so .reg): valores que nao existiam antes podem continuar no registro." -ForegroundColor Yellow
    foreach ($arq in 'UAC.reg', 'SmartScreen.reg', 'WindowsUpdate.reg') {
        if (Test-Path "$bk\$arq") { reg import "$bk\$arq" }
    }
    Remove-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' -Name FilterAdministratorToken -ErrorAction SilentlyContinue
    Stop-Service wuauserv -Force -ErrorAction SilentlyContinue
} else {
    Write-Host "Nao achei o backup em $bk. Nada foi alterado." -ForegroundColor Red
    Write-Host "Rode este script da mesma pasta onde voce rodou o ativar-seguranca.ps1."
    Read-Host 'Aperte Enter para fechar'
    exit 1
}

Write-Host "[2/3] Desligando anuncios e sugestoes do Windows..." -ForegroundColor Cyan
$c = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'
if (-not (Test-Path $c)) { New-Item $c -Force | Out-Null }
'SilentInstalledAppsEnabled','SystemPaneSuggestionsEnabled','SoftLandingEnabled','SubscribedContentEnabled',
'SubscribedContent-310093Enabled','SubscribedContent-338388Enabled','SubscribedContent-338389Enabled',
'SubscribedContent-338393Enabled','SubscribedContent-353694Enabled','SubscribedContent-353696Enabled',
'RotatingLockScreenEnabled','RotatingLockScreenOverlayEnabled','ContentDeliveryAllowed','OemPreInstalledAppsEnabled',
'PreInstalledAppsEnabled','FeatureManagementEnabled' | ForEach-Object { Set-ItemProperty $c -Name $_ -Value 0 -Type DWord }
$p = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent'
if (-not (Test-Path $p)) { New-Item $p -Force | Out-Null }
Set-ItemProperty $p -Name DisableWindowsConsumerFeatures -Value 1 -Type DWord
Set-ItemProperty $p -Name DisableSoftLanding -Value 1 -Type DWord
Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -Name ShowSyncProviderNotifications -Value 0 -Type DWord

Write-Host "[3/3] Pronto. REINICIE o PC agora." -ForegroundColor Green
Read-Host "`nAperte Enter para fechar"
