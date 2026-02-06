---
name: test-generator
description: >
  테스트 코드 자동 생성 스킬. 단위 테스트, 통합 테스트, E2E 테스트를 프로젝트 설정에 맞게 생성.
  사용 시점: (1) 테스트 작성해줘, 테스트 코드 만들어줘 요청 시, (2) 테스트 커버리지 개선해줘 요청 시,
  (3) 특정 함수/컴포넌트의 테스트 요청 시, (4) 이 코드 테스트해줘 요청 시.
  Jest, Vitest, React Testing Library, Playwright 등 프로젝트에 맞는 프레임워크 자동 감지.
---

# Test Generator

테스트 코드를 프로젝트 설정과 컨벤션에 맞게 자동 생성한다.

## 워크플로우

### 1. 프로젝트 분석

테스트 작성 전 다음을 확인:

1. **프레임워크 감지**: `package.json`에서 테스트 관련 의존성 확인
   - `jest`, `@testing-library/react` → Jest + RTL
   - `vitest`, `@testing-library/react` → Vitest + RTL
   - `playwright`, `@playwright/test` → Playwright
2. **설정 파일 확인**: `jest.config.*`, `vitest.config.*`, `playwright.config.*`
3. **기존 테스트 패턴**: `__tests__/`, `*.test.ts`, `*.spec.ts` 등 기존 패턴 파악

### 2. 테스트 유형 결정

| 대상 | 테스트 유형 | 프레임워크 |
|------|------------|-----------|
| 유틸 함수, 훅 | 단위 테스트 | Jest/Vitest |
| React 컴포넌트 | 컴포넌트 테스트 | RTL + Jest/Vitest |
| API 핸들러 | 통합 테스트 | Jest/Vitest + MSW |
| 사용자 플로우 | E2E 테스트 | Playwright |

### 3. 테스트 작성 원칙

- **AAA 패턴**: Arrange(준비) → Act(실행) → Assert(검증)
- **테스트명**: 한국어로 행동 기반 작성 (예: `"로그인 버튼 클릭 시 API 호출"`)
- **독립성**: 각 테스트는 독립적으로 실행 가능해야 함
- **최소 모킹**: 필요한 것만 모킹, 과도한 모킹 지양

## 프레임워크별 가이드

### Jest + React Testing Library

```typescript
import { render, screen, fireEvent } from '@testing-library/react'
import { Button } from './Button'

describe('Button', () => {
  it('클릭 시 onClick 핸들러 호출', () => {
    const handleClick = jest.fn()
    render(<Button onClick={handleClick}>클릭</Button>)

    fireEvent.click(screen.getByRole('button', { name: '클릭' }))

    expect(handleClick).toHaveBeenCalledTimes(1)
  })
})
```

### Vitest + React Testing Library

```typescript
import { render, screen, fireEvent } from '@testing-library/react'
import { describe, it, expect, vi } from 'vitest'
import { Button } from './Button'

describe('Button', () => {
  it('클릭 시 onClick 핸들러 호출', () => {
    const handleClick = vi.fn()
    render(<Button onClick={handleClick}>클릭</Button>)

    fireEvent.click(screen.getByRole('button', { name: '클릭' }))

    expect(handleClick).toHaveBeenCalledTimes(1)
  })
})
```

### Playwright E2E

```typescript
import { test, expect } from '@playwright/test'

test.describe('로그인 페이지', () => {
  test('유효한 자격증명으로 로그인 성공', async ({ page }) => {
    await page.goto('/login')

    await page.fill('[name="email"]', 'user@example.com')
    await page.fill('[name="password"]', 'password123')
    await page.click('button[type="submit"]')

    await expect(page).toHaveURL('/dashboard')
  })
})
```

## 테스트 케이스 설계

### 컴포넌트 테스트 체크리스트

- [ ] 기본 렌더링 확인
- [ ] Props에 따른 조건부 렌더링
- [ ] 사용자 인터랙션 (클릭, 입력, 제출)
- [ ] 에러 상태 처리
- [ ] 로딩 상태 처리
- [ ] 접근성 (role, aria-label)

### 훅 테스트 체크리스트

- [ ] 초기 상태 확인
- [ ] 상태 변경 로직
- [ ] 사이드 이펙트 (API 호출 등)
- [ ] 클린업 함수

### API 테스트 체크리스트

- [ ] 성공 응답 처리
- [ ] 에러 응답 처리 (400, 401, 500 등)
- [ ] 요청 파라미터 검증
- [ ] 인증/인가 처리

## 모킹 가이드

### API 모킹 (MSW)

```typescript
import { http, HttpResponse } from 'msw'
import { setupServer } from 'msw/node'

const handlers = [
  http.get('/api/user', () => {
    return HttpResponse.json({ id: 1, name: '홍길동' })
  }),
]

const server = setupServer(...handlers)

beforeAll(() => server.listen())
afterEach(() => server.resetHandlers())
afterAll(() => server.close())
```

### 모듈 모킹

```typescript
// Jest
jest.mock('./api', () => ({
  fetchUser: jest.fn(),
}))

// Vitest
vi.mock('./api', () => ({
  fetchUser: vi.fn(),
}))
```

## 레퍼런스

상세 가이드가 필요한 경우:
- **Jest 고급 패턴**: [references/jest-patterns.md](references/jest-patterns.md)
- **Vitest 고급 패턴**: [references/vitest-patterns.md](references/vitest-patterns.md)
- **Playwright 고급 패턴**: [references/playwright-patterns.md](references/playwright-patterns.md)
