$ErrorActionPreference = "Stop"

$RootDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $RootDir

function Test-CommandExists([string]$Name) {
  return $null -ne (Get-Command $Name -ErrorAction SilentlyContinue)
}

if (-not (Test-CommandExists "docker")) {
  Write-Error "未检测到 docker，请先安装 Docker Desktop。"
}

try {
  docker compose version | Out-Null
} catch {
  Write-Error "未检测到 docker compose，请升级 Docker（需支持 docker compose 子命令）。"
}

# 可选环境变量（与 docker-compose.yml 保持一致）
if ([string]::IsNullOrWhiteSpace($env:MYSQL_ROOT_PASSWORD)) { $env:MYSQL_ROOT_PASSWORD = "root123456" }
if ([string]::IsNullOrWhiteSpace($env:MYSQL_DATABASE)) { $env:MYSQL_DATABASE = "demo_db" }

# JWT_SECRET：若未设置则自动生成（至少 32 字符）
if ([string]::IsNullOrWhiteSpace($env:JWT_SECRET)) {
  $bytes = New-Object byte[] 48
  [System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
  $env:JWT_SECRET = [Convert]::ToBase64String($bytes)
}

docker compose up -d --build

# 等待 MySQL 可用（最多 60 秒）
$mysqlReady = $false
for ($i=0; $i -lt 60; $i++) {
  try {
    docker exec -i demo-mysql mysqladmin ping -h 127.0.0.1 -uroot -p"$($env:MYSQL_ROOT_PASSWORD)" --silent | Out-Null
    $mysqlReady = $true
    break
  } catch {
    Start-Sleep -Seconds 1
  }
}

if ($mysqlReady) {
  try {
    $exists = docker exec -i demo-mysql mysql -Nse "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='$($env:MYSQL_DATABASE)' AND table_name='t_app';" -uroot -p"$($env:MYSQL_ROOT_PASSWORD)" 2>$null
    if (($exists | Out-String).Trim() -eq "1") {
      $sql = @"
SET NAMES utf8mb4;
UPDATE t_app
SET
  name = CONVERT(CAST(CONVERT(name USING latin1) AS BINARY) USING utf8mb4),
  description = CONVERT(CAST(CONVERT(description USING latin1) AS BINARY) USING utf8mb4),
  full_description = CONVERT(CAST(CONVERT(full_description USING latin1) AS BINARY) USING utf8mb4),
  author = CONVERT(CAST(CONVERT(author USING latin1) AS BINARY) USING utf8mb4),
  system_prompt = CONVERT(CAST(CONVERT(system_prompt USING latin1) AS BINARY) USING utf8mb4),
  tags = CONVERT(CAST(CONVERT(tags USING latin1) AS BINARY) USING utf8mb4)
WHERE name REGEXP '[Ãåä]';
"@
      $sql | docker exec -i demo-mysql mysql -uroot -p"$($env:MYSQL_ROOT_PASSWORD)" -D "$($env:MYSQL_DATABASE)" | Out-Null
    }
  } catch {
    # 忽略：不影响主流程
  }
}

Write-Host "部署完成：前端 http://localhost:8088  后端 http://localhost:8080"


