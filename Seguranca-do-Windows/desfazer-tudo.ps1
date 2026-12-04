# desfazer-tudo.ps1 - volta UAC, SmartScreen e Windows Update como estavam antes, e desliga anuncios/sugestoes.
# Rode como administrador e depois REINICIE.
$bk = Join-Path $PSScriptRoot 'backup-reg'

Write-Host "[1/3] Voltando UAC, SmartScreen e Windows Update do backup..." -ForegroundColor Cyan
reg import "$bk\UAC.reg"
reg import "$bk\SmartScreen.reg"
reg import "$bk\WindowsUpdate.reg"
Remove-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' -Name FilterAdministratorToken -ErrorAction SilentlyContinue
Stop-Service wuauserv -Force -ErrorAction SilentlyContinue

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
