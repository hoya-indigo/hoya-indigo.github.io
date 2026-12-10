# 배포 준비 상태 (2026-12-10)

## 결론
사이트 파일은 배포 직전까지 준비 완료. **GitHub 저장소 생성 권한이 없어 공개만 못 한 상태.**

## 막힌 지점 (검증된 오류 그대로)
| 시도 | 결과 |
|---|---|
| `gh repo create hoya-indigo.github.io --public` | `GraphQL: Resource not accessible by integration (createRepository)` |
| `gh api -X POST user/repos -f name=... -F private=false` | `403 Resource not accessible by integration` |
| `gh repo list` | 빈 목록 (저장소 0개) |
| `gh api repos/hoya-indigo/hoya-indigo.github.io` | `404 Not Found` |

Pickle GitHub App 설치(installation 191077636) 권한 — `evidence/github-app-installation.json`:
`contents: write, issues: write, actions: write, pull_requests: write, checks: read, statuses: read, metadata: read`
→ **administration 없음 = 저장소 생성 불가**, **pages 없음 = Pages API로 개시 불가**
→ repository_selection: `all` 이므로 **새 저장소가 생기면 그 저장소에는 바로 쓰기(contents: write) 가능**

## 사용자가 하면 되는 일 (1분)
1. https://github.com/new
2. Repository name: `hoya-indigo.github.io`
3. **Public**, Add a README / .gitignore / license **모두 체크 해제(빈 저장소)**
4. Create repository

→ 그다음 `bash work/gh-pages-deploy/deploy.sh` 한 번이면 푸시·공개·검증까지 끝.

## 이미 끝난 것
- `work/gh-pages-deploy/` : index.html(한국어)·en.html·ja.html·sitemap.xml·robots.txt·.nojekyll
  - `example.com` → `https://hoya-indigo.github.io` 전부 치환 (잔여 0)
  - 세 HTML의 `og:url` / `canonical` 주석 해제 + 실제 주소 입력 (index 19–20행, en 19–20행, ja 19–20행)
  - 로컬 git 커밋: `a73a7ed` (main), 원격 미등록
- 로컬 서버 검증: `/` 200 (610,123B) / `/en.html` 200 (379,475B) / `/ja.html` 200 (815,670B) / `/sitemap.xml` 200 / `/robots.txt` 200
- `sitemap.xml` XML 파싱 정상

## Pages 개시 경로 (푸시 후)
1. `<user>.github.io` 저장소는 기본 브랜치 루트에서 자동 게시되는 것이 정상 경로.
2. 자동 게시가 안 되면: App에 `actions: write`는 있으므로 `.github/workflows/pages.yml`(actions/deploy-pages)을 푸시하는 방법이 있다.
3. 그것도 안 되면 사용자가 저장소 Settings → Pages → Source: Deploy from a branch → main / (root) → Save 한 번.
