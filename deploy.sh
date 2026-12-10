#!/usr/bin/env bash
# 검도 파지법 논문 사이트 GitHub Pages 배포 스크립트
# 사용법: bash work/gh-pages-deploy/deploy.sh
# 전제: hoya-indigo 저장소가 이미 존재해야 함(권한 문제로 저장소 생성은 사용자만 가능).
set -uo pipefail

OWNER="hoya-indigo"
REPO_NAME="hoya-indigo.github.io"
REPO="$OWNER/$REPO_NAME"
BASE="https://hoya-indigo.github.io"
cd "$(dirname "$0")" || exit 1

echo "== 1. 저장소 확인 =="
if ! gh repo view "$REPO" --json name,visibility,defaultBranchRef >/tmp/repo.json 2>/tmp/repo.err; then
  echo "저장소 $REPO 가 없습니다. 사용자가 빈 공개 저장소를 만들어야 합니다."
  cat /tmp/repo.err
  exit 2
fi
cat /tmp/repo.json
echo

echo "== 2. 푸시 =="
if ! git remote get-url origin >/dev/null 2>&1; then
  git remote add origin "https://github.com/$REPO.git"
fi
git push -u origin main || { echo "푸시 실패"; exit 3; }
echo

echo "== 3. Pages 상태 (API, pages 권한이 없으면 403일 수 있음) =="
gh api "repos/$REPO/pages" 2>&1 | head -20
echo

echo "== 4. 공개 URL 폴링 (최대 180초) =="
for i in $(seq 1 36); do
  code=$(curl -s -o /dev/null -w '%{http_code}' "$BASE/")
  echo "  시도 $i: $BASE/ -> $code"
  if [ "$code" = "200" ]; then break; fi
  sleep 5
done
echo

echo "== 5. 각 페이지 확인 =="
for u in / /en.html /ja.html /sitemap.xml /robots.txt; do
  printf "  %-14s " "$u"
  curl -s -o /dev/null -w '%{http_code} %{size_download}b\n' "$BASE$u"
done
