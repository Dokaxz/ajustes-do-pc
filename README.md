# Ajustes do PC · Segurança do Windows

Dois scripts PowerShell para **religar as proteções básicas do Windows**, com backup automático e um jeito fácil de desfazer.

Two PowerShell scripts that **turn Windows' basic protections back on** (UAC, SmartScreen, Windows Update), with automatic backup and easy undo.

![Licença MIT](https://img.shields.io/badge/licen%C3%A7a-MIT-111?style=for-the-badge)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1+-111?style=for-the-badge&logo=powershell)

## Português

Muitos "otimizadores" e guias de FPS desligam o UAC, o SmartScreen e o Windows Update. Estes scripts consertam isso sem mexer em desempenho nem em jogos.

| Script | O que faz |
|---|---|
| `Seguranca-do-Windows/ativar-seguranca.ps1` | Salva um backup do registro e cria um ponto de restauração. Depois religa o **UAC**, o **SmartScreen** e o **Windows Update** (no modo "só avisar"). |
| `Seguranca-do-Windows/desfazer-tudo.ps1` | Volta tudo como estava usando o backup e desliga anúncios e sugestões do Windows |

### Como usar

1. Baixe o repositório (botão verde **Code** › **Download ZIP**) e extraia.
2. Clique com o botão direito em `ativar-seguranca.ps1` › **Executar com o PowerShell** (como administrador).
3. Reinicie o PC.

O backup fica na pasta `backup-reg`, ao lado do script.

## English

| Script | What it does |
|---|---|
| `ativar-seguranca.ps1` | Backs up the registry, creates a restore point, then re-enables **UAC**, **SmartScreen** and **Windows Update** (notify-only mode) |
| `desfazer-tudo.ps1` | Restores the backup and turns off Windows ads/suggestions |

Run as administrator, then restart. The comments are in Portuguese.

## Licença / License

[MIT](LICENSE). Use por sua conta e risco / Use at your own risk.
