# Script tao bao cao HTML tu ket qua test (.trx)
$ErrorActionPreference = "Stop"

New-Item -ItemType Directory -Force -Path reports | Out-Null

# Chay bo test va xuat file .trx (co the co ca Demo fail nen khong dung neu exit code != 0)
dotnet test --logger "trx;LogFileName=ketqua.trx"

$trxSource = Get-ChildItem -Path FirstTest\TestResults -Filter "ketqua.trx" -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $trxSource) {
    Write-Error "Khong tim thay file ketqua.trx trong FirstTest\TestResults"
    exit 1
}

Copy-Item $trxSource.FullName reports\ketqua.trx -Force

# Cho phep trxlog2html (build cho .NET 9) chay tren .NET 10
$env:DOTNET_ROLL_FORWARD = "Major"
trxlog2html -i reports\ketqua.trx -o reports\ketqua.html

Write-Host "Da tao bao cao HTML tai: reports\ketqua.html"
