# Playwright 고급 패턴

## 목차

1. [페이지 객체 모델 (POM)](#페이지-객체-모델-pom)
2. [픽스처](#픽스처)
3. [네트워크 인터셉션](#네트워크-인터셉션)
4. [비주얼 테스트](#비주얼-테스트)
5. [인증 상태 관리](#인증-상태-관리)
6. [병렬 실행](#병렬-실행)

## 페이지 객체 모델 (POM)

### 페이지 클래스 정의

```typescript
// pages/LoginPage.ts
import { Page, Locator } from '@playwright/test'

export class LoginPage {
  readonly page: Page
  readonly emailInput: Locator
  readonly passwordInput: Locator
  readonly submitButton: Locator

  constructor(page: Page) {
    this.page = page
    this.emailInput = page.locator('[name="email"]')
    this.passwordInput = page.locator('[name="password"]')
    this.submitButton = page.locator('button[type="submit"]')
  }

  async goto() {
    await this.page.goto('/login')
  }

  async login(email: string, password: string) {
    await this.emailInput.fill(email)
    await this.passwordInput.fill(password)
    await this.submitButton.click()
  }
}
```

### POM 사용

```typescript
import { test, expect } from '@playwright/test'
import { LoginPage } from './pages/LoginPage'

test('로그인 성공', async ({ page }) => {
  const loginPage = new LoginPage(page)
  await loginPage.goto()
  await loginPage.login('user@example.com', 'password123')

  await expect(page).toHaveURL('/dashboard')
})
```

## 픽스처

### 커스텀 픽스처 정의

```typescript
// fixtures.ts
import { test as base } from '@playwright/test'
import { LoginPage } from './pages/LoginPage'
import { DashboardPage } from './pages/DashboardPage'

type Fixtures = {
  loginPage: LoginPage
  dashboardPage: DashboardPage
  authenticatedPage: Page
}

export const test = base.extend<Fixtures>({
  loginPage: async ({ page }, use) => {
    await use(new LoginPage(page))
  },

  dashboardPage: async ({ page }, use) => {
    await use(new DashboardPage(page))
  },

  authenticatedPage: async ({ page }, use) => {
    // 로그인 상태로 페이지 제공
    await page.goto('/login')
    await page.fill('[name="email"]', 'user@example.com')
    await page.fill('[name="password"]', 'password123')
    await page.click('button[type="submit"]')
    await page.waitForURL('/dashboard')
    await use(page)
  },
})

export { expect } from '@playwright/test'
```

## 네트워크 인터셉션

### API 응답 모킹

```typescript
test('API 에러 처리', async ({ page }) => {
  await page.route('**/api/users', (route) => {
    route.fulfill({
      status: 500,
      body: JSON.stringify({ error: '서버 오류' }),
    })
  })

  await page.goto('/users')
  await expect(page.locator('.error-message')).toContainText('서버 오류')
})
```

### 요청 대기

```typescript
test('폼 제출 후 API 호출 확인', async ({ page }) => {
  await page.goto('/contact')

  const responsePromise = page.waitForResponse('**/api/contact')

  await page.fill('[name="message"]', '안녕하세요')
  await page.click('button[type="submit"]')

  const response = await responsePromise
  expect(response.status()).toBe(200)
})
```

### 요청 수정

```typescript
test('헤더 추가', async ({ page }) => {
  await page.route('**/api/**', (route) => {
    route.continue({
      headers: {
        ...route.request().headers(),
        'X-Custom-Header': 'test-value',
      },
    })
  })
})
```

## 비주얼 테스트

### 스크린샷 비교

```typescript
test('홈페이지 스냅샷', async ({ page }) => {
  await page.goto('/')
  await expect(page).toHaveScreenshot('homepage.png')
})
```

### 요소 스냅샷

```typescript
test('버튼 스타일 확인', async ({ page }) => {
  await page.goto('/components')
  const button = page.locator('.primary-button')
  await expect(button).toHaveScreenshot('primary-button.png')
})
```

### 스냅샷 옵션

```typescript
test('동적 콘텐츠 제외', async ({ page }) => {
  await page.goto('/dashboard')
  await expect(page).toHaveScreenshot('dashboard.png', {
    mask: [page.locator('.timestamp'), page.locator('.user-avatar')],
    maxDiffPixels: 100,
  })
})
```

## 인증 상태 관리

### 스토리지 상태 저장

```typescript
// global-setup.ts
import { chromium } from '@playwright/test'

async function globalSetup() {
  const browser = await chromium.launch()
  const page = await browser.newPage()

  await page.goto('/login')
  await page.fill('[name="email"]', 'admin@example.com')
  await page.fill('[name="password"]', 'admin123')
  await page.click('button[type="submit"]')
  await page.waitForURL('/dashboard')

  await page.context().storageState({ path: './auth.json' })
  await browser.close()
}

export default globalSetup
```

### 스토리지 상태 사용

```typescript
// playwright.config.ts
export default defineConfig({
  globalSetup: './global-setup.ts',
  use: {
    storageState: './auth.json',
  },
})
```

### 테스트별 인증 상태

```typescript
test.describe('관리자 기능', () => {
  test.use({ storageState: './admin-auth.json' })

  test('관리자 대시보드 접근', async ({ page }) => {
    await page.goto('/admin')
    await expect(page.locator('h1')).toContainText('관리자')
  })
})
```

## 병렬 실행

### 설정

```typescript
// playwright.config.ts
export default defineConfig({
  workers: process.env.CI ? 2 : undefined,
  fullyParallel: true,
})
```

### 순차 실행이 필요한 경우

```typescript
test.describe.serial('순서가 중요한 테스트', () => {
  test('1단계: 데이터 생성', async ({ page }) => {
    // ...
  })

  test('2단계: 데이터 수정', async ({ page }) => {
    // ...
  })

  test('3단계: 데이터 삭제', async ({ page }) => {
    // ...
  })
})
```

## 디버깅

### UI 모드

```bash
npx playwright test --ui
```

### 트레이스 뷰어

```typescript
// playwright.config.ts
export default defineConfig({
  use: {
    trace: 'on-first-retry',
  },
})
```

### 디버그 모드

```bash
PWDEBUG=1 npx playwright test
```
