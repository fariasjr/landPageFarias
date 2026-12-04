[CmdletBinding()]
param([switch]$Force)

$ErrorActionPreference = 'Stop'

$Repo    = 'fariasjr/landPageFarias'
$Domain  = 'fariasjr.com.br'
$NewBase = "https://$Domain/"
$OldBase = 'https://fariasjr.github.io/landPageFarias/'

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$Root = Split-Path -Parent $ScriptDir
Set-Location $Root

$GitHubIPs = @('185.199.108.153', '185.199.109.153', '185.199.110.153', '185.199.111.153')

function Write-Step($m) { Write-Host "`n==> $m" -ForegroundColor Cyan }
function Write-Ok($m)   { Write-Host "OK  $m" -ForegroundColor Green }
function Write-Warn($m) { Write-Host "!   $m" -ForegroundColor Yellow }

Write-Step "Verificando DNS de $Domain"
$resolved = @()
try {
  $resolved = @(Resolve-DnsName -Name $Domain -Type A -DnsOnly -ErrorAction Stop |
    Where-Object { $_.IPAddress } | Select-Object -ExpandProperty IPAddress)
} catch { }

$aponta = @($resolved | Where-Object { $GitHubIPs -contains $_ }).Count -gt 0
if ($resolved.Count -gt 0) {
  Write-Host ("IPs encontrados: " + ($resolved -join ', '))
} else {
  Write-Host 'Nenhum registro A encontrado ainda.'
}

if (-not $aponta -and -not $Force) {
  Write-Warn 'O DNS ainda nao aponta para o GitHub Pages.'
  Write-Host 'Configure os registros A/AAAA/CNAME no painel do Registro.br.'
  Write-Host 'Passo a passo: tools\DOMINIO.md'
  Write-Host 'Para forcar mesmo assim: .\tools\configurar-dominio.ps1 -Force'
  exit 1
}
if (-not $aponta) {
  Write-Warn 'DNS nao confirmado. Continuando por causa de -Force.'
} else {
  Write-Ok 'DNS apontando para o GitHub Pages.'
}

function Update-FileText($path, $old, $new) {
  if (-not (Test-Path $path)) {
    Write-Warn "Arquivo nao encontrado: $path"
    return
  }
  $full = (Resolve-Path $path).Path
  $text = [System.IO.File]::ReadAllText($full, [System.Text.Encoding]::UTF8)
  if ($text.Contains($old)) {
    $text = $text.Replace($old, $new)
    [System.IO.File]::WriteAllText($full, $text, (New-Object System.Text.UTF8Encoding($false)))
    Write-Ok "Atualizado $path"
  } else {
    Write-Host "Sem alteracoes em $path"
  }
}

Write-Step 'Atualizando arquivos do site'
Update-FileText 'index.html'  $OldBase $NewBase
Update-FileText 'sitemap.xml' $OldBase $NewBase
Update-FileText 'robots.txt'  $OldBase $NewBase
Update-FileText 'llms.txt'    $OldBase $NewBase

Write-Step 'Criando arquivo CNAME'
[System.IO.File]::WriteAllText((Join-Path $Root 'CNAME'), "$Domain`n", (New-Object System.Text.UTF8Encoding($false)))
Write-Ok "CNAME -> $Domain"

Write-Step 'Enviando para o GitHub'
# Lista explícita: evita publicar arquivos não intencionais (segredos, backups, materiais locais).
git add index.html 404.html sitemap.xml robots.txt llms.txt CNAME
git commit -m "Configura dominio $Domain" 2>&1 | Out-Host
if ($LASTEXITCODE -ne 0) { Write-Host 'Nada novo para commit.' }
git push origin main 2>&1 | Out-Host
if ($LASTEXITCODE -ne 0) { throw 'Falha ao enviar para o GitHub.' }
Write-Ok 'Alteracoes enviadas.'

Write-Step 'Configurando dominio no GitHub Pages'
try {
  gh api -X PUT "repos/$Repo/pages" -f "cname=$Domain" 2>&1 | Out-Host
  Write-Ok 'Dominio configurado no Pages.'
} catch {
  Write-Warn "Nao foi possivel definir o dominio via API agora: $($_.Exception.Message)"
  Write-Host 'O arquivo CNAME ja deve aplicar no proximo build. Confira em Settings > Pages.'
}

try { gh repo edit $Repo --homepage $NewBase 2>&1 | Out-Host } catch { }

Write-Step 'Aguardando o build do GitHub Pages'
$status = ''
for ($i = 0; $i -lt 30; $i++) {
  try {
    $b = gh api "repos/$Repo/pages/builds/latest" | ConvertFrom-Json
    $status = $b.status
    if ($status -eq 'built' -or $status -eq 'errored') { break }
  } catch { }
  Start-Sleep -Seconds 6
}
Write-Host "Status do build: $status"

Write-Step "Testando https://$Domain/"
$httpsOk = $false
for ($i = 0; $i -lt 20; $i++) {
  $code = & curl.exe -s -o NUL -w '%{http_code}' -L "https://$Domain/" 2>$null
  if ($code -eq '200') { $httpsOk = $true; break }
  Start-Sleep -Seconds 6
}

if ($httpsOk) {
  Write-Ok "Site respondendo em https://$Domain/"
  try {
    gh api -X PUT "repos/$Repo/pages" -F https_enforced=true 2>&1 | Out-Host
    Write-Ok 'Enforce HTTPS ativado.'
  } catch {
    Write-Warn 'Ative Enforce HTTPS manualmente em Settings > Pages.'
  }
} else {
  Write-Warn 'O HTTPS ainda nao respondeu. O certificado pode levar alguns minutos/horas.'
  Write-Host 'Confira em Settings > Pages e marque Enforce HTTPS quando disponivel.'
}

Write-Step 'Concluido'
Write-Host "Site: $NewBase"
Write-Host "Painel: https://github.com/$Repo/settings/pages"
