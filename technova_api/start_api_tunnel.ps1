$ErrorActionPreference = 'Continue'

$apiDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$rootDir = Split-Path -Parent $apiDir
$hostingFile = Join-Path $apiDir 'hosting\api_url.json'
$askPassFile = Join-Path $apiDir '.empty_askpass.cmd'
$firebaseProject = 'flutter1-5e326'
$port = 8080

New-Item -ItemType Directory -Force -Path (Split-Path -Parent $hostingFile) | Out-Null

# Used by OpenSSH so free.pinggy.io skips any interactive password prompt.
"@echo off`r`necho." | Set-Content -Path $askPassFile -Encoding Ascii

function Test-PortListening([int]$TargetPort) {
    $lines = netstat -ano | Select-String ":$TargetPort\s+.*LISTENING"
    return ($null -ne $lines -and $lines.Count -gt 0)
}

function Ensure-ApiServer {
    if (Test-PortListening $port) {
        return
    }
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Starting CodeIgniter API on 0.0.0.0:$port..." -ForegroundColor Cyan
    Start-Process -FilePath 'php' `
        -ArgumentList 'spark', 'serve', '--host', '0.0.0.0', '--port', "$port" `
        -WorkingDirectory $apiDir `
        -WindowStyle Hidden | Out-Null

    for ($i = 0; $i -lt 20; $i++) {
        Start-Sleep -Milliseconds 300
        if (Test-PortListening $port) {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] CodeIgniter API is listening on port $port." -ForegroundColor Green
            return
        }
    }
    Write-Warning "Port $port did not start listening yet; continuing anyway."
}

function Publish-TunnelUrl([string]$Url) {
    $payload = @{
        tunnelUrl = $Url
        updatedAt = (Get-Date).ToUniversalTime().ToString('o')
    } | ConvertTo-Json -Compress
    [System.IO.File]::WriteAllText($hostingFile, $payload, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Publishing $Url to Firebase Hosting..." -ForegroundColor Yellow
    Push-Location $rootDir
    try {
        & cmd /c "firebase deploy --only hosting --project $firebaseProject --non-interactive < NUL" 2>&1 | ForEach-Object { Write-Host "  $_" }
        if ($LASTEXITCODE -eq 0) {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Live discovery URL updated: https://$firebaseProject.web.app/api_url.json -> $Url" -ForegroundColor Green
        } else {
            Write-Warning "Firebase deploy exited with code $LASTEXITCODE"
        }
    } finally {
        Pop-Location
    }
}

$env:SSH_ASKPASS = $askPassFile
$env:SSH_ASKPASS_REQUIRE = 'force'
$env:DISPLAY = ':0'

while ($true) {
    Ensure-ApiServer

    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Starting Pinggy tunnel -> 127.0.0.1:$port..." -ForegroundColor Cyan
    $publishedThisSession = $false

    & ssh -T -p 443 `
        -o StrictHostKeyChecking=no `
        -o ServerAliveInterval=30 `
        -o ServerAliveCountMax=3 `
        -R "0:127.0.0.1:$port" `
        free.pinggy.io 2>&1 | ForEach-Object {
            $line = "$_"
            if (-not $publishedThisSession -and $line -match '(https://[a-zA-Z0-9.-]+\.pinggy-free\.link)') {
                $publishedThisSession = $true
                Publish-TunnelUrl $Matches[1]
            } elseif ($line -notmatch '^RB:\s*\d+') {
                Write-Host "  [pinggy] $line"
            }
        }

    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Tunnel ended or expired. Reconnecting in 3s..." -ForegroundColor DarkYellow
    Start-Sleep -Seconds 3
}
