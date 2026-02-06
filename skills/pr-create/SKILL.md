---
name: pr-create
description: >
  GitHub PR 생성 및 문서 자동 작성 스킬. 브랜치의 모든 커밋과 변경사항을 분석하여
  체계적인 PR 문서를 생성하고 GitHub에 PR을 올림.
  사용 시점: PR 올려줘, PR 생성해줘, PR 만들어줘 요청 시.
---

# PR Create

브랜치의 변경사항을 분석하여 PR 문서를 자동 생성하고 GitHub에 PR을 올린다.

## 사용법

```
/pr-create
/pr-create --draft
/pr-create --base develop
```

### 옵션

| 옵션 | 설명 | 기본값 |
|------|------|--------|
| `--draft` | 드래프트 PR로 생성 | false |
| `--base <브랜치>` | 베이스 브랜치 지정 | main |
| `--no-push` | PR 문서만 생성 (실제 PR 안 올림) | false |

## 워크플로우

### 1. 현재 상태 확인

```bash
# 현재 브랜치 확인
git branch --show-current

# 베이스 브랜치와의 차이 확인
git log main..HEAD --oneline

# 변경된 파일 목록
git diff main...HEAD --name-status

# 상세 변경사항
git diff main...HEAD --stat
```

### 2. 커밋 히스토리 분석

모든 커밋을 분석하여 다음을 파악한다:
- 전체 변경 범위 (단일 커밋이 아닌 브랜치 전체)
- 주요 기능/수정 사항
- 변경 파일 카테고리 (기능, 테스트, 설정 등)

### 3. PR 문서 생성

#### PR 제목 규칙
- 70자 이내
- Conventional Commits 타입 사용
- 핵심 변경사항 요약

```
feat: 사용자 프로필 이미지 업로드 기능 추가
fix: 로그인 토큰 만료 시 리다이렉트 오류 수정
refactor: 인증 모듈 구조 개선
```

#### PR 본문 템플릿

```markdown
## 개요
이 PR이 해결하는 문제 또는 추가하는 기능을 1-2문장으로 설명

## 변경사항
- 주요 변경사항 1
- 주요 변경사항 2
- 주요 변경사항 3

## 변경 파일
| 파일 | 변경 내용 |
|------|-----------|
| src/xxx.ts | 기능 추가/수정 설명 |

## 스크린샷 (UI 변경 시)
해당 없음 / 스크린샷 첨부 안내

## 테스트
- [ ] 로컬에서 테스트 완료
- [ ] 새 기능에 대한 테스트 코드 추가
- [ ] 기존 테스트 통과 확인

## 체크리스트
- [ ] 코드 셀프 리뷰 완료
- [ ] any 타입 사용하지 않음
- [ ] 반응형 구현 확인 (UI 변경 시)
- [ ] 불필요한 console.log 제거

## 관련 이슈
closes #이슈번호 (있는 경우)
```

### 4. PR 생성

```bash
# 리모트에 푸시 (필요한 경우)
git push -u origin <현재브랜치>

# PR 생성
gh pr create --title "PR 제목" --body "$(cat <<'EOF'
PR 본문 내용...
EOF
)"

# 드래프트로 생성
gh pr create --draft --title "PR 제목" --body "..."

# 베이스 브랜치 지정
gh pr create --base develop --title "PR 제목" --body "..."
```

### 5. 결과 출력

PR 생성 후 다음 정보를 출력한다:
- PR URL
- PR 번호
- 리뷰어 지정 안내 (필요 시)

## 문서 작성 원칙

1. **간결하게**: 핵심 변경사항 위주로 작성
2. **구체적으로**: "개선", "수정" 같은 모호한 표현 대신 구체적 내용
3. **리뷰어 관점**: 리뷰어가 PR을 이해하는 데 필요한 정보 포함
4. **한국어 작성**: CLAUDE.md 설정에 따라 한국어로 작성

## 변경사항 분류 기준

| 타입 | 해당 파일/변경 |
|------|---------------|
| 기능 | src/, lib/, components/ |
| 테스트 | tests/, __tests__/, *.test.*, *.spec.* |
| 설정 | package.json, tsconfig.json, .eslintrc 등 |
| 문서 | README, docs/, *.md |
| 스타일 | styles/, *.css, *.scss |

## 예시

### 입력
```
/pr-create
```

### 분석 결과
```
브랜치: feature/user-profile
베이스: main
커밋 수: 5개
변경 파일: 8개 (+245, -32)
```

### 생성된 PR

**제목**: `feat: 사용자 프로필 페이지 구현`

**본문**:
```markdown
## 개요
사용자가 자신의 프로필 정보를 확인하고 수정할 수 있는 페이지 추가

## 변경사항
- 프로필 페이지 컴포넌트 구현
- 프로필 이미지 업로드 기능 추가
- 사용자 정보 수정 API 연동
- 프로필 관련 Zustand 스토어 추가

## 변경 파일
| 파일 | 변경 내용 |
|------|-----------|
| src/pages/profile/page.tsx | 프로필 페이지 메인 컴포넌트 |
| src/components/ProfileForm.tsx | 프로필 수정 폼 |
| src/stores/profileStore.ts | 프로필 상태 관리 |
| src/api/profile.ts | 프로필 API 함수 |

## 테스트
- [x] 로컬에서 테스트 완료
- [x] 프로필 수정 기능 정상 동작 확인
- [ ] 테스트 코드 추가 예정

## 체크리스트
- [x] 코드 셀프 리뷰 완료
- [x] any 타입 사용하지 않음
- [x] 반응형 구현 확인
- [x] 불필요한 console.log 제거
```

## 주의사항

- 푸시 전 `git status`로 커밋되지 않은 변경사항 확인
- 베이스 브랜치가 최신인지 확인 권장
- PR 생성은 사용자 GitHub 계정으로 수행됨
- `gh auth login`으로 인증 필요
