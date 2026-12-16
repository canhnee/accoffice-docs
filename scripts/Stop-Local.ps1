param([switch]$KeepInfrastructure)
. "$PSScriptRoot/Local.Common.ps1"
$state = Read-LocalProcesses
$paths = @{
    backend = (Join-Path $script:LocalBackendRoot 'target/accoffice-backend-0.1.0-SNAPSHOT.jar')
    frontend = (Join-Path $script:LocalFrontendRoot 'node_modules/vite/bin/vite.js')
}
foreach ($kind in @('frontend', 'backend')) {
    $process = Get-OwnedLocalProcess $state $kind $paths[$kind]
    if ($process) { Stop-Process -Id $process.ProcessId }
    [void]$state.Remove($kind)
}
if (Test-Path -LiteralPath $script:LocalStatePath) { Save-LocalProcesses $state }
if (!$KeepInfrastructure) {
    & docker compose --project-directory $script:LocalDocsRoot -f (Join-Path $script:LocalDocsRoot 'docker-compose.yaml') stop
    if ($LASTEXITCODE -ne 0) { throw 'Docker Compose stop failed.' }
}
Write-Host 'Local processes stopped. Docker volumes retain the data.'
