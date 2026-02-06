---
name: git-commit
description: >
  Conventional Commits 형식을 따르는 git commit 메시지 작성 및 커밋 실행.
  사용 시점: 커밋해줘, commit 해줘 요청 시, 변경사항 커밋 요청 시, 코드 작업 완료 후 커밋 필요 시.
  변경사항을 분석하여 적절한 타입(feat, fix, docs 등)과 한국어 메시지로 커밋 생성.
---

# Git Commit

Conventional Commits 규격에 따라 변경사항을 분석하고 커밋을 생성한다.

## 커밋 워크플로우

1. **변경사항 확인**: `git status`와 `git diff`로 변경사항 파악
2. **최근 커밋 스타일 확인**: `git log --oneline -5`로 기존 커밋 스타일 참고
3. **타입 결정**: 변경 내용에 맞는 Conventional Commits 타입 선택
4. **메시지 작성**: 한국어로 간결하게 "왜" 변경했는지 작성
5. **커밋 실행**: HEREDOC 형식으로 커밋 메시지 전달

## Conventional Commits 타입

| 타입 | 설명 | 예시 |
|------|------|------|
| `feat` | 새로운 기능 추가 | feat: 사용자 로그인 기능 추가 |
| `fix` | 버그 수정 | fix: 로그인 시 토큰 만료 오류 수정 |
| `docs` | 문서 변경 | docs: API 엔드포인트 설명 추가 |
| `style` | 코드 포맷팅 (기능 변경 없음) | style: 들여쓰기 수정 |
| `refactor` | 리팩토링 (기능/버그 수정 아님) | refactor: 인증 로직 분리 |
| `test` | 테스트 추가/수정 | test: 로그인 유닛 테스트 추가 |
| `chore` | 빌드, 설정 등 기타 변경 | chore: ESLint 설정 업데이트 |
| `perf` | 성능 개선 | perf: 이미지 로딩 최적화 |

## 커밋 메시지 형식

```
<타입>: <제목>

[본문 (선택)]

Co-Authored-By: Claude Opus 4.5 <noreply@anthropic.com>
```

**규칙:**
- 제목은 50자 이내, 마침표 없이
- 본문은 72자에서 줄바꿈
- "왜" 변경했는지에 집중 (무엇을 변경했는지는 diff에서 확인 가능)

## 커밋 실행 예시

```bash
git commit -m "$(cat <<'EOF'
feat: 사용자 프로필 이미지 업로드 기능 추가

프로필 페이지에서 사용자가 직접 이미지를 업로드할 수 있도록 구현

Co-Authored-By: Claude Opus 4.5 <noreply@anthropic.com>
EOF
)"
```

## 주의사항

- 커밋 전 반드시 `git status`로 스테이징 상태 확인
- `.env`, 인증 정보 등 민감한 파일은 커밋하지 않음
- pre-commit 훅 실패 시 새 커밋 생성 (--amend 사용 금지)
- `git add -A` 대신 파일명을 명시하여 스테이징
