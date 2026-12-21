# Runs every test of this module from a clean checkout. Needs only daomai.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File tests/run_tests.ps1 [-Daomai path\to\daomai.exe]
param([string]$Daomai = 'daomai')
$root = Split-Path $PSScriptRoot -Parent
Set-Location $root
$failed = 0
foreach ($t in 'test_sha2', 'test_sha3', 'test_legacy', 'test_sha2_owner_vectors') {
    & $Daomai run --path . --path tests "tests/$t.tg"
    if ($LASTEXITCODE -ne 0) { $failed++ }
}
& $Daomai run --path . --path tests tests/test_sha2_memory.tg -- 30
if ($LASTEXITCODE -ne 0) { $failed++ }
foreach ($mode in 'ctor', 'digest', 'populated') {
    & $Daomai run --path . --path tests tests/test_sha2_owner_lifetime.tg -- 30 $mode
    if ($LASTEXITCODE -ne 0) { $failed++ }
}
if ($failed -gt 0) { Write-Host "FAILED: $failed test file(s)"; exit 1 }
Write-Host 'ALL TEST FILES PASSED'

