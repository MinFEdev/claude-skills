# Storybook 8 CSF3 패턴 레퍼런스

## 목차

- [Meta 설정 상세](#meta-설정-상세)
- [argTypes 컨트롤 패턴](#argtypes-컨트롤-패턴)
- [Play 함수 패턴](#play-함수-패턴)
- [Decorator 패턴](#decorator-패턴)
- [컴포넌트 유형별 예시](#컴포넌트-유형별-예시)

---

## Meta 설정 상세

### 전체 Meta 옵션

```typescript
import type { Meta, StoryObj } from '@storybook/react';
import { fn } from '@storybook/test';

const meta = {
  title: 'Components/Button',
  component: Button,
  tags: ['autodocs'],
  // 모든 story의 기본 args
  args: {
    size: 'md',
    onClick: fn(),
  },
  argTypes: { /* Controls 설정 */ },
  parameters: {
    layout: 'centered',
  },
  decorators: [
    (Story) => (
      <div style={{ padding: '2rem' }}>
        <Story />
      </div>
    ),
  ],
} satisfies Meta<typeof Button>;

export default meta;
type Story = StoryObj<typeof meta>;
```

### parameters.layout 선택 기준

| 값 | 용도 |
|----|------|
| `'centered'` | 버튼, 뱃지 등 소형 컴포넌트 |
| `'padded'` | 카드, 폼 등 중간 크기 (기본값) |
| `'fullscreen'` | 페이지, 레이아웃, 네비게이션 |

---

## argTypes 컨트롤 패턴

### 카테고리별 그룹화

```typescript
argTypes: {
  variant: {
    control: 'select',
    options: ['primary', 'secondary', 'danger'],
    description: '버튼 스타일 변형',
    table: {
      defaultValue: { summary: 'primary' },
      category: 'Appearance',
    },
  },
  size: {
    control: 'radio',
    options: ['sm', 'md', 'lg'],
    description: '버튼 크기',
    table: { category: 'Appearance' },
  },
  label: {
    control: 'text',
    description: '버튼에 표시될 텍스트',
    table: { category: 'Content' },
  },
  disabled: {
    control: 'boolean',
    description: '비활성화 여부',
    table: { category: 'State' },
  },
  onClick: {
    action: 'clicked',
    description: '클릭 핸들러',
    table: { category: 'Events' },
  },
  // 내부 prop 숨기기
  internalId: {
    table: { disable: true },
  },
},
```

### 복합 타입 처리

```typescript
argTypes: {
  // 객체 prop → JSON 컨트롤
  style: { control: 'object' },
  // 배열 prop → JSON 컨트롤
  items: { control: 'object' },
  // 색상 → 컬러 피커
  color: { control: 'color' },
  // 날짜 → 날짜 선택
  date: { control: 'date' },
  // 범위 → 슬라이더
  opacity: { control: { type: 'range', min: 0, max: 1, step: 0.1 } },
},
```

---

## Play 함수 패턴

### 임포트

```typescript
import { within, userEvent, expect, fn, waitFor } from '@storybook/test';
```

### 버튼 클릭 검증

```typescript
export const ClickTest: Story = {
  args: { label: '클릭', onClick: fn() },
  play: async ({ canvasElement, args }) => {
    const canvas = within(canvasElement);
    await userEvent.click(canvas.getByRole('button'));
    await expect(args.onClick).toHaveBeenCalledTimes(1);
  },
};
```

### 폼 입력 + 제출

```typescript
export const FormSubmit: Story = {
  args: { onSubmit: fn() },
  play: async ({ canvasElement, args, step }) => {
    const canvas = within(canvasElement);

    await step('폼 입력', async () => {
      await userEvent.type(canvas.getByLabelText('이메일'), 'user@example.com');
      await userEvent.type(canvas.getByLabelText('비밀번호'), 'password123');
    });

    await step('폼 제출', async () => {
      await userEvent.click(canvas.getByRole('button', { name: /제출/i }));
    });

    await expect(args.onSubmit).toHaveBeenCalled();
  },
};
```

### 토글/모달 열기닫기

```typescript
export const ToggleOpen: Story = {
  play: async ({ canvasElement }) => {
    const canvas = within(canvasElement);

    // 토글 열기
    await userEvent.click(canvas.getByRole('button', { name: /열기/i }));
    await expect(canvas.getByRole('dialog')).toBeInTheDocument();

    // 토글 닫기
    await userEvent.click(canvas.getByRole('button', { name: /닫기/i }));
    await waitFor(() => {
      expect(canvas.queryByRole('dialog')).not.toBeInTheDocument();
    });
  },
};
```

### 유효성 검사 에러

```typescript
export const ValidationError: Story = {
  play: async ({ canvasElement }) => {
    const canvas = within(canvasElement);

    // 빈 폼 제출
    await userEvent.click(canvas.getByRole('button', { name: /제출/i }));

    // 에러 메시지 확인
    await expect(canvas.getByText('필수 입력 항목입니다')).toBeInTheDocument();
  },
};
```

### 비동기 로딩 상태

```typescript
export const WithLoading: Story = {
  play: async ({ canvasElement }) => {
    const canvas = within(canvasElement);

    await userEvent.click(canvas.getByRole('button'));

    // 로딩 표시 확인
    await expect(canvas.getByText('로딩 중...')).toBeInTheDocument();

    // 완료 대기
    await canvas.findByText('완료', {}, { timeout: 3000 });
  },
};
```

---

## Decorator 패턴

### Provider 래핑

```typescript
// ThemeProvider
decorators: [
  (Story) => (
    <ThemeProvider theme={defaultTheme}>
      <Story />
    </ThemeProvider>
  ),
],

// QueryClient
decorators: [
  (Story) => (
    <QueryClientProvider client={new QueryClient()}>
      <Story />
    </QueryClientProvider>
  ),
],
```

### Zustand 스토어 초기화

```typescript
decorators: [
  (Story) => {
    useStore.setState({ count: 0, user: null });
    return <Story />;
  },
],
```

### 고정 너비 레이아웃

```typescript
decorators: [
  (Story) => (
    <div style={{ width: '400px' }}>
      <Story />
    </div>
  ),
],

// Tailwind 사용 시
decorators: [
  (Story) => (
    <div className="w-[400px]">
      <Story />
    </div>
  ),
],
```

### Next.js 라우터

```typescript
import { RouterContext } from 'next/dist/shared/lib/router-context.shared-runtime';

decorators: [
  (Story) => (
    <RouterContext.Provider value={createMockRouter({})}>
      <Story />
    </RouterContext.Provider>
  ),
],
```

---

## 컴포넌트 유형별 예시

### 버튼 컴포넌트

```typescript
import type { Meta, StoryObj } from '@storybook/react';
import { within, userEvent, expect, fn } from '@storybook/test';
import { Button } from './Button';

const meta = {
  title: 'Components/Button',
  component: Button,
  tags: ['autodocs'],
  parameters: { layout: 'centered' },
  args: { onClick: fn() },
  argTypes: {
    variant: {
      control: 'select',
      options: ['primary', 'secondary', 'outline', 'ghost', 'danger'],
      table: { category: 'Appearance' },
    },
    size: {
      control: 'radio',
      options: ['sm', 'md', 'lg'],
      table: { category: 'Appearance' },
    },
    disabled: {
      control: 'boolean',
      table: { category: 'State' },
    },
  },
} satisfies Meta<typeof Button>;

export default meta;
type Story = StoryObj<typeof meta>;

export const Default: Story = {
  args: { children: '버튼' },
};

export const Primary: Story = {
  args: { variant: 'primary', children: '확인' },
};

export const Secondary: Story = {
  args: { variant: 'secondary', children: '취소' },
};

export const Danger: Story = {
  args: { variant: 'danger', children: '삭제' },
};

export const Disabled: Story = {
  args: { children: '비활성화', disabled: true },
};

export const AllSizes: Story = {
  render: (args) => (
    <div style={{ display: 'flex', gap: '1rem', alignItems: 'center' }}>
      <Button {...args} size="sm">Small</Button>
      <Button {...args} size="md">Medium</Button>
      <Button {...args} size="lg">Large</Button>
    </div>
  ),
};

export const ClickInteraction: Story = {
  args: { children: '클릭 테스트' },
  play: async ({ canvasElement, args }) => {
    const canvas = within(canvasElement);
    await userEvent.click(canvas.getByRole('button'));
    await expect(args.onClick).toHaveBeenCalledTimes(1);
  },
};
```

### 폼 Input 컴포넌트

```typescript
import type { Meta, StoryObj } from '@storybook/react';
import { within, userEvent, expect } from '@storybook/test';
import { Input } from './Input';

const meta = {
  title: 'Components/Form/Input',
  component: Input,
  tags: ['autodocs'],
  parameters: { layout: 'centered' },
  decorators: [
    (Story) => (
      <div style={{ width: '320px' }}>
        <Story />
      </div>
    ),
  ],
  argTypes: {
    type: {
      control: 'select',
      options: ['text', 'email', 'password', 'number'],
    },
  },
} satisfies Meta<typeof Input>;

export default meta;
type Story = StoryObj<typeof meta>;

export const Default: Story = {
  args: { placeholder: '입력해주세요' },
};

export const WithLabel: Story = {
  args: { label: '이메일', placeholder: 'user@example.com' },
};

export const WithError: Story = {
  args: { label: '이메일', error: '올바른 이메일을 입력해주세요' },
};

export const Disabled: Story = {
  args: { label: '이메일', value: 'user@example.com', disabled: true },
};

export const TypeInteraction: Story = {
  args: { label: '이름', placeholder: '이름을 입력하세요' },
  play: async ({ canvasElement }) => {
    const canvas = within(canvasElement);
    const input = canvas.getByLabelText('이름');
    await userEvent.type(input, '홍길동');
    await expect(input).toHaveValue('홍길동');
  },
};
```

### 카드 컴포넌트

```typescript
import type { Meta, StoryObj } from '@storybook/react';
import { Card } from './Card';

const meta = {
  title: 'Components/Card',
  component: Card,
  tags: ['autodocs'],
  parameters: { layout: 'centered' },
  decorators: [
    (Story) => (
      <div style={{ width: '360px' }}>
        <Story />
      </div>
    ),
  ],
} satisfies Meta<typeof Card>;

export default meta;
type Story = StoryObj<typeof meta>;

export const Default: Story = {
  args: {
    title: '카드 제목',
    description: '카드 설명 텍스트입니다.',
  },
};

export const WithImage: Story = {
  args: {
    title: '이미지 카드',
    description: '이미지가 포함된 카드입니다.',
    imageUrl: 'https://placehold.co/360x200',
  },
};

export const WithActions: Story = {
  args: {
    title: '액션 카드',
    description: '하단에 버튼이 있는 카드입니다.',
    showActions: true,
  },
};
```

### 모달/다이얼로그 컴포넌트

```typescript
import type { Meta, StoryObj } from '@storybook/react';
import { within, userEvent, expect, fn } from '@storybook/test';
import { Dialog } from './Dialog';

const meta = {
  title: 'Components/Dialog',
  component: Dialog,
  tags: ['autodocs'],
  parameters: { layout: 'centered' },
  args: {
    onClose: fn(),
    onConfirm: fn(),
  },
} satisfies Meta<typeof Dialog>;

export default meta;
type Story = StoryObj<typeof meta>;

export const Default: Story = {
  args: {
    open: true,
    title: '확인',
    description: '이 작업을 진행하시겠습니까?',
  },
};

export const Destructive: Story = {
  args: {
    open: true,
    title: '삭제 확인',
    description: '삭제된 데이터는 복구할 수 없습니다.',
    variant: 'destructive',
  },
};

export const ConfirmInteraction: Story = {
  args: {
    open: true,
    title: '확인',
    description: '계속하시겠습니까?',
  },
  play: async ({ canvasElement, args }) => {
    const canvas = within(canvasElement);
    await userEvent.click(canvas.getByRole('button', { name: /확인/i }));
    await expect(args.onConfirm).toHaveBeenCalled();
  },
};
```

### shadcn/ui 기반 컴포넌트

shadcn/ui 컴포넌트를 래핑한 경우 별도 설정 없이 동일한 패턴 적용.
Tailwind 클래스를 사용하는 decorator:

```typescript
decorators: [
  (Story) => (
    <div className="flex items-center justify-center p-8">
      <Story />
    </div>
  ),
],
```
