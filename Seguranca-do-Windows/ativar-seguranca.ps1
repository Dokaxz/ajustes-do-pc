# ativar-seguranca.ps1
# Religa as protecoes basicas do Windows: UAC, SmartScreen e Windows Update (modo "so avisar").
# NAO mexe em desempenho, jogos, Vanguard, MCHOSE nem no cache da NVIDIA.
# Rode como administrador. Antes de mudar, salva backup na pasta backup-reg, ao lado deste script.
# Para DESFAZER: rode o desfazer-tudo.ps1 desta mesma pasta (como administrador) e reinicie.

$ErrorActionPreference = 'Stop'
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

$bk = Join-Path $PSScriptRoot 'backup-reg'
New-Item -ItemType Directory -Force $bk | Out-Null

Write-Host "`n[1/5] Backup das configuracoes atuais..." -ForegroundColor Cyan
# Cada valor que este script muda. O desfazer-tudo.ps1 usa esta lista (salva em estado-original.json)
# para voltar o valor antigo ou APAGAR o valor se ele nao existia antes.
$valores = @(
    @{ Chave = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'; Nome = 'EnableLUA' },
    @{ Chave = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'; Nome = 'FilterAdministratorToken' },
    @{ Chave = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'; Nome = 'ConsentPromptBehaviorAdmin' },
    @{ Chave = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System'; Nome = 'EnableSmartScreen' },
    @{ Chave = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System'; Nome = 'ShellSmartScreenLevel' },
    @{ Chave = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU'; Nome = 'NoAutoUpdate' },
    @{ Chave = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU'; Nome = 'AUOptions' },
    @{ Chave = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate'; Nome = 'SetDisableUXWUAccess' }
)
$estadoArq = Join-Path $bk 'estado-original.json'
if (Test-Path $estadoArq) {
    # Nao sobrescreve: se o script ja rodou antes, o backup de agora teria o estado JA alterado.
    Write-Host "      Ja existe um backup de antes da primeira vez que este script rodou. Mantendo ele." -ForegroundColor Yellow
} else {
    $estado = foreach ($v in $valores) {
        $item = Get-ItemProperty -Path $v.Chave -Name $v.Nome -ErrorAction SilentlyContinue
        if ($null -ne $item) {
            [pscustomobject]@{ Chave = $v.Chave; Nome = $v.Nome; Existia = $true; Valor = $item.($v.Nome)
                               Tipo = (Get-Item $v.Chave).GetValueKind($v.Nome).ToString() }
        } else {
            [pscustomobject]@{ Chave = $v.Chave; Nome = $v.Nome; Existia = $false; Valor = $null; Tipo = $null }
        }
    }
    [pscustomobject]@{ Valores = @($estado); ServicoWindowsUpdate = (Get-Service wuauserv).StartType.ToString() } |
        ConvertTo-Json -Depth 4 | Set-Content -Path $estadoArq -Encoding UTF8
    # Copia em .reg so para consulta (o desfazer usa o estado-original.json).
    foreach ($r in @(@('HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System', 'UAC.reg'),
                     @('HKLM\SOFTWARE\Policies\Microsoft\Windows\System', 'SmartScreen.reg'),
                     @('HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate', 'WindowsUpdate.reg'))) {
        if (Test-Path "Registry::$($r[0])") { reg export $r[0] (Join-Path $bk $r[1]) /y | Out-Null }
    }
    Write-Host "      Salvo em $bk"
}

Write-Host "[2/5] Ponto de restauracao..." -ForegroundColor Cyan
try {
    Enable-ComputerRestore -Drive "$env:SystemDrive\" -ErrorAction SilentlyContinue
    # Quando ja existe um ponto nas ultimas 24h o Windows so da um AVISO (nao um erro), entao ele e capturado aqui.
    Checkpoint-Computer -Description 'Antes de ativar seguranca' -RestorePointType MODIFY_SETTINGS -WarningVariable aviso -WarningAction SilentlyContinue
    if ($aviso) {
        Write-Host "      Nao foi criado agora (o Windows so deixa 1 a cada 24h). Seguindo com o backup." -ForegroundColor Yellow
    } else {
        Write-Host "      Criado."
    }
} catch {
    Write-Host "      Nao deu para criar o ponto de restauracao ($($_.Exception.Message)). Seguindo com o backup." -ForegroundColor Yellow
}

Write-Host "[3/5] Ligando o UAC..." -ForegroundColor Cyan
$k = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'
Set-ItemProperty $k -Name EnableLUA -Value 1 -Type DWord
Set-ItemProperty $k -Name FilterAdministratorToken -Value 1 -Type DWord   # necessario na conta "Administrator"
Set-ItemProperty $k -Name ConsentPromptBehaviorAdmin -Value 5 -Type DWord

Write-Host "[4/5] Ligando o SmartScreen..." -ForegroundColor Cyan
$s = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System'
if (-not (Test-Path $s)) { New-Item $s -Force | Out-Null }
Set-ItemProperty $s -Name EnableSmartScreen -Value 1 -Type DWord
Set-ItemProperty $s -Name ShellSmartScreenLevel -Value 'Warn' -Type String

Write-Host "[5/5] Liberando o Windows Update (so avisa, nao instala nem reinicia sozinho)..." -ForegroundColor Cyan
$wu = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate'
if (-not (Test-Path "$wu\AU")) { New-Item "$wu\AU" -Force | Out-Null }   # num Windows sem politicas essas chaves nao existem
Set-ItemProperty "$wu\AU" -Name NoAutoUpdate -Value 0 -Type DWord
Set-ItemProperty "$wu\AU" -Name AUOptions -Value 2 -Type DWord
Set-ItemProperty $wu -Name SetDisableUXWUAccess -Value 0 -Type DWord
Set-Service wuauserv -StartupType Manual
Start-Service wuauserv

Write-Host "`nPronto. Agora:" -ForegroundColor Green
Write-Host " 1. Na tela que vai abrir, clique em 'Verificar se ha atualizacoes' e instale as de seguranca."
Write-Host " 2. REINICIE o PC para o UAC valer."
Start-Process 'ms-settings:windowsupdate'
Read-Host "`nAperte Enter para fechar"
