#!/usr/bin/env bash
# 3번 구글폼 → GitHub Pages 배포 (저장소 bling9540-spec/planbnb-global 이 이미 있어야 함)
# 사용: bash /workspace/planbnb-global-pages/deploy.sh
set -euo pipefail
REPO=bling9540-spec/planbnb-global
BASE=https://bling9540-spec.github.io/planbnb-global
cd "$(dirname "$0")"

echo "== 1) 저장소 확인 =="
if ! gh repo view "$REPO" >/dev/null 2>&1; then
  echo "저장소 $REPO 가 없습니다. GitHub에서 빈 공개 저장소를 먼저 만들어 주세요." >&2
  exit 2
fi
gh repo view "$REPO" --json name,visibility,defaultBranchRef,description --jq '.'

echo "== 2) 푸시 =="
git remote get-url origin >/dev/null 2>&1 || git remote add origin "https://github.com/$REPO.git"
git remote set-url origin "https://github.com/$REPO.git"
git push -u origin main

echo "== 3) GitHub Pages 활성화 =="
if ! gh api -X POST "/repos/$REPO/pages" \
      -f build_type=legacy -f 'source[branch]=main' -f 'source[path]=/' 2>/tmp/pages_err; then
  echo "POST /pages 실패: $(cat /tmp/pages_err)"
  echo "이미 켜져 있는지 확인:"; gh api "/repos/$REPO/pages" 2>&1 | head -20 || true
  echo "-> 이 경우 저장소 Settings > Pages 에서 Source: Deploy from a branch / main / (root) 로 직접 켜야 합니다." >&2
fi

echo "== 4) 빌드 대기 =="
for i in $(seq 1 30); do
  st=$(gh api "/repos/$REPO/pages/builds/latest" --jq '.status' 2>/dev/null || echo "unknown")
  echo "  build: $st"
  [ "$st" = "built" ] && break
  sleep 10
done

echo "== 5) URL 확인 =="
for u in "$BASE/" "$BASE/ko/" \
         "$BASE/ko/guides/small-batch-goods-oem.html" \
         "$BASE/ko/guides/kbrand-collab-sourcing.html" \
         "$BASE/google6027a38653478b7c.html" \
         "$BASE/articles/k-beauty-lipstick-perfume-devices-sourcing.html" \
         "$BASE/articles/k-food-health-supplements-wholesale.html" \
         "$BASE/articles/korea-apparel-phone-cases-brand-sourcing.html" \
         "$BASE/robots.txt" "$BASE/sitemap.xml"; do
  code=$(curl -s -o /dev/null -w '%{http_code}' "$u" || echo "ERR")
  echo "  $code  $u"
done
