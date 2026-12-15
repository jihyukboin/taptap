# iOS 및 watchOS 공통 개발 환경

다음 개발 환경은 iOS 앱과 watchOS 앱에 공통으로 적용합니다.

| 항목 | iOS | watchOS |
| --- | --- | --- |
| UI 프레임워크 | SwiftUI | SwiftUI |
| SDK | 27.3 | 27.3 |
| Deployment Target | 27.0 | 27.0 |

## iOS 및 watchOS 공통 개발 지침

- 각 플랫폼의 SDK와 최소 지원 버전에 맞는 최신 Apple 표준 API를 사용합니다. 최소 지원 버전보다 나중에 도입된 API는 가용성을 확인하고 이전 버전에서도 동작하도록 구현합니다.
- API의 동작이나 사용법이 불분명하거나 구현 방법이 모호할 때는 [Apple 공식 개발자 문서](https://developer.apple.com/documentation/)를 확인한 뒤 구현합니다.
- 화면 UI와 UX는 [Apple Human Interface Guidelines(HIG)](https://developer.apple.com/design/human-interface-guidelines/)에서 권장하는 각 플랫폼의 레이아웃, 내비게이션, 상호작용 및 접근성 규칙을 따릅니다.
