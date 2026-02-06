---
name: storybook-generator
description: >
  React 컴포넌트의 Storybook 파일(.stories.tsx) 자동 생성 스킬. Storybook 8 CSF3 형식으로
  컴포넌트를 분석하여 props, variants, 상태별 stories를 생성.
  사용 시점: (1) 스토리북 만들어줘, storybook 생성해줘 요청 시,
  (2) 이 컴포넌트 stories 파일 작성해줘 요청 시,
  (3) *.stories.tsx 파일 생성 요청 시,
  (4) 컴포넌트 문서화를 위한 storybook 요청 시.
  Default story, props별 variants, play function(인터랙션 테스트),
  decorators, args 테이블, autodocs를 포함한 완전한 story 파일 생성.
---

# Storybook Generator

React 컴포넌트를 분석하여 Storybook 8 CSF3 형식의 story 파일을 자동 생성한다.

## 워크플로우

### 1. 컴포넌트 분석

story 작성 전 대상 컴포넌트에서 다음을 파악:

1. **Props 인터페이스**: TypeScript 타입/인터페이스에서 모든 props 추출
2. **기본값**: defaultProps 또는 매개변수 기본값 확인
3. **variant 패턴**: union 타입 props (예: `variant: 'primary' | 'secondary'`)
4. **콜백 props**: `on*` 이벤트 핸들러 함수들
5. **children**: children prop 유무와 사용 패턴
6. **조건부 렌더링**: 특정 props 조합에 따른 분기
7. **상태 관리**: 내부 상태(useState)나 외부 상태(Zustand) 사용 여부

### 2. Story 파일 생성

컴포넌트 옆에 co-location 방식으로 `ComponentName.stories.tsx` 생성.

#### 기본 구조

```typescript
import type { Meta, StoryObj } from '@storybook/react';
import { fn } from '@storybook/test';
import { ComponentName } from './ComponentName';

const meta = {
  title: 'Components/ComponentName',
  component: ComponentName,
  tags: ['autodocs'],
  parameters: {
    layout: 'centered', // 'centered' | 'fullscreen' | 'padded'
  },
  args: {
    // 콜백 props에 fn() 할당
    onClick: fn(),
  },
  argTypes: {
    // props별 Controls 설정
  },
} satisfies Meta<typeof ComponentName>;

export default meta;
type Story = StoryObj<typeof meta>;
```

### 3. Story 구성 순서

다음 순서로 stories를 작성:

1. **Default**: 기본 props로 렌더링
2. **Variants**: union 타입 props 각 값별 story
3. **States**: disabled, loading, error 등 상태별 story
4. **Sizes**: 크기 variants가 있는 경우
5. **Composition**: 여러 props 조합 (render 함수 활용)
6. **Interaction**: play 함수를 이용한 인터랙션 테스트

### 4. argTypes 설정 규칙

| props 타입 | control | 설정 |
|-----------|---------|------|
| `string` | `text` | 기본 텍스트 입력 |
| `boolean` | `boolean` | 토글 스위치 |
| union literal (`'a' \| 'b'`) | `select` | `options: ['a', 'b']` |
| 2-3개 union | `radio` | `options` 배열 |
| `number` | `number` | 숫자 입력 |
| `() => void` 등 함수 | `false` | action 설정: `{ action: 'clicked' }` |
| 내부 전용 prop | `false` | `table: { disable: true }` |

### 5. Play 함수 작성 기준

다음 인터랙션이 있는 컴포넌트에 play 함수 추가:

- 버튼 클릭 → `onClick` 호출 검증
- 폼 입력 → 값 입력 및 제출 검증
- 토글/스위치 → 상태 변경 검증
- 드롭다운/모달 → 열기/닫기 검증

```typescript
import { within, userEvent, expect, fn } from '@storybook/test';

export const ClickTest: Story = {
  args: { label: '클릭' },
  play: async ({ canvasElement, args }) => {
    const canvas = within(canvasElement);
    await userEvent.click(canvas.getByRole('button'));
    await expect(args.onClick).toHaveBeenCalledTimes(1);
  },
};
```

### 6. Decorator 적용 기준

필요한 경우에만 데코레이터 추가:

- **Provider 래핑**: ThemeProvider, QueryClientProvider 등 컨텍스트 필요 시
- **레이아웃**: 고정 너비/높이가 필요한 컴포넌트
- **Zustand 스토어**: `useStore.setState()`로 초기화 필요 시
- **라우터**: Next.js 라우팅 의존 컴포넌트

### 7. title 네이밍 컨벤션

```
Components/Button        # 일반 UI 컴포넌트
Components/Form/Input    # 폼 관련 컴포넌트
Layout/Header            # 레이아웃 컴포넌트
Pages/Home               # 페이지 컴포넌트
```

기존 프로젝트에 `.storybook/` 설정이나 다른 stories 파일이 있으면 해당 네이밍 컨벤션을 따른다.

## 레퍼런스

상세 패턴이 필요한 경우:
- **Storybook 8 CSF3 전체 패턴**: [references/storybook-patterns.md](references/storybook-patterns.md) - Meta/StoryObj 타입, play 함수, autodocs, argTypes, 데코레이터 상세 패턴
