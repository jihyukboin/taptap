# TapTap Web

`web/`에서 `pnpm install` 후 `pnpm dev`로 실행합니다.

배포 시 빌드 환경 변수 `SITE_URL`에 https://로 시작하는 공개 사이트 주소를 설정합니다.
이 주소는 소셜 공유 이미지의 절대 URL을 만드는 데 사용됩니다.

- `pnpm lint` — Oxlint 검사
- `pnpm typecheck` — Next.js 라우트 타입 생성 및 TypeScript 7 검사
- `pnpm build` — 프로덕션 빌드
- `pnpm start` — 빌드 결과 실행

로컬에서는 `web/.env.local`에 `SITE_URL=http://localhost:3000`을 설정합니다.
운영 빌드는 GitHub Actions의 production 환경 변수 `SITE_URL`을 사용합니다.
웹 관련 변경을 main에 병합하면 ARM64 이미지를 GHCR에 게시하고 OCI에서 해당 digest를 배포합니다.
서버가 `/opt/services/taptap/compose.yaml`을 관리합니다. 배포 전용 키는 TapTap의 이미지 교체만 허용합니다.
