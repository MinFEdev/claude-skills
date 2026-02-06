# Jest 고급 패턴

## 목차

1. [비동기 테스트](#비동기-테스트)
2. [타이머 모킹](#타이머-모킹)
3. [스냅샷 테스트](#스냅샷-테스트)
4. [커스텀 매처](#커스텀-매처)
5. [테스트 격리](#테스트-격리)

## 비동기 테스트

### async/await 패턴

```typescript
it('사용자 데이터 가져오기', async () => {
  const user = await fetchUser(1)

  expect(user).toEqual({
    id: 1,
    name: '홍길동',
  })
})
```

### Promise 거부 테스트

```typescript
it('존재하지 않는 사용자 조회 시 에러 발생', async () => {
  await expect(fetchUser(999)).rejects.toThrow('사용자를 찾을 수 없습니다')
})
```

### waitFor 패턴 (RTL)

```typescript
import { waitFor } from '@testing-library/react'

it('데이터 로딩 후 표시', async () => {
  render(<UserProfile userId={1} />)

  await waitFor(() => {
    expect(screen.getByText('홍길동')).toBeInTheDocument()
  })
})
```

## 타이머 모킹

### 가짜 타이머 사용

```typescript
beforeEach(() => {
  jest.useFakeTimers()
})

afterEach(() => {
  jest.useRealTimers()
})

it('3초 후 메시지 표시', () => {
  render(<DelayedMessage />)

  expect(screen.queryByText('완료')).not.toBeInTheDocument()

  jest.advanceTimersByTime(3000)

  expect(screen.getByText('완료')).toBeInTheDocument()
})
```

### 디바운스/쓰로틀 테스트

```typescript
it('입력 디바운스 동작', async () => {
  const onSearch = jest.fn()
  render(<SearchInput onSearch={onSearch} debounceMs={300} />)

  await userEvent.type(screen.getByRole('textbox'), 'test')

  expect(onSearch).not.toHaveBeenCalled()

  jest.advanceTimersByTime(300)

  expect(onSearch).toHaveBeenCalledWith('test')
})
```

## 스냅샷 테스트

### 컴포넌트 스냅샷

```typescript
it('버튼 컴포넌트 스냅샷', () => {
  const { container } = render(<Button variant="primary">확인</Button>)

  expect(container.firstChild).toMatchSnapshot()
})
```

### 인라인 스냅샷

```typescript
it('사용자 객체 구조', () => {
  const user = createUser('홍길동')

  expect(user).toMatchInlineSnapshot(`
    {
      "id": Any<String>,
      "name": "홍길동",
      "createdAt": Any<Date>,
    }
  `)
})
```

## 커스텀 매처

### 확장 매처 정의

```typescript
// setupTests.ts
expect.extend({
  toBeWithinRange(received: number, floor: number, ceiling: number) {
    const pass = received >= floor && received <= ceiling
    return {
      pass,
      message: () =>
        `${received}가 ${floor}~${ceiling} 범위 ${pass ? '내' : '외'}에 있습니다`,
    }
  },
})

// 사용
it('랜덤 값 범위 확인', () => {
  expect(getRandomScore()).toBeWithinRange(0, 100)
})
```

## 테스트 격리

### 모듈 상태 초기화

```typescript
beforeEach(() => {
  jest.resetModules()
})
```

### 환경 변수 모킹

```typescript
const originalEnv = process.env

beforeEach(() => {
  process.env = { ...originalEnv, API_URL: 'http://test.api' }
})

afterEach(() => {
  process.env = originalEnv
})
```

### localStorage 모킹

```typescript
const localStorageMock = (() => {
  let store: Record<string, string> = {}
  return {
    getItem: (key: string) => store[key] || null,
    setItem: (key: string, value: string) => { store[key] = value },
    clear: () => { store = {} },
  }
})()

Object.defineProperty(window, 'localStorage', { value: localStorageMock })
```
