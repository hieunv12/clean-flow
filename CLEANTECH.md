# Kỹ thuật Deep Clean (phân tích CleanMyMac) — bản đã kiểm chứng

Tài liệu này mổ xẻ **chính xác** các kỹ thuật mà các app dọn dẹp hạng CleanMyMac
dùng, kèm **lệnh shell** và **code Swift thật** (xem
[`DeepCleanTechniques.swift`](Sources/CleanFlow/Services/DeepCleanTechniques.swift)).
Mọi con số trong phần "Bằng chứng" là **đo thật trên máy này**, không phỏng đoán.

> Nguyên tắc vàng (CleanMyMac cũng vậy): **allowlist, không denylist**. Chỉ đụng
> vào các vị trí *biết chắc an toàn*. Không bao giờ quét/xoá tài liệu người dùng.
> Tất cả code dưới đây là **discovery read-only** — báo cáo thôi, chưa xoá.

---

## Bản đồ module CleanMyMac → kỹ thuật

| Module CleanMyMac | Kỹ thuật cốt lõi | Hàm trong code |
|---|---|---|
| System Junk → User/System Cache | Quét cây `Caches`, cộng allocated size | `ScanService` (đã có) |
| System Junk → Language Files | Gỡ `.lproj` ngôn ngữ không dùng | `unusedLanguages(in:)` |
| System Junk → Universal Binaries | `lipo -thin` bỏ slice CPU thừa | `universalBinarySavings(in:)` |
| System Junk → Broken Login Items | Plist trỏ tới binary đã xoá | `brokenLoginItems()` |
| Uninstaller | Tìm toàn bộ tàn dư theo bundle id | `leftovers(matching:)` |
| Large & Old Files | Hỏi Spotlight index (`mdfind`) | `largeFiles(minBytes:)` |
| Privacy | Cache/cookie/history trình duyệt | `browserPrivacy()` |
| Trash Bins | `~/.Trash` + `/Volumes/*/.Trashes` | `ScanService` (đã có) |

---

## 1. Cache & Log (đã có trong app)

**Kỹ thuật:** enumerate cấp 1 các thư mục allowlist → tính `totalFileAllocatedSize`
đệ quy song song bằng `TaskGroup`.

**Vị trí chuẩn:**
```
~/Library/Caches            /Library/Caches         (cần admin)
~/Library/Logs              /Library/Logs   /var/log (cần admin)
```
**Bằng chứng (máy này):** `~/Library/Caches` = **65.35 GB / 1.31 triệu file**.

**Mẹo quan trọng:** dùng `totalFileAllocatedSize` (dung lượng cấp phát thật trên
đĩa), KHÔNG dùng `fileSize` (kích thước logic) — chênh nhau do block rounding.
Đó là lý do app báo 65 GB còn `du -sh` báo 61G.

---

## 2. Language Files (.lproj) — `unusedLanguages(in:)`

CleanMyMac gỡ các bản địa hoá bạn không dùng. Mỗi app nhúng hàng chục `.lproj`.

**Lệnh tương đương:**
```bash
find /Applications/Xcode.app -name "*.lproj" -type d        # liệt kê
# giữ lại: Base.lproj, en.lproj, <ngôn ngữ hệ thống>
```
**Thuật toán:** giữ `Base` + `en` + `Locale.preferredLanguages`; phần còn lại =
reclaimable. (Xcode có thể chứa hàng trăm MB localizations.)

**An toàn:** an toàn cao, nhưng sửa nội dung bundle → **app sẽ mất chữ ký** với
một số app (Mac App Store apps). Flag để review.

---

## 3. Universal Binaries — `universalBinarySavings(in:)`

Trên Apple Silicon, app "universal" mang cả slice `x86_64` lẫn `arm64`. Slice
Intel **vô dụng** trên máy M-series → cắt được.

**Lệnh tương đương:**
```bash
lipo -archs "App.app/Contents/MacOS/App"        # → "x86_64 arm64"
lipo -detailed_info "...App"                      # đọc size từng slice
lipo "...App" -thin arm64 -output "...App"        # (hành động) cắt slice Intel
codesign --force --sign - "App.app"               # ký lại sau khi cắt
```
**Bằng chứng (máy này):** AnyDesk, Brave, Discord, Firefox, Chrome… đều
`[x86_64 arm64]`. AnyDesk binary 23 MB → cắt ~ một nửa.

**Thuật toán đo chính xác:** parse `lipo -detailed_info`, cộng các dòng `size <n>`
thuộc kiến trúc ≠ native. Đây là cách CleanMyMac báo con số "reclaimable" thật.

**An toàn:** rủi ro — phải **re-sign** sau khi thin, không làm với app sandbox/MAS.
`safeToRemove = false`.

---

## 4. Broken Login Items — `brokenLoginItems()`

Plist trong `~/Library/LaunchAgents` trỏ tới executable đã bị gỡ → rác khởi động.

**Lệnh tương đương:**
```bash
for p in ~/Library/LaunchAgents/*.plist; do
  prog=$(plutil -extract Program raw "$p" 2>/dev/null \
       || plutil -extract ProgramArguments.0 raw "$p")
  [ -e "$prog" ] || echo "HỎNG: $p → $prog"
done
```
**Bằng chứng (máy này):** tìm thấy thật —
`com.github.facebook.watchman.plist → /opt/homebrew/bin/watchman` (đã gỡ brew).

