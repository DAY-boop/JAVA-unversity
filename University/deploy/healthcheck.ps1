# 校园二手教材交易系统 健康检查（Windows PowerShell）
# 用法：.\healthcheck.ps1 [-BaseUrl http://localhost:8080/University]
param(
    [string]$BaseUrl = "http://localhost:8080/University"
)
$ErrorActionPreference = "Stop"
try {
    $ping = Invoke-RestMethod -Uri "$BaseUrl/api/ping" -TimeoutSec 8
    Write-Host "[OK] /api/ping =>" ($ping | ConvertTo-Json -Compress)
    $books = Invoke-RestMethod -Uri "$BaseUrl/api/books?size=1" -TimeoutSec 8
    Write-Host "[OK] /api/books => code=$($books.code)"
    Write-Host "HEALTHY"
    exit 0
} catch {
    Write-Host "[FAIL] 健康检查失败：$($_.Exception.Message)"
    exit 1
}
