# LangLoop

Nền tảng học tiếng Anh, tiếng Nhật và tiếng Trung. Đã xong đợt M1 (tài khoản, chọn ngôn ngữ, khung điều hướng), M2 (lộ trình, màn học, tiến độ, nhập bài học), M3 (tra cứu ngữ pháp và từ vựng, ôn ngắt quãng) và M4 (Kana, Kanji và luyện viết tiếng Nhật) của MVP. Các mục làm ở đợt sau ghi rõ "đang được xây".

| Thư mục | Nội dung |
|---|---|
| [`backend/`](backend) | API và Worker viết bằng Go, một khối chia module, PostgreSQL |
| [`mobile/`](mobile) | App iOS và Android viết bằng Flutter |
| [`web/`](web) | Web Next.js (`site/`), bộ chấm nét và token thiết kế (`packages/`), công cụ thử nghiệm (`tools/`) |
| [`deploy/`](deploy) | Docker Compose cho môi trường phát triển |
| [`docs/`](docs) | Tài liệu của app Flutter ban đầu |

## Chạy trên máy cá nhân

Cần Go 1.27, Flutter 3.47, Node.js 22 trở lên, pnpm và Docker. Chạy các lệnh từ thư mục gốc.

```bash
docker compose -f deploy/compose.yaml up -d
make -C backend migrate
make -C backend run                  # http://localhost:4000/health/ready
make -C backend worker               # cửa sổ khác, gửi email trong hàng đợi

pnpm -C web install
pnpm -C web --filter @langloop/web dev # http://localhost:3000

adb reverse tcp:4000 tcp:4000        # chỉ cần cho Android
cd mobile && flutter run             # app trên máy thật hoặc máy ảo
```

Email không gửi ra ngoài. Mở http://localhost:8025 để lấy mã xác minh. iPhone thật không dùng được `localhost` của máy tính, nên chạy với `--dart-define=API_BASE_URL=http://<địa chỉ máy tính>:4000`.

## Kiểm tra

| Lệnh | Việc |
|---|---|
| `make -C backend test lint` | Kiểm thử và soát lỗi backend. Đặt `TEST_DATABASE_URL` để chạy thêm phần cần PostgreSQL |
| `make -C backend lessons FILES="đường dẫn tuyệt đối"` | Kiểm tra tệp bài học, báo lỗi theo dòng. Mẫu của ba ngôn ngữ ở `backend/internal/lessonfile/testdata/` |
| `flutter analyze`, `flutter test` | Soát lỗi và kiểm thử app, chạy trong `mobile/` |
| `pnpm -C web typecheck` | Kiểm tra kiểu |
| `pnpm -C web test` | Kiểm thử phần TypeScript |
| `pnpm -C web boundaries` | Chặn gói TypeScript nhập sai chiều |
| `pnpm -C web build` | Dựng Web |
| `pnpm -C web trial 2 1` | Đo bộ chấm nét: hạt giống 2, mức viết ẩu 1 |
| `pnpm -C web lab` | Gói trang thử viết tay vào `web/tools/stroke-lab/dist/` |

## Bài học

Bài học là tệp YAML, mỗi ngôn ngữ một cấu trúc. Mẫu ở `backend/internal/lessonfile/testdata/`. Kiểm tra, rồi nhập vào cơ sở dữ liệu:

```bash
make -C backend lessons FILES="đường dẫn tuyệt đối"
cd backend && go run ./cmd/langloop import <tệp hoặc thư mục>
```

Nhập lại một tệp đã sửa thì câu hỏi có phiên bản mới, tiến độ của người học được giữ. Nhập `en-outline` và `ja-outline` (danh sách chương và chặng) cùng lúc với bài.

Bài `draft` và `in_review` không hiện cho người học. Để xem thử trên máy cá nhân, chạy API với `SHOW_DRAFTS=true`; bài sẽ mang nhãn "Bản nháp".

## Môi trường

`APP_ENV` là `local`, `staging` hoặc `production`. Ngoài máy cá nhân, backend dừng ngay nếu thiếu `DATABASE_URL`, `SMTP_ADDR`, `SMTP_USERNAME`, `SMTP_PASSWORD` hoặc `MAIL_FROM`. Ngoài máy cá nhân cần thêm `MEDIA_DIR` là thư mục bản thu âm, mặc định `media`. `SHOW_DRAFTS` không dùng được khi `APP_ENV=production`. Web đọc địa chỉ backend từ `API_URL` lúc dựng.

