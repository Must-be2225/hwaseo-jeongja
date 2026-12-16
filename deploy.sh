#!/usr/bin/env bash
# 부동산이즈 화서역정자 홈페이지 → GitHub Pages 배포 스크립트
# 저장소(Must-be2225/hwaseo-jeongja)가 만들어지고 Pickle GitHub 연결이 그 저장소에
# 접근할 수 있게 된 뒤에 실행합니다.  사용법:  bash hwaseo-realty/deploy.sh
set -euo pipefail

REPO="Must-be2225/hwaseo-jeongja"
DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$DIR"

echo "① 저장소 확인"
gh repo view "$REPO" --json name,visibility,url --jq '"  \(.name) (\(.visibility)) \(.url)"'

echo "② 파일 커밋·푸시"
if [ ! -d .git ]; then
  git init -q
  git remote add origin "https://github.com/$REPO.git"
fi
git checkout -q -B main
git add index.html robots.txt sitemap.xml README.md deploy.sh assets
git -c user.name="Must-be2225" -c user.email="Must-be2225@users.noreply.github.com" \
    commit -q -m "부동산이즈 화서역정자 공인중개사사무소 홈페이지" || echo "  (변경 없음)"
git push -q -u origin main
echo "  pushed"

echo "③ GitHub Pages 활성화 (main / root)"
if ! gh api "repos/$REPO/pages" >/dev/null 2>&1; then
  gh api -X POST "repos/$REPO/pages" \
    -f "source[branch]=main" -f "source[path]=/" >/dev/null || \
    echo "  ⚠ Pages API 권한 없음 → 저장소 Settings → Pages 에서 'Deploy from a branch: main / (root)' 를 직접 선택"
else
  echo "  이미 활성화됨"
fi

echo "④ 배포 대기"
URL="https://must-be2225.github.io/hwaseo-jeongja/"
for i in $(seq 1 30); do
  code=$(curl -s -o /dev/null -w "%{http_code}" "$URL" || true)
  echo "  [$i] $code $URL"
  [ "$code" = "200" ] && break
  sleep 20
done
echo "완료: $URL"
