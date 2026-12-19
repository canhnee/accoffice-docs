. "$PSScriptRoot/Local.Common.ps1"

[void][IO.Directory]::CreateDirectory($script:LocalStateRoot)
$settingsPath = Join-Path $script:LocalDocsRoot '.env'

function New-LocalSecret {
    $bytes = New-Object byte[] 32
    $generator = [Security.Cryptography.RandomNumberGenerator]::Create()
    try { $generator.GetBytes($bytes) } finally { $generator.Dispose() }
    return [Convert]::ToBase64String($bytes)
}

if (!(Test-Path -LiteralPath $settingsPath)) {
    $template = [IO.File]::ReadAllText((Join-Path $script:LocalDocsRoot '.env.example'))
    $template = $template.Replace('replace-with-at-least-32-random-bytes', (New-LocalSecret))
    [IO.File]::WriteAllText($settingsPath, $template, $script:LocalUtf8)
}
$settings = Read-LocalSettings
if (!(Test-Path -LiteralPath $script:LocalBackendRoot) -or !(Test-Path -LiteralPath $script:LocalFrontendRoot)) {
    throw 'Expected source/accoffice-backend and source/accoffice-frontend beside docs.'
}
# A developer may have configured a private Gateway directly in backend/.env.
# Preserve those AI values when docs/.env does not supply a replacement.
$backendEnvPath = Join-Path $script:LocalBackendRoot '.env'
$backendLines = [IO.File]::ReadAllLines($settingsPath)
if (Test-Path -LiteralPath $backendEnvPath) {
    $localAi = @{}
    foreach ($line in [IO.File]::ReadAllLines($backendEnvPath)) {
        if ($line -match '^(AI_[A-Z_0-9]+)=(.+)$' -and !$settings[$matches[1]]) {
            $localAi[$matches[1]] = $line
        }
    }
    $backendLines = @($backendLines | Where-Object {
        !($_ -match '^(AI_[A-Z_0-9]+)=' -and $localAi.ContainsKey($matches[1]))
    }) + @($localAi.Values)
}
[IO.File]::WriteAllLines($backendEnvPath, [string[]]$backendLines, $script:LocalUtf8)
$frontendEnv = Join-Path $script:LocalFrontendRoot '.env.local'
if (!(Test-Path -LiteralPath $frontendEnv)) {
    [IO.File]::WriteAllText($frontendEnv, "VITE_API_BASE_URL=/api" + [Environment]::NewLine + "VITE_DEV_QUICK_LOGIN=true" + [Environment]::NewLine, $script:LocalUtf8)
} elseif ([IO.File]::ReadAllText($frontendEnv) -notmatch '(?m)^VITE_DEV_QUICK_LOGIN=') {
    [IO.File]::AppendAllText($frontendEnv, [Environment]::NewLine + "VITE_DEV_QUICK_LOGIN=true" + [Environment]::NewLine, $script:LocalUtf8)
}

$access = @(
    '# AccOffice local access'
    ''
    'Frontend http://localhost:5173'
    'Backend http://127.0.0.1:8080'
    ('Initial username ' + $settings.BOOTSTRAP_ADMIN_USERNAME)
    ('Initial password ' + $settings.BOOTSTRAP_ADMIN_PASSWORD)
    ''
    ('PostgreSQL 127.0.0.1 port ' + $settings.DB_PORT + ', database ' + $settings.DB_NAME)
    ('Database username ' + $settings.DB_USER)
    ('Database password ' + $settings.DB_PASSWORD)
    ''
    ('MinIO Console http://127.0.0.1:' + $settings.MINIO_CONSOLE_PORT)
    ('MinIO username ' + $settings.MINIO_ACCESS_KEY)
    ('MinIO password ' + $settings.MINIO_SECRET_KEY)
    ''
    'DEV_LOGIN_ENABLED=true restores the configured admin account at backend startup.'
    'The login page quick-login button uses admin/admin123 through the regular login API.'
)
[IO.File]::WriteAllLines((Join-Path $script:LocalStateRoot 'access.md'), $access, $script:LocalUtf8)
Write-Host 'Local configuration ready. Credentials are in docs/.local/access.md.'
