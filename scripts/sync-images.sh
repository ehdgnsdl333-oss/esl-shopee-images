#!/usr/bin/env bash
#
# 맥 로컬 폴더의 이미지를 이 저장소로 복사하고 커밋·푸시합니다.
#
#   사용법: ./scripts/sync-images.sh <이미지_폴더_경로> [브랜치]
#   예시:   ./scripts/sync-images.sh ~/Desktop/shopee-new
#           ./scripts/sync-images.sh ~/Desktop/shopee-new main
#
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="${1:-}"
BRANCH="${2:-$(git -C "$REPO_ROOT" rev-parse --abbrev-ref HEAD)}"

if [[ -z "$SRC" ]]; then
  echo "사용법: $0 <이미지_폴더_경로> [브랜치]" >&2
  exit 1
fi

if [[ ! -d "$SRC" ]]; then
  echo "오류: 폴더를 찾을 수 없습니다 -> $SRC" >&2
  exit 1
fi

cd "$REPO_ROOT"

# 이름 규칙: ESL-SNACK-<코드>-<번호>.jpg
NAME_RE='^ESL-SNACK-[A-Z0-9-]+-[0-9]+\.(jpg|jpeg|png)$'

copied=0
skipped=0
overwritten=0

while IFS= read -r -d '' file; do
  base="$(basename "$file")"

  if ! [[ "$base" =~ $NAME_RE ]]; then
    echo "  건너뜀 (이름 규칙 불일치): $base"
    skipped=$((skipped + 1))
    continue
  fi

  if [[ -e "$REPO_ROOT/$base" ]]; then
    if cmp -s "$file" "$REPO_ROOT/$base"; then
      echo "  동일 (변경 없음): $base"
      continue
    fi
    echo "  덮어씀: $base"
    overwritten=$((overwritten + 1))
  else
    echo "  추가: $base"
    copied=$((copied + 1))
  fi

  cp "$file" "$REPO_ROOT/$base"
done < <(find "$SRC" -maxdepth 1 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' \) -print0)

echo
echo "추가 $copied건 / 덮어쓰기 $overwritten건 / 건너뜀 $skipped건"

if git diff --quiet && git diff --cached --quiet && [[ -z "$(git status --porcelain --untracked-files=normal)" ]]; then
  echo "변경 사항이 없어 커밋하지 않습니다."
  exit 0
fi

git status --short
echo
read -r -p "위 변경 사항을 '$BRANCH' 브랜치로 커밋·푸시할까요? [y/N] " reply
if [[ ! "$reply" =~ ^[Yy]$ ]]; then
  echo "취소했습니다. 파일은 복사된 상태로 남아 있습니다."
  exit 0
fi

git add -A
git commit -m "Sync product images from local folder ($copied added, $overwritten updated)"
git push -u origin "$BRANCH"

echo "완료: $BRANCH 브랜치에 푸시했습니다."
