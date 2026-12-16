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
    $template = $template.Replace('replace-with-a-local-password', (New-LocalSecret))
    # Use a distinct storage password.
    $template = [regex]::Replace($template, '(?m)^MINIO_SECRET_KEY=.*$', ('MINIO_SECRET_KEY=' + (New-LocalSecret)))
    $template = $template.Replace('replace-with-at-least-32-random-bytes', (New-LocalSecret))
    $template = $template.Replace('replace-with-a-password-containing-upper-lower-and-digits', ('Aa1' + (New-LocalSecret)))
    [IO.File]::WriteAllText($settingsPath, $template, $script:LocalUtf8)
}
$settings = Read-LocalSettings
if (!(Test-Path -LiteralPath $script:LocalBackendRoot) -or !(Test-Path -LiteralPath $script:LocalFrontendRoot)) {
    throw 'Expected source/accoffice-backend and source/accoffice-frontend beside docs.'
}
# docs/.env is the source of truth for this local workspace.
Copy-Item -LiteralPath $settingsPath -Destination (Join-Path $script:LocalBackendRoot '.env') -Force
$frontendEnv = Join-Path $script:LocalFrontendRoot '.env.local'
if (!(Test-Path -LiteralPath $frontendEnv)) {
    [IO.File]::WriteAllText($frontendEnv, "VITE_API_BASE_URL=/api" + [Environment]::NewLine, $script:LocalUtf8)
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
    'These are local-only credentials. The app creates the initial admin only when users is empty.'
    'If you change a password through the app, use the new password on later logins.'
)
[IO.File]::WriteAllLines((Join-Path $script:LocalStateRoot 'access.md'), $access, $script:LocalUtf8)
Write-Host 'Local configuration ready. Credentials are in docs/.local/access.md.'
