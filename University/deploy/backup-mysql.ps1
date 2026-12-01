# MySQL 定时备份脚本（Windows）
# 用法：.\backup-mysql.ps1 -DbName university -User root -Password xxx -OutDir D:\backup
param(
    [string]$DbName = "university",
    [string]$User = "root",
    [string]$Password = "root123",
    [string]$OutDir = "D:\backup\university"
)
$ErrorActionPreference = "Stop"
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$file = Join-Path $OutDir "$DbName-$stamp.sql"
$mysqldump = "mysqldump"
& $mysqldump -u$User -p$Password --single-transaction --default-character-set=utf8mb4 $DbName | Out-File -FilePath $file -Encoding utf8
if (Test-Path $file) {
    Write-Host "[OK] 备份完成：$file"
    # 仅保留最近 14 份
    Get-ChildItem $OutDir -Filter "$DbName-*.sql" | Sort-Object LastWriteTime -Descending | Select-Object -Skip 14 | Remove-Item -Force
} else {
    Write-Host "[FAIL] 备份失败"
    exit 1
}
