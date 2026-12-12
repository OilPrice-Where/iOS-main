# 어디주유
<p align="left">
<img src="https://img.shields.io/badge/swift-5.0-blue.svg" />
<img src="https://img.shields.io/badge/xcode-16.2-green.svg" />
<img src="https://img.shields.io/badge/ios-17.0-yellow.svg" />
<img src="https://img.shields.io/badge/licence-MIT-lightgrey.svg" /> 
</p>

<br>

## About

- **사용자 위치 기반 합리적인 가격의 주변 주유소를 찾아 안내해주는 어플**
- **필요 권한** 
    - 위치정보 사용 권한

- **기능**
    - 위치 기반 주변 주유소 검색
    - 내비게이션 연동
    - 즐겨찾는 주유소 설정
    - 주유소 상세정보

<br>

## Preview
<p align="left">
<a href="https://youtu.be/2Oaj9Mj7jUk"> 어플 실행 영상 </a>

<img src="IntroduceImage/1.png" width="200"/><img src="IntroduceImage/2.png" width="200"/><img src="IntroduceImage/3.png" width="200"/>

<br>

## Download

<a href="https://itunes.apple.com/kr/app/%EC%96%B4%EB%94%94%EC%A3%BC%EC%9C%A0/id1435350344?mt=8"> ![Available](IntroduceImage/Download_on_the_App_Store_Badge_US-UK_blk.png)
</a>

<br>

## 개발 환경 설정

클론 직후에는 바로 빌드되지 않습니다. 아래 두 가지가 필요합니다.

### 1. Git LFS (필수)

TMap SDK(`Libraries/`, 약 26MB)는 Git LFS로 관리합니다.

```bash
brew install git-lfs   # 미설치 시
git lfs install
git lfs pull
```

LFS 없이 클론하면 xcframework 자리에 포인터 텍스트 파일만 받아지고,
빌드가 다음과 같이 실패합니다.

```
error: could not build module 'TMapSDK'
fatal error: 'VSMSDK/VSMMapPoint.h' file not found
```

원인이 드러나지 않는 실패이므로, 위 오류를 만나면 먼저 `git lfs pull`을 확인하세요.

### 2. AppSettings.plist

API 키를 담고 있어 저장소에 포함되지 않습니다(`.gitignore`).
`OilPrice-Where/SupportFiles/AppSettings.plist` 경로에 아래 키로 직접 생성해야 합니다.

| Key | 타입 | 용도 |
| --- | --- | --- |
| `KakaoAPIKey` | String | 카카오 내비 연동 |
| `TMapAPIKey` | String | TMap 경로 탐색 |
| `StationAppKeys` | Array\<String\> | 오피넷 주유소 API (호출 시 랜덤 선택) |

키는 팀 내부에서 공유받으세요.

<br>

## 빌드

```bash
open OilPrice-Where.xcodeproj
```

```bash
# CLI 빌드
xcodebuild -project OilPrice-Where.xcodeproj -scheme OilPrice-Where build
```

에셋·폰트 상수를 다시 생성해야 할 때 (레포 루트에서 실행):

```bash
swiftgen config run --config OilPrice-Where/Resources/SwiftGen/swiftgen.yml
```
