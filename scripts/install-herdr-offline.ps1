
$ErrorActionPreference = "Stop"

# 설치 파일 경로
$Root = Split-Path $PSScriptRoot -Parent
$Download = Join-Path $Root "download"

$AppArchive = Join-Path $Download "herdr-app-windows-x86_64.tar.gz"
$CoreArchive = Join-Path $Download "herdr-core-windows-x86_64.zip"
$CoreInstaller = Join-Path $Download "core-install.ps1"

# 공식 SHA-256
$AppHash = "f3aa46d831b820315c5df0a07be39cbe7e88adbc0c5fbd648ab3c357806621f1"
$CoreHash = "453e31fdb4827b087ae0e8e596e73882fe66be0d6c9e9d27afe4a90f8b31d723"

# Windows x64 확인
if (-not [Environment]::Is64BitOperatingSystem) {
    throw "64-bit Windows가 필요합니다."
}

if ($env:PROCESSOR_ARCHITECTURE -ne "AMD64") {
    throw "Windows x64 환경에서 실행해야 합니다."
}

# 필수 파일 확인
foreach ($file in @($AppArchive, $CoreArchive, $CoreInstaller)) {
    if (-not (Test-Path $file)) {
        throw "필수 설치 파일이 없습니다: $file"
    }
}

$Tar = "$env:SystemRoot\System32\tar.exe"

if (-not (Test-Path $Tar)) {
    throw "Windows tar.exe가 필요합니다."
}

# SHA-256 검증
function Test-Hash($Path, $Expected) {
    $Actual = (Get-FileHash $Path -Algorithm SHA256).Hash.ToLower()

    if ($Actual -ne $Expected) {
        throw "SHA256 검증 실패: $Path"
    }

    Write-Host "SHA256 OK: $Path"
}

Test-Hash $AppArchive $AppHash
Test-Hash $CoreArchive $CoreHash

# 설치 경로
$Base = Join-Path $env:LOCALAPPDATA "Programs"
$AppDir = Join-Path $Base "herdr-app"

# 임시 작업 경로
$Temp = Join-Path $env:TEMP "HerdrOfflineInstall"

New-Item -ItemType Directory -Force $Temp | Out-Null
New-Item -ItemType Directory -Force $Base | Out-Null

try {
    # Desktop 압축 해제
    Write-Host "Installing Herdr Desktop..."

    & $Tar -xzf $AppArchive -C $Temp

    if ($LASTEXITCODE -ne 0) {
        throw "Desktop 압축 해제 실패"
    }

    $ExtractedApp = Join-Path $Temp "herdr-app"

    if (-not (Test-Path (Join-Path $ExtractedApp "herdr-app.exe"))) {
        throw "Desktop 실행 파일을 찾을 수 없습니다."
    }

    # 기존 설치본 교체
    if (Test-Path $AppDir) {
        $Backup = "$AppDir.old"

        if (Test-Path $Backup) {
            Remove-Item $Backup -Recurse -Force
        }

        Rename-Item $AppDir $Backup
    }

    Move-Item $ExtractedApp $AppDir

    # 시작 메뉴 바로가기
    $Menu = [Environment]::GetFolderPath("Programs")
    $Shortcut = Join-Path $Menu "Herdr.lnk"

    $Shell = New-Object -ComObject WScript.Shell
    $Link = $Shell.CreateShortcut($Shortcut)

    $Link.TargetPath = Join-Path $AppDir "herdr-app.exe"
    $Link.WorkingDirectory = $env:USERPROFILE
    $Link.Description = "Herdr Desktop"

    $Link.Save()

    # Desktop PATH 등록
    $UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
    $Paths = @($UserPath -split ";" | Where-Object { $_ })

    if ($Paths -notcontains $AppDir) {
        $NewPath = if ($UserPath) {
            "$UserPath;$AppDir"
        } else {
            $AppDir
        }

        [Environment]::SetEnvironmentVariable(
            "Path", $NewPath, "User"
        )
    }

    $env:Path += ";$AppDir"

    # Core 오프라인 설치
    Write-Host "Installing Herdr Core..."

    & $CoreInstaller $CoreArchive

    if ($LASTEXITCODE -ne 0) {
        throw "Core 설치 실패"
    }

    Write-Host ""
    Write-Host "Herdr Offline Installation Completed."
    Write-Host "App: $AppDir"
    Write-Host "Start Menu: $Shortcut"
}
finally {
    Remove-Item $Temp -Recurse -Force -ErrorAction SilentlyContinue
}
