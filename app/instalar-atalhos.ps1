# Terminal Detetive: cria os atalhos do aplicativo.
# O jogo abre numa janela própria (sem abas e sem barra de endereço),
# com perfil e progresso guardados na pasta "dados", ao lado deste app.
$ErrorActionPreference = 'Stop'
$app   = Split-Path -Parent $MyInvocation.MyCommand.Path
$raiz  = Split-Path -Parent $app
$html  = Join-Path $app 'terminal-detetive.html'
$icone = Join-Path $app 'icone.ico'
$dados = Join-Path $raiz 'dados'
$url   = ([System.Uri]$html).AbsoluteUri

$edge = @(
  "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
  "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
  "$env:LOCALAPPDATA\Microsoft\Edge\Application\msedge.exe"
) | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $edge) { Write-Host 'Não encontrei o Microsoft Edge neste computador.'; exit 1 }

$argumentos = "--app=`"$url`" --user-data-dir=`"$dados`" --no-first-run --no-default-browser-check --start-fullscreen"
$shell = New-Object -ComObject WScript.Shell
function Criar-Atalho([string]$caminho) {
  $a = $shell.CreateShortcut($caminho)
  $a.TargetPath       = $edge
  $a.Arguments        = $argumentos
  $a.IconLocation     = "$icone,0"
  $a.WorkingDirectory = $raiz
  $a.Description      = 'Terminal Detetive - aprenda Linux jogando'
  $a.Save()
  Write-Host "  criado: $caminho"
}

Write-Host 'Instalando o Terminal Detetive...'
Criar-Atalho (Join-Path $raiz 'Terminal Detetive.lnk')
Criar-Atalho (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Terminal Detetive.lnk')
Criar-Atalho (Join-Path ([Environment]::GetFolderPath('Programs')) 'Terminal Detetive.lnk')

Write-Host ''
$r = Read-Host 'Abrir o jogo automaticamente quando o Windows iniciar? (S/N)'
if ($r -match '^[sS]') { Criar-Atalho (Join-Path ([Environment]::GetFolderPath('Startup')) 'Terminal Detetive.lnk') }

Write-Host ''
Write-Host 'Pronto! Abra pelo ícone "Terminal Detetive" na Área de Trabalho.'
Write-Host 'Para fixar na barra de tarefas: abra o jogo, clique com o botão direito no ícone dele na barra e escolha "Fixar na barra de tarefas".'
Start-Process -FilePath $edge -ArgumentList $argumentos
