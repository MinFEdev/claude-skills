# Claude Code Skills

Claude Code용 커스텀 스킬 모음. 한국어 개발 환경에 최적화된 워크플로우를 제공한다.

## 포함된 스킬

| 스킬 | 명령어 | 설명 |
|------|--------|------|
| git-commit | `/git-commit` | Conventional Commits 형식의 한국어 커밋 메시지 생성 |
| pr-create | `/pr-create` | GitHub PR 자동 생성 및 문서 작성 |
| pr-review | `/pr-review` | PR 코드 리뷰 (버그, 보안, 성능, 컨벤션) |
| readme-generator | `/readme-generator` | 프로젝트 분석 기반 README.md 생성 |
| storybook-generator | `/storybook-generator` | React 컴포넌트 Storybook 8 CSF3 stories 생성 |
| test-generator | `/test-generator` | Jest/Vitest/Playwright 테스트 코드 생성 |

## 설치

### 방법 1: 자동 설치 (권장)

```bash
git clone https://github.com/<your-username>/claude-code-skills.git ~/claude-code-skills
cd ~/claude-code-skills
./install.sh
```

symlink로 설치되므로 `git pull`만 하면 업데이트가 반영된다.

### 방법 2: 수동 복사

```bash
git clone https://github.com/<your-username>/claude-code-skills.git ~/claude-code-skills
cp -r ~/claude-code-skills/skills/* ~/.claude/skills/
```

### 설치 확인

Claude Code를 재시작한 후 `/git-commit` 등의 명령어가 인식되는지 확인한다.

## 제거

```bash
cd ~/claude-code-skills
./uninstall.sh
```

## 프로젝트 구조

```
skills/
├── git-commit/
│   └── SKILL.md
├── pr-create/
│   └── SKILL.md
├── pr-review/
│   └── SKILL.md
├── readme-generator/
│   ├── SKILL.md
│   └── references/
│       └── templates.md
├── storybook-generator/
│   ├── SKILL.md
│   └── references/
│       └── storybook-patterns.md
└── test-generator/
    ├── SKILL.md
    └── references/
        ├── jest-patterns.md
        ├── vitest-patterns.md
        └── playwright-patterns.md
```

## 커스터마이징

각 스킬의 `SKILL.md` 파일을 수정하여 워크플로우를 변경할 수 있다.

### SKILL.md 구조

```markdown
---
name: skill-name
description: 스킬 설명 (Claude가 자동 호출 판단에 사용)
---

# 스킬 본문
워크플로우, 규칙, 예시 등
```

## 기술 스택 기준

이 스킬들은 다음 환경을 기준으로 작성되었다:

- TypeScript / Next.js 15 / React 19
- Tailwind CSS / shadcn/ui
- Zustand / React Hook Form + Zod
- Storybook 8 / Jest / Vitest / Playwright

## 라이선스

MIT License
