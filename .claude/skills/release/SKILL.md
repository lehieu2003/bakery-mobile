---
name: release
description: Chuẩn bị bản phát hành production — tạo nhánh release từ dev, bump version, mở PR release vào master. Chỉ chạy khi người dùng yêu cầu release.
disable-model-invocation: true
---

# Release dev → master

`master` = code đang chạy production. Chỉ thay đổi qua PR từ `release/*` (hoặc `hotfix/*`).
PR đồng bộ `master → dev` thường được squash, nên `dev` có cùng code với `master` nhưng không chứa
commit của `master`. Bước 3 bù lại chỗ đó (xem CONTRIBUTING.md, "Release & hotfix").

1. Hỏi người dùng số version mới (SemVer `X.Y.Z`) nếu chưa có. Version hiện tại là dòng `version:` trong
   `pubspec.yaml`, dạng `X.Y.Z+N` (`N` = build number, phải tăng mỗi lần phát hành lên store).
   `vPREV` là tag của bản trước.
2. Tạo nhánh: `git fetch origin --tags && git switch -c release/X.Y.Z origin/dev`.
3. `git merge --no-edit origin/master`. Bình thường không conflict vì code hai nhánh giống nhau. Nếu có
   conflict thì dừng lại và báo người dùng, không tự chọn bên.
4. Sửa `version: X.Y.Z+<N+1>` trong `pubspec.yaml` → commit `chore(release): vX.Y.Z`.
5. `bash scripts/validate.sh` phải xanh, và integration test trên emulator cũng phải xanh (xem CONTRIBUTING.md).
   Integration test chạy trên chính nhánh release. Nhánh tách từ `dev` mà chưa đồng bộ version sẽ bị
   dialog "Đã có phiên bản mới" che màn hình.
6. Liệt kê thay đổi bằng các PR đã merge vào `dev` sau `vPREV`:
   `gh pr list --base dev --state merged --search "merged:>$(git log -1 --format=%cI vPREV)" \
     --json number,title --jq '.[] | select(.title | startswith("chore: sync master") | not) | "- \(.title) (#\(.number))"'`
   Gom theo type (feat / fix / khác) rồi đưa vào body PR. Nêu rõ phụ thuộc phía server: tính năng nào
   cần bakery-web đã release endpoint tương ứng trước khi phát hành app.
7. `git push -u origin HEAD` rồi `gh pr create --base master --title "chore(release): vX.Y.Z"`.
   Nhắc người dùng ưu tiên merge bằng **merge commit**; squash cũng không hỏng, nhờ bước 3.
8. Khi người dùng báo đã merge: lấy commit mà PR tạo ra (`gh pr view <số> --json mergeCommit`), rồi
   `git tag vX.Y.Z <sha> && git push origin vX.Y.Z`. Tag kích hoạt `android-release.yml`: workflow build
   `.aab`/`.apk` bản prod và đăng GitHub Release. Theo dõi run tới khi xong, không build tay.
9. Mở PR `master → dev`: nhánh `chore/sync-master-vX.Y.Z` từ `origin/dev`, `git merge origin/master`,
   title `chore: sync master into dev after vX.Y.Z`. Mục đích là đưa số version mới về `dev`; squash được.
10. Nhắc người dùng đổi `latest_version` trong `public/app-config.json` của bakery-web thành `X.Y.Z`, qua
    PR bên web, để app cũ được mời cập nhật.
