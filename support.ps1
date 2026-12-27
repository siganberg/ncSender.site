# ncSender remote support for Windows. Run in PowerShell:
#   irm ncsender.xyz/support.ps1 | iex
# Shares this PC's ncSender screen with support through a temporary link.
# The session lasts only while this window stays open (Ctrl+C or closing it ends it).
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$port = 8090
$exe = Join-Path $env:TEMP 'ncsender-support-cloudflared.exe'

try {
    Invoke-WebRequest "http://localhost:$port/api/health" -UseBasicParsing -TimeoutSec 5 | Out-Null
} catch {
    Write-Host "ncSender is not answering on port $port. Start ncSender first, then run this again."
    return
}

Write-Host 'Downloading the support tool...'
Invoke-WebRequest 'https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-windows-amd64.exe' -OutFile $exe -UseBasicParsing

Write-Host ''
Write-Host 'Send support the https://....trycloudflare.com line shown below.'
Write-Host 'Anyone with that link can control ncSender, so send it privately.'
Write-Host 'Press Ctrl+C or close this window to end the session.'
Write-Host ''
try {
    & $exe tunnel --url "http://localhost:$port"
} finally {
    Remove-Item $exe -Force -ErrorAction SilentlyContinue
}
