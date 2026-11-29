# Terminal Detetive: baixa a versão mais nova do jogo no GitHub.
# Troca só o arquivo do jogo (terminal-detetive.html). A pasta "dados",
# onde fica o seu progresso, não é tocada.
# © 2026 Douglas Soares. Todos os direitos reservados.
$ErrorActionPreference = 'Stop'
$app      = Split-Path -Parent $MyInvocation.MyCommand.Path
$html     = Join-Path $app 'terminal-detetive.html'
$anterior = Join-Path $app 'terminal-detetive.anterior.html'
$novo     = Join-Path $app 'terminal-detetive.novo.html'
$url      = 'https://raw.githubusercontent.com/DougDevCreate/terminal-detetive/main/app/terminal-detetive.html'

# Windows mais antigos não usam TLS 1.2 por padrão, e o GitHub exige.
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

# Confere se este atualizador está DENTRO da pasta do jogo (ao lado do INSTALAR.bat).
# Se o ZIP foi extraído numa pasta separada, ele baixaria o jogo no lugar errado.
$raiz = Split-Path -Parent $app
if (-not (Test-Path (Join-Path $raiz 'INSTALAR.bat')) -or -not (Test-Path $html)) {
  Write-Host 'Este ATUALIZAR.bat está fora da pasta do jogo, então não vou baixar nada.'
  Write-Host ''
  Write-Host 'Ele precisa ficar na mesma pasta do INSTALAR.bat (a pasta "Terminal Detetive"'
  Write-Host 'que tem as pastas app e dados). Copie para lá o ATUALIZAR.bat e o arquivo'
  Write-Host 'app\atualizar.ps1 (para dentro da pasta app de lá) e rode de novo.'
  Write-Host "Pasta onde ele está agora: $raiz"
  exit 1
}

Write-Host 'Procurando a versão mais nova do Terminal Detetive...'
try {
  Invoke-WebRequest -Uri $url -OutFile $novo -UseBasicParsing -Headers @{ 'Cache-Control' = 'no-cache' }
} catch {
  if (Test-Path $novo) { Remove-Item $novo -Force }
  Write-Host ''
  Write-Host 'Não consegui baixar a atualização.'
  Write-Host 'Confira se o computador está conectado à internet e tente de novo.'
  Write-Host "Detalhe do erro: $($_.Exception.Message)"
  exit 1
}

# Confere se o que chegou é mesmo o jogo inteiro (e não uma página de erro).
$texto = [IO.File]::ReadAllText($novo, [Text.Encoding]::UTF8)
if ((Get-Item $novo).Length -lt 100000 -or $texto -notmatch 'Terminal Detetive' -or $texto -notmatch '</html>\s*$') {
  Remove-Item $novo -Force
  Write-Host ''
  Write-Host 'O arquivo baixado não parece ser o jogo completo. Nada foi alterado.'
  exit 1
}

if ((Test-Path $html) -and ((Get-FileHash $html).Hash -eq (Get-FileHash $novo).Hash)) {
  Remove-Item $novo -Force
  Write-Host ''
  Write-Host 'Você já está com a versão mais nova. Nada para atualizar.'
  exit 0
}

# Guarda a versão atual como cópia de segurança e coloca a nova no lugar.
if (Test-Path $html) { Copy-Item $html $anterior -Force }
Copy-Item $novo $html -Force
Remove-Item $novo -Force

Write-Host ''
Write-Host 'Pronto! O jogo foi atualizado e o seu progresso continua salvo.'
Write-Host 'Se o jogo estiver aberto, feche e abra de novo para ver a versão nova.'
Write-Host '(A versão anterior ficou guardada em app\terminal-detetive.anterior.html.)'
