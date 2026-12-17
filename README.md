# herdr_offline_install

## 준비할 파일 리스트 (Windows 11 x64용 공식 배포 파일)
파일	                     용도
herdr-windows-x86_64.zip	Windows 실행 파일 패키지
herdr.exe	                Herdr CLI 실행 파일
ConPTY 런타임	            Windows 터미널 관련 실행 구성요소

① Herdr 실행 파일 다운로드

    herdr-windows-x86_64.zip
    ├── herdr.exe
    ├── conpty
    │   ├── conpty.dll
    │   ├── x64
    │   │   └── OpenConsole.exe
    │   ├── arm64
    │   │   └── OpenConsole.exe
    │   └── herdr-conpty.json
    └── THIRD-PARTY-NOTICES
주의: ZIP을 풀어서 herdr.exe만 복사하면 안 됩니다. 터미널 기능에 필요한 ConPTY 파일도 함께 설치해야 합니다.

② 공식 설치 스크립트 다운로드

| install.ps1 |

이 스크립트는 GitHub 소스 코드를 빌드하는 프로그램이 아닙니다. 이미 빌드된 Herdr 실행 파일을 설치하는 프로그램입니다.

③ SHA256 확인값

현재 v0.9.5 공식 배포 매니페스트에 등록된 Windows ZIP의 SHA256 값입니다.
d2c6c9c971c43a0bfdde8c692a9a1a7a45c3e4807cd01ae45662b4734fac1cbf

## 외부 PC 다운로드 폴더 구성
    D:\Herdr-Offline
    ├── herdr-windows-x86_64.zip
    ├── install.ps1
    └── install-herdr-offline.ps1

## 오프라인 설치용 PowerShell 스크립트 작성
여기가 핵심입니다.
일반적인 Herdr 설치 명령은 인터넷에서 최신 버전 정보를 확인하고 실행 파일을 다운로드합니다.
하지만 이번에는 공식 설치 스크립트가 제공하는 다음 네 가지 파라미터를 사용합니다.

파라미터	             의미
LocalPackagePath	    로컬 ZIP 파일 경로
LocalPackageFormat	    ZIP 파일 형식
LocalPackageIdentity	설치할 버전
LocalPackageSha256	    파일 무결성 확인값

공식 설치 스크립트에서 이 네 가지를 모두 전달하면 원격 매니페스트를 다운로드하지 않고 로컬 패키지로 설치할 수 있습니다.

※ install-herdr-offline.ps1
이 스크립트가 하는 일
1. ZIP과 공식 설치 스크립트가 있는지 확인합니다.
2. ZIP 파일의 SHA256을 비교합니다.
3. 파일이 정상이라면 공식 install.ps1을 실행합니다.
4. 로컬 ZIP 파일을 사용하여 설치합니다.
5. 설치 결과를 출력합니다.
관리자 권한으로 실행할 필요는 없습니다. 사용자 계정의 설치 경로와 PATH를 사용합니다.

## 사내 PC로 파일 반입
	Herdr-Offline/
	├─ download/
	│  ├─ herdr-app-windows-x86_64.tar.gz
	│  ├─ herdr-core-windows-x86_64.zip
	│  └─ core-install.ps1
	└─ scripts/
	   └─ install-herdr-offline.ps1

## 파일의 체크섬 확인 (전송 과정에서 손상되거나 다른 파일로 바뀌지 않았는지 확인)
	Get-FileHash .\download\herdr-app-windows-x86_64.tar.gz -Algorithm SHA256
   -> f3aa46d831b820315c5df0a07be39cbe7e88adbc0c5fbd648ab3c357806621f1

	Get-FileHash .\download\herdr-core-windows-x86_64.zip -Algorithm SHA256
   -> 453e31fdb4827b087ae0e8e596e73882fe66be0d6c9e9d27afe4a90f8b31d723

## 사내 PC에서 설치 실행
	하기 스크립트 실행
	powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\install-herdr-offline.ps1

## 설치 후 실행
	herdr-app

## Core 확인
	herdr-core --version
	hc --help

	- Core 설치 경로
	%LOCALAPPDATA%\Programs\herdr-core

## 설치 검증
① 버전 확인
	herdr --version

② 설치 경로 확인
	Get-Command herdr | Format-List Source

③ 명령어 도움말 확인
	herdr --help

## 설치 경로와 파일 구조
    C:\Users\사용자명\.herdr
    └── packages
        └── standalone
            ├── current
            └── releases
                └── 0.9.5-x86_64-pc-windows-msvc
                    ├── herdr.exe
                    ├── conpty
                    │   ├── conpty.dll
                    │   ├── x64
                    │   └── arm64
                    └── THIRD-PARTY-NOTICES

# Herdr App 에서 claude 가 수행되지 않는 다면
	$ where claude
	또는
	$ Get-Command claude
