param(
    [Parameter(Position = 0)]
    [string]$DeviceId,
    [Parameter(Position = 1)]
    [ValidateSet('dev', 'prod')]
    [string]$Mode = 'dev',
    [switch]$SyncOnly
)

$ErrorActionPreference = 'Stop'

# Chỉ lấy hai giá trị công khai. Không biến cả .env của Next.js thành cấu hình APK.
if ($SyncOnly) {
    $source = Join-Path $PSScriptRoot '..\server\.env'
    $public = @{}
    foreach ($line in [IO.File]::ReadLines($source)) {
        if ($line -match '^\s*(?:export\s+)?(GOOGLE_CLIENT_ID|APP_URL)\s*=\s*([^#]*?)\s*(?:#.*)?$') {
            $public[$Matches[1]] = $Matches[2].Trim('"').Trim("'")
        }
    }
    if ($public.GOOGLE_CLIENT_ID -notmatch '^[0-9]+-[a-zA-Z0-9_-]+\.apps\.googleusercontent\.com$') {
        throw 'Kiểm tra GOOGLE_CLIENT_ID trong server/.env.'
    }
    if ($public.APP_URL -notmatch '^http://(?:localhost|127\.0\.0\.1):(\d{1,5})/?$') {
        throw 'APP_URL của Next.js local cần có dạng http://localhost:3000.'
    }
    $port = [int]$Matches[1]
    if ($port -lt 1 -or $port -gt 65535) { throw 'Cổng APP_URL không hợp lệ.' }
    $urls = @{
        dev = "http://127.0.0.1:$port/api/v1"
        prod = 'https://todart-alpha.vercel.app/api/v1'
    }
    foreach ($name in 'dev', 'prod') {
        $file = Join-Path $PSScriptRoot "env/$name.json"
        $config = [ordered]@{
            API_BASE_URL = $urls[$name]
            GOOGLE_WEB_CLIENT_ID = $public.GOOGLE_CLIENT_ID
        }
        $json = ConvertTo-Json -InputObject $config
        [IO.File]::WriteAllText($file, $json + [Environment]::NewLine, [Text.UTF8Encoding]::new($false))
    }
    Write-Output 'Đã đồng bộ env/dev.json và env/prod.json.'
    return
}

# Flutter đọc dart-define khi bắt đầu phiên, hot reload không nạp lại file này.
if (-not $DeviceId) { throw 'Dùng adb devices -l để lấy ID. Ví dụ .\run.ps1 localhost:30311' }
$file = Join-Path $PSScriptRoot "env/$Mode.json"
if (-not (Test-Path -LiteralPath $file)) { throw "Thiếu env/$Mode.json. Xem docs/checklist.md." }
$config = Get-Content -Raw -LiteralPath $file | ConvertFrom-Json
if (-not $config.GOOGLE_WEB_CLIENT_ID -or -not $config.API_BASE_URL) {
    throw "Thiếu GOOGLE_WEB_CLIENT_ID hoặc API_BASE_URL trong env/$Mode.json."
}
Push-Location -LiteralPath $PSScriptRoot
try {
    if ($Mode -eq 'dev') {
        $port = ([uri]$config.API_BASE_URL).Port
        adb -s $DeviceId reverse "tcp:$port" "tcp:$port"
        if ($LASTEXITCODE) { throw 'Không thể chuyển tiếp cổng tới Next.js local.' }
    }
    flutter run -d $DeviceId "--dart-define-from-file=$file"
} finally {
    Pop-Location
}
