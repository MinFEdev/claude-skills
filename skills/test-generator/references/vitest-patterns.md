# Vitest 고급 패턴

## 목차

1. [Vitest vs Jest 차이점](#vitest-vs-jest-차이점)
2. [인라인 테스트](#인라인-테스트)
3. [동시성 테스트](#동시성-테스트)
4. [타입 테스트](#타입-테스트)
5. [브라우저 모드](#브라우저-모드)

## Vitest vs Jest 차이점

| Jest | Vitest |
|------|--------|
| `jest.fn()` | `vi.fn()` |
| `jest.mock()` | `vi.mock()` |
| `jest.spyOn()` | `vi.spyOn()` |
| `jest.useFakeTimers()` | `vi.useFakeTimers()` |
| 전역 함수 | 명시적 import 필요 |

```typescript
// Vitest는 명시적 import 권장
import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest'
```

## 인라인 테스트

소스 파일 내에서 직접 테스트 작성:

```typescript
// utils.ts
export function add(a: number, b: number) {
  return a + b
}

if (import.meta.vitest) {
  const { describe, it, expect } = import.meta.vitest

  describe('add', () => {
    it('두 숫자 더하기', () => {
      expect(add(1, 2)).toBe(3)
    })
  })
}
```

설정:

```typescript
// vitest.config.ts
export default defineConfig({
  test: {
    includeSource: ['src/**/*.ts'],
  },
})
```

## 동시성 테스트

### 병렬 실행

```typescript
describe.concurrent('API 테스트', () => {
  it.concurrent('사용자 조회', async () => {
    const user = await fetchUser(1)
    expect(user.name).toBe('홍길동')
  })

  it.concurrent('상품 조회', async () => {
    const product = await fetchProduct(1)
    expect(product.name).toBe('노트북')
  })
})
```

### 순차 실행 강제

```typescript
describe.sequential('순서가 중요한 테스트', () => {
  it('먼저 실행', () => { /* ... */ })
  it('나중에 실행', () => { /* ... */ })
})
```

## 타입 테스트

### expectTypeOf 사용

```typescript
import { expectTypeOf } from 'vitest'

it('함수 반환 타입 검증', () => {
  expectTypeOf(add).toBeFunction()
  expectTypeOf(add).parameters.toEqualTypeOf<[number, number]>()
  expectTypeOf(add).returns.toBeNumber()
})
```

### 타입 에러 검증

```typescript
it('잘못된 타입 거부', () => {
  // @ts-expect-error 문자열은 허용 안됨
  add('1', '2')
})
```

## 브라우저 모드

### 설정

```typescript
// vitest.config.ts
export default defineConfig({
  test: {
    browser: {
      enabled: true,
      name: 'chromium',
      provider: 'playwright',
    },
  },
})
```

### 브라우저 API 테스트

```typescript
it('localStorage 동작 확인', () => {
  localStorage.setItem('key', 'value')
  expect(localStorage.getItem('key')).toBe('value')
})
```

## 모킹 고급 패턴

### 부분 모킹

```typescript
vi.mock('./api', async () => {
  const actual = await vi.importActual('./api')
  return {
    ...actual,
    fetchUser: vi.fn(), // fetchUser만 모킹
  }
})
```

### 모킹 초기화

```typescript
beforeEach(() => {
  vi.clearAllMocks() // 호출 기록만 초기화
  // 또는
  vi.resetAllMocks() // 구현도 초기화
  // 또는
  vi.restoreAllMocks() // 원본 복원
})
```

### 시간 모킹

```typescript
beforeEach(() => {
  vi.useFakeTimers()
  vi.setSystemTime(new Date('2024-01-01'))
})

afterEach(() => {
  vi.useRealTimers()
})

it('날짜 기반 로직', () => {
  expect(getToday()).toBe('2024-01-01')
})
```
