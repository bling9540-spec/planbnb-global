#!/usr/bin/env bash
# 3번 구글폼 → GitHub Pages 배포 (저장소 bling9540-spec/planbnb-global)
# GitHub Pages 소스가 main /docs 로 설정되어 있으므로, 루트의 배포본을 docs/ 로 복사한 뒤 푸시한다.
#   - 사이트 원본(수정은 여기서): index.html, ko/, articles/, assets/, sitemap.xml, robots.txt, .nojekyll, google*.html
#   - docs/ 는 배포용 사본이다. 직접 고치지 말고 이 스크립트로 동기화한다.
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
gh repo view "$REPO" --json name,visibility,defaultBranchRef --jq '.'

echo "== 2) docs/ 동기화 (Pages 소스 = main /docs) =="
mkdir -p docs
cp -a index.html robots.txt sitemap.xml .nojekyll docs/
cp -a google*.html docs/ 2>/dev/null || true
cp -a ko articles assets docs/
find docs -name '.DS_Store' -delete 2>/dev/null || true

echo "== 3) 푸시 =="
git remote get-url origin >/dev/null 2>&1 || git remote add origin "https://github.com/$REPO.git"
git remote set-url origin "https://github.com/$REPO.git"
git add -A
if git diff --cached --quiet; then
  echo "  변경 없음 — 푸시 생략"
else
  git -c user.name="bling9540-spec" -c user.email="bling9540@naver.com" \
      commit -q -m "Deploy site from docs/ ($(date +%Y-%m-%d\ %H:%M))"
  git push origin main
fi

echo "== 4) Pages 상태 (권한 없으면 404가 정상) =="
gh api "/repos/$REPO/pages" --jq '{status,html_url,build_type,source}' 2>&1 | head -5 || true

echo "== 5) 빌드 대기·URL 확인 =="
for i in $(seq 1 12); do
  code=$(curl -s -o /dev/null -w '%{http_code}' "$BASE/" || echo ERR)
  echo "  try $i: $code  $BASE/"
  [ "$code" = "200" ] && break
  sleep 10