## Đăng nhập

Mới có đăng nhập bằng email. Nút Google và Facebook tạm ẩn trong app. Web giữ phiên trong cookie HttpOnly, app giữ trong vùng bảo mật của hệ điều hành. Sửa câu lệnh SQL ở `backend/internal/modules/identity/repository/queries.sql` rồi chạy `make -C backend sqlc`.

Phiên đăng nhập dài 30 ngày và tự gia hạn khi còn dùng. Đổi mật khẩu sẽ đăng xuất mọi thiết bị khác.

## Ba trung tâm học

Tiếng Anh, tiếng Nhật và tiếng Trung có menu và trang chủ riêng, không dùng chung một cấu trúc:

| | Web | App |
|---|---|---|
| Menu và trang chủ riêng | `web/site/src/centers/{en,ja,zh}/` | `mobile/lib/features/{english,japanese,chinese}/center/` |
| Lộ trình và thẻ bài học riêng | `web/site/src/centers/{en,ja,zh}/` | `mobile/lib/features/{english,japanese,chinese}/study/` |
| Khung chung | `web/site/src/shell/`, `web/site/src/centers/center.tsx` | `mobile/lib/features/center/` |
| Màn học, chấm bài, gửi kết quả | `web/site/src/study/` | `mobile/lib/features/learning/` |
| Từ vựng, ngữ pháp, mặt thẻ ôn riêng | `web/site/src/centers/{en,ja,zh}/library.tsx` | `*_library.dart` trong `study/` của từng ngôn ngữ |

App không còn dẫn tới bài học mẫu, tab Học, Trò chuyện và nhắc học của bản đầu, vì đó là dữ liệu giả. Mã của các phần này vẫn được giữ, đợt M2 không dùng tới.

## Chấm bài và học khi mất mạng

Web và app chấm ngay trên máy để phản hồi tức thì, máy chủ chấm lại và quyết định kết quả. Cả ba dùng chung ca kiểm thử `backend/internal/modules/learning/domain/testdata/grading_cases.json`; sửa luật chấm thì sửa cả ba nơi.

Lịch ôn tính ở máy chủ bằng FSRS (`backend/internal/modules/learning/domain/review.go`), Web và app chỉ gửi mức nhớ. Luật tìm không dấu ở `search.go` của máy chủ, `schedule.ts` của Web và `schedule.dart` của app phải giống nhau.

Mỗi bước học được lưu trên máy trước rồi mới gửi đi. Bài học xong khi mất mạng nằm trong hàng đợi và tự gửi khi có mạng. Mã lượt học do máy tạo, nên gửi trùng không tính hai lần. Mở một bài mới vẫn cần mạng.

## Hai bản bộ chấm nét

Web chấm bằng TypeScript (`web/packages/stroke-*`), app chấm bằng Dart (`mobile/lib/core/stroke` và `chinese_stroke_scorer.dart`, `japanese_stroke_scorer.dart`). Khi sửa thuật toán hay ngưỡng, sửa cả hai bên rồi xuất lại ca kiểm thử chung:

```bash
node web/tools/stroke-trial/export-cases.ts mobile/test/fixtures/stroke_cases.json mobile/test/fixtures/trace_cases.json
```

`flutter test` báo lỗi nếu hai bản cho kết quả khác nhau.

## Dữ liệu nét

Web và app lấy nét chữ Nhật từ máy chủ (`GET /v1/ja/strokes`), không đóng gói sẵn. Dữ liệu nằm ở `backend/internal/modules/langja/strokes/strokes.json`, gồm Kana và 125 chữ Kanji, lấy từ KanjiVG (CC BY-SA 3.0). Trang nào hiện nét chữ phải ghi nguồn. Tạo lại bằng `web/tools/stroke-trial/build-data.py`.

`web/packages/stroke-ja/data/trial.json` cũng lấy từ KanjiVG, `web/packages/stroke-zh/data/trial.json` lấy từ Hanzi Writer Data (Arphic Public License). Chỉ dùng để thử nghiệm cho tới khi có ý kiến pháp lý (việc 0.3 trong roadmap).
