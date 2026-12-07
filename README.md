# Ajustes do PC · Segurança do Windows

Dois scripts PowerShell que religam as proteções básicas do Windows (UAC, SmartScreen e Windows Update), com backup automático e um script para desfazer.

Two PowerShell scripts that turn Windows' basic protections back on (UAC, SmartScreen, Windows Update), with an automatic backup and a script to undo it.

![Licença MIT](https://img.shields.io/badge/licen%C3%A7a-MIT-111?style=for-the-badge)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1+-ff8a3d?style=for-the-badge&logo=powershell&logoColor=white)

<img src="docs/capa.png" alt="O script ativar-seguranca.ps1 rodando no PowerShell: backup, ponto de restauração, UAC, SmartScreen e Windows Update" width="800">

## Português

Muitos "otimizadores" e guias de FPS desligam o UAC, o SmartScreen e o Windows Update. Estes scripts ligam tudo de volta sem mexer em desempenho nem em jogos.

| Script | O que faz |
|---|---|
| `Seguranca-do-Windows/ativar-seguranca.ps1` | Salva um backup do registro e cria um ponto de restauração. Depois religa o UAC, o SmartScreen e o Windows Update (no modo "só avisar"). |
| `Seguranca-do-Windows/desfazer-tudo.ps1` | Volta tudo como estava usando o backup e desliga anúncios e sugestões do Windows |

### Como usar

1. Baixe o repositório (botão verde **Code** › **Download ZIP**) e extraia.
2. Abra o menu Iniciar, digite `PowerShell`, clique com o botão direito em **Windows PowerShell** › **Executar como administrador**.
   A opção "Executar com o PowerShell", do clique direito no arquivo, não abre como administrador, e aí o script se recusa a rodar.
3. Na janela que abriu, rode o comando abaixo, trocando o caminho pela pasta onde você extraiu:

   ```powershell
   powershell -ExecutionPolicy Bypass -File "C:\Users\SEU-USUARIO\Downloads\ajustes-do-pc-main\Seguranca-do-Windows\ativar-seguranca.ps1"
   ```

4. Reinicie o PC.

O backup fica na pasta `backup-reg`, ao lado do script. Para desfazer, rode o `desfazer-tudo.ps1` do mesmo jeito e da mesma pasta, porque ele precisa desse backup.

## English

| Script | What it does |
|---|---|
| `ativar-seguranca.ps1` | Backs up the registry, creates a restore point, then turns UAC, SmartScreen and Windows Update (notify-only mode) back on |
| `desfazer-tudo.ps1` | Restores the backup and turns off Windows ads and suggestions |

Open Windows PowerShell as administrator (Start › type `PowerShell` › right-click › **Run as administrator**), then run
`powershell -ExecutionPolicy Bypass -File "<path>\Seguranca-do-Windows\ativar-seguranca.ps1"` and restart.
The right-click "Run with PowerShell" option does not run as administrator, so the script will refuse to start.
Run `desfazer-tudo.ps1` from the same folder to undo it (it needs the `backup-reg` folder). The comments in the scripts are in Portuguese.

## Licença / License

[MIT](LICENSE). Use por sua conta e risco / Use at your own risk.
