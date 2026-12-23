# LangLoop

Nền tảng học tiếng Anh, tiếng Nhật và tiếng Trung. Đang ở Giai đoạn 0: khung dự án và thử nghiệm kỹ thuật.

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

## Môi trường

`APP_ENV` là `local`, `staging` hoặc `production`. Ngoài máy cá nhân, backend dừng ngay nếu thiếu `DATABASE_URL`, `SMTP_ADDR`, `SMTP_USERNAME`, `SMTP_PASSWORD` hoặc `MAIL_FROM`. Web đọc địa chỉ backend từ `API_URL` lúc dựng.

## Đăng nhập

Mới có đăng nhập bằng email. Nút Google và Facebook tạm ẩn trong app. Web giữ phiên trong cookie HttpOnly, app giữ trong vùng bảo mật của hệ điều hành. Sửa câu lệnh SQL ở `backend/internal/modules/identity/repository/queries.sql` rồi chạy `make -C backend sqlc`.

## Hai bản bộ chấm nét

Web chấm bằng TypeScript (`web/packages/stroke-*`), app chấm bằng Dart (`mobile/lib/core/stroke` và `chinese_stroke_scorer.dart`, `japanese_stroke_scorer.dart`). Khi sửa thuật toán hay ngưỡng, sửa cả hai bên rồi xuất lại ca kiểm thử chung:

```bash
node web/tools/stroke-trial/export-cases.ts mobile/test/fixtures/stroke_cases.json
```

`flutter test` báo lỗi nếu hai bản cho kết quả khác nhau.

## Dữ liệu nét

`web/packages/stroke-ja/data/trial.json` lấy từ KanjiVG (CC BY-SA 3.0), `web/packages/stroke-zh/data/trial.json` lấy từ Hanzi Writer Data (Arphic Public License). Chỉ dùng để thử nghiệm cho tới khi có ý kiến pháp lý (việc 0.3 trong roadmap).
