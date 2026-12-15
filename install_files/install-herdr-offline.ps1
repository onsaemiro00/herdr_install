
# ============================================================
# Herdr CLI Offline Installer
# OS      : Windows 11 x64
# Version : 0.9.5
# Network : Not required during installation
# ============================================================

$ErrorActionPreference = "Stop"

# 1. 설치 파일 위치
$BaseDir = $PSScriptRoot

$PackagePath = Join-Path $BaseDir "herdr-windows-x86_64.zip"
$InstallerPath = Join-Path $BaseDir "install.ps1"

# 2. Herdr 버전
$Version = "0.9.5"

# 3. 공식 배포 SHA256
$ExpectedSHA256 = "d2c6c9c971c43a0bfdde8c692a9a1a7a45c3e4807cd01ae45662b4734fac1cbf"

Write-Host ""
Write-Host "===================================="
Write-Host " Herdr CLI Offline Installer"
Write-Host "===================================="

# 4. Windows 환경 확인
if ($env:OS -ne "Windows_NT") {
    throw "Windows 환경이 아닙니다."
}

if (-not [Environment]::Is64BitOperatingSystem) {
    throw "64비트 Windows가 필요합니다."
}

# 5. 설치 파일 존재 여부 확인
if (-not (Test-Path $PackagePath -PathType Leaf)) {
    throw "Herdr ZIP 파일이 없습니다: $PackagePath"
}

if (-not (Test-Path $InstallerPath -PathType Leaf)) {
    throw "공식 install.ps1 파일이 없습니다: $InstallerPath"
}

Write-Host "[1/4] 설치 파일 확인 완료"

# 6. SHA256 검증
$ActualSHA256 = (Get-FileHash `
    -Path $PackagePath `
    -Algorithm SHA256).Hash.ToLowerInvariant()

if ($ActualSHA256 -ne $ExpectedSHA256) {
    throw "SHA256 검증 실패! ZIP 파일을 다시 확인하세요."
}

Write-Host "[2/4] SHA256 검증 성공"

# 7. 공식 설치 스크립트 실행
Write-Host "[3/4] Herdr 설치 시작"

$PowerShellExe = Join-Path $env:SystemRoot `
    "System32\WindowsPowerShell\v1.0\powershell.exe"

& $PowerShellExe `
    -NoProfile `
    -ExecutionPolicy Bypass `
    -File $InstallerPath `
    -Channel stable `
    -LocalPackagePath $PackagePath `
    -LocalPackageFormat zip `
    -LocalPackageIdentity $Version `
    -LocalPackageSha256 $ExpectedSHA256

if ($LASTEXITCODE -ne 0) {
    throw "Herdr 설치 실패. 종료 코드: $LASTEXITCODE"
}

Write-Host "[4/4] 설치 완료"

Write-Host ""
Write-Host "===================================="
Write-Host " Herdr CLI Installation Successful"
Write-Host " Version: $Version"
Write-Host "===================================="
Write-Host ""
Write-Host "새 PowerShell 창을 열고 다음 명령을 실행하세요."
Write-Host "herdr --version"
