# Quy trình làm việc (Git workflow & governance)

Áp dụng cho mọi người và mọi agent (Claude, Codex…). Các quy tắc được ép bằng git hooks
(`.githooks/`), CI (`.github/workflows/ci.yml`) và hook của Claude (`.claude/hooks/`).

## Nhánh

| Nhánh | Vai trò | Thay đổi bằng |
|---|---|---|
| `master` | Code production — build/deploy từ đây | PR từ `release/*` hoặc `hotfix/*` (ưu tiên merge commit) |
| `dev` | Nhánh tích hợp — mọi task merge vào đây | PR từ nhánh task (squash merge) |
| `<type>/<mô-tả>` | Một task | Commit trực tiếp |

**Không commit / push trực tiếp lên `master` hay `dev`.**

Repo private trên gói GitHub Free nên không bật được branch protection phía server. Thay vào đó,
workflow `protected-branch-guard.yml` kiểm tra mọi push vào `master`/`dev`: commit phải là merge của
một PR vào đúng nhánh đó. Push thẳng hoặc force push sẽ làm workflow fail và **tự tạo issue cảnh báo**.
Khi nâng GitHub Pro, bật branch protection (bắt buộc PR + check `test` xanh) để chặn hẳn.

Tên nhánh task: `<type>/<mô-tả-kebab-case>` — chữ thường, số, `.`, `_`, `-`.

| type | Dùng cho | Tách từ → PR vào |
|---|---|---|
| `feature` | Tính năng mới | `dev` → `dev` |
| `fix` | Sửa lỗi | `dev` → `dev` |
| `refactor`, `perf`, `test`, `docs`, `chore`, `ci` | Tương ứng | `dev` → `dev` |
| `hotfix` | Lỗi production khẩn cấp | `master` → `master` (rồi đồng bộ lại `dev`) |
| `release` | Chuẩn bị phát hành `X.Y.Z` | `dev` → `master` |

Ví dụ: `feature/orders-csv-export`, `fix/checkout-vnpay-callback`, `release/1.4.0`.

## Commit message — Conventional Commits

```
<type>(<scope>): <mô tả ngắn, mệnh lệnh>      ← header ≤ 100 ký tự

<body: vì sao thay đổi, ảnh hưởng — tuỳ chọn>

<footer: BREAKING CHANGE: …, Refs #123 — tuỳ chọn>
```

- `type` ∈ `feat` `fix` `chore` `docs` `refactor` `test` `perf` `build` `ci` `style` `revert`
- `scope` chữ thường (ví dụ `orders`, `auth`, `admin`, `story-6.2`); thay đổi phá vỡ tương thích thêm `!`: `feat(api)!: …`
- Mỗi commit một ý, build/test được. Không commit secret (`.env`), file build, thay đổi lạ không thuộc task.

