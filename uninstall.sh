#!/bin/bash
# Claude Code Skills 제거 스크립트
# 사용법: ./uninstall.sh

set -e

SKILLS_DIR="$HOME/.claude/skills"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SOURCE_DIR="$SCRIPT_DIR/skills"

if [ ! -d "$SOURCE_DIR" ]; then
  echo "오류: skills 디렉토리를 찾을 수 없습니다."
  exit 1
fi

removed=0

for skill in "$SOURCE_DIR"/*/; do
  [ ! -d "$skill" ] && continue
  name=$(basename "$skill")
  target="$SKILLS_DIR/$name"

  if [ -L "$target" ]; then
    rm "$target"
    echo "  제거 완료: $name"
    removed=$((removed + 1))
  fi
done

echo ""
echo "제거: ${removed}개"
echo "Claude Code를 재시작하면 적용됩니다."
