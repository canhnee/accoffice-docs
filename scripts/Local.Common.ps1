Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$script:LocalDocsRoot = Split-Path -Parent $PSScriptRoot
$script:LocalWorkspaceRoot = Split-Path -Parent $script:LocalDocsRoot
$script:LocalBackendRoot = Join-Path $script:LocalWorkspaceRoot 'source/accoffice-backend'
$script:LocalFrontendRoot = Join-Path $script:LocalWorkspaceRoot 'source/accoffice-frontend'
$script:LocalStateRoot = Join-Path $script:LocalDocsRoot '.local'
$script:LocalStatePath = Join-Path $script:LocalStateRoot 'processes.json'
$script:LocalUtf8 = New-Object System.Text.UTF8Encoding($false)

function Read-LocalSettings {
    $settings = @{}
    foreach ($line in [IO.File]::ReadAllLines((Join-Path $script:LocalDocsRoot '.env'))) {
        if ($line -match '^([A-Z_0-9]+)=(.*)$') {
            $settings[$matches[1]] = $matches[2]
        }
    }
    return $settings
}

function Read-LocalProcesses {
    $state = @{}
    if (Test-Path -LiteralPath $script:LocalStatePath) {
        $data = Get-Content -LiteralPath $script:LocalStatePath -Raw | ConvertFrom-Json
        foreach ($property in $data.PSObject.Properties) { $state[$property.Name] = $property.Value }
    }
    return $state
}

function Save-LocalProcesses($state) {
    [IO.File]::WriteAllText($script:LocalStatePath, ($state | ConvertTo-Json), $script:LocalUtf8)
}

function Get-OwnedLocalProcess($state, [string]$kind, [string]$expectedPath) {
    if (!$state.ContainsKey($kind)) { return $null }
    $processId = [int]$state[$kind]
    $process = Get-CimInstance Win32_Process -Filter "ProcessId = $processId" -ErrorAction SilentlyContinue
    if ($process -and $process.CommandLine -and $process.CommandLine.Contains($expectedPath)) {
        return $process
    }
    return $null
}

function Wait-LocalEndpoint([string]$url, [int]$seconds = 90) {
    $deadline = (Get-Date).AddSeconds($seconds)
    while ((Get-Date) -lt $deadline) {
        try {
            $response = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 3
            if ($response.StatusCode -eq 200) { return }
        } catch { }
        Start-Sleep -Seconds 1
    }
    throw "Service did not become ready at $url. Check docs/.local logs."
}
