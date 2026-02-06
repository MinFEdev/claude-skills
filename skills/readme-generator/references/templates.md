# README 템플릿

## 기본 템플릿

```markdown
# 프로젝트명

프로젝트에 대한 간결한 설명 (1-2문장)

## 설치

\`\`\`bash
# 설치 명령어
\`\`\`

## 사용법

\`\`\`bash
# 기본 사용 예시
\`\`\`

## 라이선스

MIT License
```

## 웹 프로젝트 템플릿

```markdown
# 프로젝트명

프로젝트 설명

## 기술 스택

- Frontend: React, TypeScript
- Styling: Tailwind CSS
- 상태관리: Zustand

## 시작하기

### 요구사항

- Node.js 18+
- pnpm

### 설치

\`\`\`bash
pnpm install
\`\`\`

### 개발 서버 실행

\`\`\`bash
pnpm dev
\`\`\`

### 빌드

\`\`\`bash
pnpm build
\`\`\`

## 프로젝트 구조

\`\`\`
src/
├── components/   # 재사용 컴포넌트
├── pages/        # 페이지 컴포넌트
├── hooks/        # 커스텀 훅
├── stores/       # 상태 관리
└── utils/        # 유틸리티 함수
\`\`\`

## 라이선스

MIT License
```

## 라이브러리 템플릿

```markdown
# 라이브러리명

[![npm version](https://badge.fury.io/js/package-name.svg)](https://badge.fury.io/js/package-name)

라이브러리 설명

## 설치

\`\`\`bash
npm install package-name
# 또는
pnpm add package-name
\`\`\`

## 사용법

\`\`\`typescript
import { something } from 'package-name'

// 기본 사용 예시
const result = something()
\`\`\`

## API

### `functionName(options)`

| 매개변수 | 타입 | 설명 |
|---------|------|------|
| option1 | string | 설명 |
| option2 | number | 설명 |

**반환값**: `ReturnType`

## 라이선스

MIT License
```

## CLI 도구 템플릿

```markdown
# CLI 도구명

도구 설명

## 설치

\`\`\`bash
npm install -g cli-tool-name
\`\`\`

## 사용법

\`\`\`bash
cli-tool-name [옵션] <인자>
\`\`\`

### 옵션

| 옵션 | 단축 | 설명 |
|------|------|------|
| --help | -h | 도움말 표시 |
| --version | -v | 버전 표시 |
| --config | -c | 설정 파일 경로 |

### 예시

\`\`\`bash
# 기본 실행
cli-tool-name input.txt

# 옵션과 함께 실행
cli-tool-name -c config.json input.txt
\`\`\`

## 라이선스

MIT License
```