Hook `commit-msg` kiểm tra header; CI kiểm tra lại mọi commit trong PR và PR title.
Hook `pre-commit` chặn commit có secret (token, API key, private key) bằng [gitleaks](https://github.com/gitleaks/gitleaks) — cài `brew install gitleaks`; chưa cài thì hook chỉ cảnh báo.

## Vòng đời một task

1. **Tạo nhánh** từ `dev` mới nhất: `git fetch origin && git switch -c feature/xyz origin/dev`
2. **Code + test**, commit theo quy ước.
3. **Validate** (bắt buộc trước PR): `bash scripts/validate.sh` — xem bảng dưới.
4. **Cập nhật với dev** nếu dev đã đi tiếp: `git fetch origin && git rebase origin/dev` (rồi validate lại).
5. **Mở PR vào `dev`** theo template; title theo Conventional Commits (squash merge sẽ dùng title này).
6. **Review + CI xanh** → người review merge bằng **Squash and merge**. Xoá nhánh sau khi merge.

Nhánh nhiều commit có ý nghĩa riêng (ví dụ thực thi plan theo từng task) có thể dùng
**Rebase and merge** để giữ từng commit — mọi commit đều đã qua kiểm tra quy ước.

## Gate trước khi mở PR — `bash scripts/validate.sh`

Script chạy lần lượt (dừng ở bước lỗi đầu tiên); CI chạy đúng script này trên mọi PR:

| # | Bước | Lệnh |
|---|---|---|
| 1 | Tên nhánh | `scripts/git-conventions.sh branch` |
| 2 | Commit messages từ `origin/dev` | `scripts/git-conventions.sh commits origin/dev` |
| 3 | `.env` (tạo từ `.env.example` nếu thiếu — là asset bắt buộc) | — |
| 4 | Dependencies | `fvm flutter pub get` |
| 5 | Format các file `.dart` thay đổi so với `dev` | `fvm dart format --set-exit-if-changed <files>` |
| 6 | Analyze — **0 issues** (kể cả info) | `fvm flutter analyze` |
| 7 | Unit + widget tests | `fvm flutter test` |

Luôn dùng **fvm** (SDK ghim trong `.fvmrc`) — `flutter` global là phiên bản khác.

Ngoài ra, theo loại thay đổi:
- Phụ thuộc endpoint/field mới của **bakery-web** → ghi rõ trong PR; app chỉ release sau khi web đã có.
- Thay đổi luồng chính (đăng nhập, giỏ hàng, checkout) → chạy integration test trên emulator:
  `fvm flutter test integration_test/app_e2e_test.dart -d <device> --flavor dev --dart-define-from-file=config/dev.json` (thêm `--dart-define=E2E_WRITE=true` để chạy cả bước tạo dữ liệu thật: lưu địa chỉ, đặt đơn).
- Thay đổi UI → chạy app kiểm tra thủ công, đính kèm ảnh chụp.
- Không commit `.env`, `android/key.properties`, keystore. `Podfile` và các dòng `#include? "Pods/…"` trong xcconfig đã được track.

## Môi trường (dev / prod)

| | dev | prod |
|---|---|---|
| Config Dart | `config/dev.json` | `config/prod.json` |
| `API_BASE_URL` | `http://10.0.2.2:3000` (bakery-web local, emulator Android) | `https://bakery.lehieu.dev` |
| App id (Android / iOS) / tên | `vn.phuongloan.bakery.dev` / "Bakery Dev" — cài song song với prod | `vn.phuongloan.bakery` / "Phương Loan Bakery" |
| Dải "DEV" ở góc | có | không |
| `.env` | override cục bộ (vd IP LAN cho máy thật) | **bị bỏ qua** |

- Chạy: `fvm flutter run --flavor dev --dart-define-from-file=config/dev.json` (iOS: bỏ `--flavor`).
- Build phát hành: `fvm flutter build appbundle --flavor prod --dart-define-from-file=config/prod.json`.
- Build thiếu `API_BASE_URL` sẽ dừng ngay khi khởi động; không truyền `FLAVOR` thì luôn là dev (không bao giờ vô tình thành prod).
- Thêm môi trường (vd staging): thêm `config/<env>.json` + một `productFlavors` trong `android/app/build.gradle.kts`.

App id `vn.phuongloan.bakery` **cố định vĩnh viễn** sau khi lên store — không đổi.

## Ký bản phát hành (Android)

Bản release ký bằng keystore riêng, cấu hình trong `android/key.properties` (đã gitignore). Thiếu file này
thì bản release tự ký bằng debug key — chạy được trên máy, nhưng **Play Console từ chối**.

1. Tạo keystore (một lần, ngoài repo):
   `keytool -genkey -v -keystore ~/keys/bakery-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
2. Tạo `android/key.properties`:
   ```properties
   storeFile=/Users/<bạn>/keys/bakery-upload.jks
   storePassword=<mật khẩu store>
   keyAlias=upload
   keyPassword=<mật khẩu key>
   ```
3. Build: `fvm flutter build appbundle --flavor prod --dart-define-from-file=config/prod.json`.

**Sao lưu keystore + mật khẩu** (trình quản lý mật khẩu). Bật *Play App Signing* khi tạo app trên Play Console:
keystore này chỉ là *upload key*, mất thì xin Google reset được; không bật thì mất key = không cập nhật app được nữa.
Không commit keystore hay `key.properties`.

## Release & hotfix

- **Release**: `release/X.Y.Z` từ `dev` → `git merge origin/master` → bump `version: X.Y.Z+N` trong
  `pubspec.yaml` (tăng cả build number `N`; commit `chore(release): vX.Y.Z`) → validate + integration test
  → PR vào `master` (ưu tiên merge commit) → tag `vX.Y.Z` trên commit mà PR tạo ra ở `master`. Tag kích
  hoạt workflow `android-release.yml`: build `.aab`/`.apk` bản prod và đăng GitHub Release.
  → mở PR `master → dev` (`chore: sync master into dev after vX.Y.Z`) để `dev` nhận số version mới;
  squash được.
  Thiếu bước đồng bộ này thì bản dev build từ `dev` mang version cũ (vd `1.14.0-dev`), thấp hơn
  `latest_version` trong `app-config.json` của web. Khi đó app hiện dialog "Đã có phiên bản mới" che
  màn hình và integration test fail.
- **Hotfix**: `hotfix/<mô-tả>` từ `master` → PR vào `master` → sau khi merge, mở PR `master → dev`
  để dev không mất bản sửa (squash được).

Merge kiểu nào cũng được, nhưng PR vào `master` nên dùng **merge commit**. PR đồng bộ `master → dev`
thường bị squash, nên lịch sử của `dev` không chứa commit của `master`. Code hai nhánh vẫn giống nhau,
chỉ khác lịch sử. Vì vậy nhánh release luôn **merge `master` vào trước** khi bump version. Nhờ bước
này, nhánh release chứa đủ lịch sử của `master` và PR không bị conflict.

Danh sách thay đổi của bản phát hành là các PR đã merge vào `dev` sau tag của bản trước (`vPREV`). Không
lấy theo `git log origin/master..HEAD`, vì sau các lần squash danh sách đó lặp lại commit đã phát hành:
`gh pr list --base dev --state merged --search "merged:>$(git log -1 --format=%cI vPREV)" --json number,title --jq '.[] | select(.title | startswith("chore: sync master") | not) | "- \(.title) (#\(.number))"'`.
Thay đổi thật so với production: `git diff --stat origin/master..HEAD`.

## Cài đặt local

Sau khi clone: `bash scripts/setup-hooks.sh` (bật git hooks), `cp .env.example .env` (để trống = dùng
`config/dev.json`; điền IP LAN khi chạy máy thật), `fvm install` để cài đúng Flutter SDK. Phiên Claude Code tự bật hooks khi khởi động.
Maintainer cần push thẳng lên nhánh bảo vệ (hiếm, ví dụ khởi tạo): `ALLOW_PROTECTED_PUSH=1 git push …`.