**An toàn:** rất an toàn (chỉ là plist hỏng). Nên `launchctl unload` trước khi xoá.

---

## 5. Uninstaller — tàn dư app — `leftovers(matching:)`

Kéo 1 app vào Trash KHÔNG xoá hết. CleanMyMac quét **mọi** vị trí support theo
bundle id để gỡ sạch.

**Các vị trí chuẩn macOS:**
```
~/Library/Application Support      ~/Library/Caches
~/Library/Preferences              ~/Library/Logs
~/Library/Containers               ~/Library/Group Containers
~/Library/Saved Application State  ~/Library/HTTPStorages
~/Library/WebKit                   ~/Library/Cookies
~/Library/LaunchAgents             ~/Library/Application Scripts
```
**Bằng chứng (máy này):** với `chrome` tìm thấy ngay rác ở `Caches`, `Preferences`
(`com.google.Chrome.plist`), `HTTPStorages`, `WebKit`.

**Mẹo:** match cả theo **bundle id** (chính xác) lẫn **tên app** (bắt
`Application Support/<Tên>`). Có thể tăng độ chính xác bằng cách đọc
`CFBundleIdentifier` từ `Info.plist` của app.

---

## 6. Large & Old Files — `largeFiles(minBytes:)`

Thay vì quét cả cây ổ đĩa (chậm), hỏi thẳng **Spotlight index** → gần như tức thì.

**Lệnh tương đương:**
```bash
mdfind -onlyin ~ 'kMDItemFSSize > 524288000'                  # > 500 MB
mdfind 'kMDItemFSSize > 1073741824 && kMDItemLastUsedDate < $time.this_month(-6)'
```
**Bằng chứng (máy này):** tìm ra ngay `~/.../Cursor/.../state.vscdb` = **12 GB**.

**Vì sao nhanh:** Spotlight đã index sẵn size/ngày → không tốn 1.3 triệu syscall
`stat` như quét cây. Đây là khác biệt lớn về kỹ thuật.

**An toàn:** chỉ liệt kê, `safeToRemove = false` — đây là file người dùng, phải tự quyết.

---

## 7. Privacy — `browserPrivacy()`

**Vị trí:**
```
~/Library/Caches/com.apple.Safari          ~/Library/Safari/History.db
~/Library/Application Support/Google/Chrome/Default/{Cookies,History,Cache}
~/Library/Caches/Firefox  ·  ~/Library/Caches/com.brave.Browser
```
**Bằng chứng (máy này):** Chrome Cookies 1.3 MB, Firefox Profiles **84 MB**,
Safari History 640 KB — tất cả tồn tại.

**An toàn:** xoá cache an toàn; xoá cookie/history sẽ **đăng xuất** các site →
luôn hỏi xác nhận.

---

## 8. Maintenance (CleanMyMac "Maintenance") — lệnh hệ thống

Không phải xoá file mà chạy tác vụ bảo trì:
```bash
sudo periodic daily weekly monthly      # chạy script bảo trì macOS
sudo purge                              # giải phóng inactive memory / disk cache
mdutil -E /                             # rebuild Spotlight index
killall -HUP mDNSResponder              # flush DNS
qlmanage -r cache                       # reset Quick Look thumbnails
atsutil databases -remove               # reset font cache
```
> Phần lớn cần `sudo` → trong app phải xin quyền qua `SMAppService` /
> privileged helper (XPC). Không nhét `sudo` thẳng vào code GUI.

---

## So sánh kỹ thuật: quét cây vs Spotlight

| | Quét cây (`enumerator`) | Spotlight (`mdfind`) |
|---|---|---|
| Tốc độ | 25–45s cho 61 GB caches | ~tức thì |
| Độ chính xác size | Tuyệt đối (allocated) | Theo index (có thể trễ) |
| Dùng cho | Cache/Log/Dev (cần size chính xác) | Large/Old files toàn ổ |
| CleanMyMac dùng | Cả hai — đúng việc đúng công cụ | |

---

## Tầng an toàn (giống "Smart" của CleanMyMac)

1. **Allowlist** — chỉ các path trong danh sách trắng.
2. **Phân loại `safeToRemove`** — cache/log = safe; binary thinning / large files /
   cookie = cần review.
3. **App đang chạy?** — không đụng cache app đang mở (`NSRunningApplication`).
4. **Quarantine trước, xoá sau** — di chuyển vào kho phục hồi, không `rm` ngay.
5. **Re-sign sau khi sửa bundle** (lproj / lipo).

---

## Tích hợp vào CleanFlow

`DeepCleanTechniques` đã build sẵn trong project. Để thêm 1 nhóm "Deep Clean" vào
Smart Clean, gọi trong `ScanService` (chạy được trong `TaskGroup` vì các hàm là
`nonisolated`, side-effect free):

```swift
let deep = DeepCleanTechniques.brokenLoginItems()
         + DeepCleanTechniques.unusedLanguages(in: URL(filePath: "/Applications"))
         + DeepCleanTechniques.leftovers(matching: "chrome")
// map [DeepFinding] -> ScanCategory rồi đưa vào preview như các nhóm hiện có.
```
Muốn mình nối thẳng các nhóm này vào màn Smart Clean (có card + preview + chọn
lọc) thì mình làm tiếp.