done
for u in "$BASE/" "$BASE/ko/" \
         "$BASE/ko/guides/small-batch-goods-oem.html" \
         "$BASE/ko/guides/kbrand-collab-sourcing.html" \
         "$BASE/ko/guides/phone-case-1ea-quote-guide.html" \
         "$BASE/ko/guides/custom-phone-case-oem-specs.html" \
         "$BASE/ko/guides/export-voucher-vietnam-oem-2027.html" \
         "$BASE/ko/guides/smarttok-keyring-small-batch.html" \
         "$BASE/ko/guides/powerbank-oem-certification.html" \
         "$BASE/articles/korea-phone-case-small-batch-oem.html" \
         "$BASE/ko/guides/vietnam-cosmetics-registration-2026.html" \
         "$BASE/ko/guides/china-vs-vietnam-oem-guide.html" \
         "$BASE/articles/earpearp-kbrand-collab-wholesale.html" \
         "$BASE/ko/guides/acrylic-keyring-1ea.html" \
         "$BASE/ko/guides/cheering-towel-apparel-small-batch.html" \
         "$BASE/articles/korea-goods-small-batch-oem.html" \
         "$BASE/ko/guides/vietnam-cosmetics-labeling-pif.html" \
         "$BASE/ko/guides/1688-china-oem-qc-checklist.html" \
         "$BASE/articles/korea-cheering-towel-apparel-oem.html" \
         "$BASE/ko/guides/vietnam-cosmetics-notification-form.html" \
         "$BASE/ko/guides/export-voucher-2027-application.html" \
         "$BASE/articles/k-beauty-vietnam-registration-labeling.html" \
         "$BASE/ko/guides/lightstick-acrylic-led-oem.html" \
         "$BASE/ko/guides/1688-china-oem-customs-duty-fta.html" \
         "$BASE/articles/k-food-supplement-export-labeling-oem.html" \
         "$BASE/ko/guides/k-beauty-device-oem-certification.html" \
         "$BASE/ko/guides/goods-packaging-sticker-small-batch.html" \
         "$BASE/articles/vietnam-apparel-sewn-goods-oem.html" \
         "$BASE/ko/guides/print-small-batch-posters-banners.html" \
         "$BASE/ko/guides/smarttok-grip-types-magsafe.html" \
         "$BASE/articles/korea-merch-bundle-packaging-moq.html" \
         "$BASE/ko/guides/promotional-goods-price-moq.html" \
         "$BASE/ko/guides/keyring-smarttok-hardware-parts.html" \
         "$BASE/articles/vietnam-knit-vs-woven-apparel-oem.html" \
         "$BASE/ko/guides/office-stationery-promo-small-batch.html" \
         "$BASE/ko/guides/vietnam-cosmetics-renewal-customs.html" \
         "$BASE/articles/korea-promotional-goods-corporate-oem.html" \
         "$BASE/ko/guides/goods-set-kitting-qc-checklist.html" \
         "$BASE/ko/guides/export-packaging-carton-cushioning-oem.html" \
         "$BASE/articles/korea-custom-notebooks-planners-oem.html" \
         "$BASE/ko/guides/custom-pen-namecard-envelope-oem.html" \
         "$BASE/ko/guides/china-cny-production-schedule-oem.html" \
         "$BASE/articles/korea-custom-packaging-box-sourcing.html" \
         "$BASE/ko/guides/vietnam-cosmetics-distribution-advertising.html" \
         "$BASE/ko/guides/1688-small-batch-sourcing-oem.html" \
         "$BASE/articles/korea-cosmetic-eco-packaging-oem.html" \
         "$BASE/ko/guides/vietnam-printing-label-packaging-sourcing.html" \
         "$BASE/ko/guides/china-oem-contract-mold-ownership.html" \
         "$BASE/articles/k-beauty-cosmetic-labeling-pif-mocra.html" \
         "$BASE/ko/guides/ecobag-pouch-fabric-goods-oem.html" \
         "$BASE/ko/guides/vietnam-cosmetics-customs-fta-guide.html" \
         "$BASE/articles/china-oem-aql-inspection-guide.html" \
         "$BASE/ko/guides/tumbler-bottle-engraving-goods-oem.html" \
         "$BASE/ko/guides/china-oem-defect-claim-return-refund.html" \
         "$BASE/articles/k-beauty-us-retail-packaging-import-readiness.html" \
         "$BASE/ko/guides/charger-cable-usb-pd-oem-kc.html" \
         "$BASE/ko/guides/china-oem-payment-remittance-vat-invoice.html" \
         "$BASE/articles/import-from-korea-sourcing-agent-guide.html" \
         "$BASE/ko/guides/umbrella-parasol-promo-oem.html" \
         "$BASE/ko/guides/eco-certification-fsc-grs-oeko-tex-oem.html" \
         "$BASE/articles/k-beauty-us-retailer-onboarding-edi-compliance.html" \
         "$BASE/ko/guides/mug-ceramic-glass-cup-promo-oem.html" \
         "$BASE/ko/guides/vietnam-cosmetics-decree-2027-management-number.html" \
         "$BASE/articles/k-brand-us-amazon-fba-tiktok-shop-fulfillment.html" \
         "$BASE/ko/guides/middle-east-halal-export-certification.html" \
         "$BASE/ko/guides/uflpa-eu-forced-labour-supply-chain.html" \
         "$BASE/articles/k-brand-us-recall-returns-inventory-recovery.html" \
         "$BASE/assets/guide-goods-set-kitting.jpg" \
         "$BASE/assets/guide-export-packaging.jpg" \
         "$BASE/assets/guide-korea-notebooks-oem.jpg" \
         "$BASE/assets/guide-pen-namecard-envelope.jpg" \
         "$BASE/assets/guide-china-cny-schedule.jpg" \
         "$BASE/assets/guide-korea-packaging-box.jpg" \
         "$BASE/assets/guide-vietnam-cosmetics-advertising.jpg" \
         "$BASE/assets/guide-1688-small-batch.jpg" \
         "$BASE/assets/guide-korea-eco-packaging.jpg" \
         "$BASE/assets/guide-vietnam-printing-label.jpg" \
         "$BASE/assets/guide-china-oem-contract.jpg" \
         "$BASE/assets/guide-k-beauty-labeling-mocra.jpg" \
         "$BASE/assets/guide-ecobag-pouch-goods.jpg" \
         "$BASE/assets/guide-vietnam-cosmetics-customs.jpg" \
         "$BASE/assets/guide-china-aql-inspection.jpg" \
         "$BASE/assets/guide-tumbler-engraving.jpg" \
         "$BASE/assets/guide-china-defect-claim.jpg" \
         "$BASE/assets/guide-kbeauty-us-retail.jpg" \
         "$BASE/assets/guide-charger-cable-oem.jpg" \
         "$BASE/assets/guide-china-remittance-vat.jpg" \
         "$BASE/assets/guide-import-from-korea.jpg" \
         "$BASE/assets/guide-umbrella-oem.jpg" \
         "$BASE/assets/guide-eco-certification.jpg" \
         "$BASE/assets/guide-us-retailer-onboarding.jpg" \
         "$BASE/assets/guide-mug-ceramic-glass.jpg" \
         "$BASE/assets/guide-vietnam-cosmetics-decree.jpg" \
         "$BASE/assets/guide-amazon-tiktok-fulfillment.jpg" \
         "$BASE/assets/guide-middle-east-halal.jpg" \
         "$BASE/assets/guide-supply-chain-due-diligence.jpg" \
         "$BASE/assets/guide-us-recall-returns.jpg" \
         "$BASE/assets/guide-office-stationery.jpg" \
         "$BASE/assets/guide-vietnam-cosmetics-renewal.jpg" \
         "$BASE/assets/guide-korea-promo-oem.jpg" \
         "$BASE/assets/guide-promo-goods-price.jpg" \
         "$BASE/assets/guide-keyring-hardware.jpg" \
         "$BASE/assets/guide-vietnam-knit-woven.jpg" \
         "$BASE/assets/guide-vietnam-cosmetics-form.jpg" \
         "$BASE/assets/guide-export-voucher-2027.jpg" \
         "$BASE/assets/guide-lightstick-oem.jpg" \
         "$BASE/assets/guide-china-customs.jpg" \
         "$BASE/assets/guide-kfood-labeling.jpg" \
         "$BASE/assets/guide-beauty-device-oem.jpg" \
         "$BASE/assets/guide-goods-packaging.jpg" \
         "$BASE/assets/guide-vietnam-sewn-oem.jpg" \
         "$BASE/assets/guide-print-small-batch.jpg" \
         "$BASE/assets/guide-smarttok-grip.jpg" \
         "$BASE/assets/guide-merch-bundle.jpg" \
         "$BASE/ko/guides/us-tariffs-customs-2027-korea.html" \
         "$BASE/ko/guides/indonesia-bpom-malaysia-npra-cosmetics-registration.html" \
         "$BASE/articles/korea-us-tariffs-2027-de-minimis-section-301.html" \
         "$BASE/assets/guide-us-tariffs-2027.jpg" \
         "$BASE/assets/guide-indonesia-malaysia-cosmetics.jpg" \
         "$BASE/assets/guide-korea-us-tariff-2027.jpg" \
         "$BASE/ko/guides/awards-trophies-medals-oem.html" \
         "$BASE/ko/guides/china-holidays-2027-production-calendar.html" \
         "$BASE/articles/china-factory-holidays-2027-production-calendar.html" \
         "$BASE/assets/guide-awards-trophies.jpg" \
         "$BASE/assets/guide-china-holidays-2027.jpg" \
         "$BASE/assets/guide-china-factory-holidays-2027.jpg" \
         "$BASE/ko/guides/vietnam-tet-2027-production-calendar.html" \
         "$BASE/ko/guides/cap-apron-embroidery-small-batch.html" \
         "$BASE/articles/vietnam-tet-2027-factory-holiday-calendar.html" \
         "$BASE/assets/guide-vietnam-tet-2027.jpg" \
         "$BASE/assets/guide-cap-apron-embroidery.jpg" \
         "$BASE/assets/guide-vietnam-tet-en.jpg" \
         "$BASE/sitemap.xml" "$BASE/robots.txt" \
         "$BASE/google6027a38653478b7c.html"; do
  echo "  $(curl -s -o /dev/null -w '%{http_code}' "$u")  $u"
done
