#!/bin/bash
# Claude Code Skills 설치 스크립트
# 사용법: ./install.sh

set -e

SKILLS_DIR="$HOME/.claude/skills"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SOURCE_DIR="$SCRIPT_DIR/skills"

if [ ! -d "$SOURCE_DIR" ]; then
  echo "오류: skills 디렉토리를 찾을 수 없습니다."
  exit 1
fi

mkdir -p "$SKILLS_DIR"

installed=0
skipped=0

for skill in "$SOURCE_DIR"/*/; do
  [ ! -d "$skill" ] && continue
  name=$(basename "$skill")
  target="$SKILLS_DIR/$name"

  if [ -e "$target" ]; then
    echo "  이미 존재: $name"
    skipped=$((skipped + 1))
  else
    ln -s "$skill" "$target"
    echo "  설치 완료: $name"
    installed=$((installed + 1))
  fi
done

echo ""
echo "설치: ${installed}개 / 건너뜀: ${skipped}개"
echo "Claude Code를 재시작하면 스킬이 적용됩니다."
