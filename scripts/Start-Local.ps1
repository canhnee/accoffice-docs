param([switch]$SkipBuild)
. "$PSScriptRoot/Local.Common.ps1"
& "$PSScriptRoot/Initialize-Local.ps1"

$settings = Read-LocalSettings
& docker compose --project-directory $script:LocalDocsRoot -f (Join-Path $script:LocalDocsRoot 'docker-compose.yaml') up -d --wait --wait-timeout 90
if ($LASTEXITCODE -ne 0) { throw 'Docker Compose failed.' }
Wait-LocalEndpoint ($settings.MINIO_ENDPOINT + '/minio/health/ready')

$state = Read-LocalProcesses
$jarPath = Join-Path $script:LocalBackendRoot 'target/accoffice-backend-0.1.0-SNAPSHOT.jar'
$vitePath = Join-Path $script:LocalFrontendRoot 'node_modules/vite/bin/vite.js'
$backend = Get-OwnedLocalProcess $state 'backend' $jarPath
if (!$backend) {
    if (Get-NetTCPConnection -LocalPort ([int]$settings.SERVER_PORT) -State Listen -ErrorAction SilentlyContinue) {
        throw ('Backend port is already occupied. Stop the process on port ' + $settings.SERVER_PORT)
    }
    if (!$SkipBuild -or !(Test-Path -LiteralPath $jarPath)) {
        Push-Location $script:LocalBackendRoot
        try {
            & mvn.cmd -q -DskipTests package
            if ($LASTEXITCODE -ne 0) { throw 'Backend build failed.' }
        } finally { Pop-Location }
    }
    $process = Start-Process -FilePath (Get-Command java.exe).Source -ArgumentList @('-jar', ('"' + $jarPath + '"')) -WorkingDirectory $script:LocalBackendRoot -WindowStyle Hidden -PassThru -RedirectStandardOutput (Join-Path $script:LocalStateRoot 'backend.log') -RedirectStandardError (Join-Path $script:LocalStateRoot 'backend.err.log')
    $state['backend'] = $process.Id
    Save-LocalProcesses $state
}
Wait-LocalEndpoint ('http://127.0.0.1:' + $settings.SERVER_PORT + '/actuator/health')

$frontend = Get-OwnedLocalProcess $state 'frontend' $vitePath
if (!$frontend) {
    if (Get-NetTCPConnection -LocalPort 5173 -State Listen -ErrorAction SilentlyContinue) {
        throw 'Frontend port 5173 is already occupied.'
    }
    if (!(Test-Path -LiteralPath $vitePath)) {
        Push-Location $script:LocalFrontendRoot
        try {
            & npm.cmd ci
            if ($LASTEXITCODE -ne 0) { throw 'Frontend dependency install failed.' }
        } finally { Pop-Location }
    }
    $process = Start-Process -FilePath (Get-Command node.exe).Source -ArgumentList @(('"' + $vitePath + '"'), '--host', '127.0.0.1', '--strictPort') -WorkingDirectory $script:LocalFrontendRoot -WindowStyle Hidden -PassThru -RedirectStandardOutput (Join-Path $script:LocalStateRoot 'frontend.log') -RedirectStandardError (Join-Path $script:LocalStateRoot 'frontend.err.log')
    $state['frontend'] = $process.Id
    Save-LocalProcesses $state
}
Wait-LocalEndpoint 'http://localhost:5173'
Write-Host 'AccOffice is ready at http://localhost:5173'
Write-Host 'Local login details and logs are in docs/.local.'
