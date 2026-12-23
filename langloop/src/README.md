# Mã nguồn LangLoop

Khung dự án của Giai đoạn 0. Chưa có tính năng cho người học. App iOS và Android nằm ở [`mobile/`](../../mobile), viết bằng Flutter.

## Chạy trên máy cá nhân

Cần Go 1.27, Node.js 22 trở lên, pnpm và Docker. Backend viết bằng Go, Web viết bằng TypeScript. App cần thêm Flutter 3.47.

```bash
pnpm install
docker compose up -d
pnpm migrate
make -C apps/api run                 # http://localhost:4000/health/ready
pnpm --filter @langloop/web dev      # http://localhost:3000
(cd ../../mobile && flutter run)      # app trên máy thật hoặc máy ảo
```

## Kiểm tra

| Lệnh | Việc |
|---|---|
| `pnpm typecheck` | Kiểm tra kiểu |
| `pnpm test` | Kiểm thử phần TypeScript |
| `make -C apps/api test lint` | Kiểm thử và soát lỗi backend Go. Đặt `TEST_DATABASE_URL` để chạy thêm phần cần PostgreSQL |
| `pnpm boundaries` | Chặn gói TypeScript nhập sai chiều |
| `pnpm build` | Dựng Web |
| `flutter analyze`, `flutter test` | Soát lỗi và kiểm thử app, chạy trong `mobile/` |
| `pnpm trial 2 1` | Đo bộ chấm nét: hạt giống 2, mức viết ẩu 1 |
| `pnpm lab` | Gói trang thử viết tay vào `tools/stroke-lab/dist/` |

## Môi trường

`APP_ENV` là `local`, `staging` hoặc `production`. Ngoài máy cá nhân, API dừng ngay nếu thiếu `DATABASE_URL`.

## Hai bản bộ chấm nét

Web chấm bằng TypeScript (`packages/stroke-*`), app chấm bằng Dart (`mobile/lib/core/stroke` và `chinese_stroke_scorer.dart`, `japanese_stroke_scorer.dart`). Khi sửa thuật toán hay ngưỡng, sửa cả hai bên rồi xuất lại ca kiểm thử chung:

```bash
node tools/stroke-trial/export-cases.ts ../../mobile/test/fixtures/stroke_cases.json
```

`flutter test` báo lỗi nếu hai bản cho kết quả khác nhau.

## Dữ liệu nét

`packages/stroke-ja/data/trial.json` lấy từ KanjiVG (CC BY-SA 3.0), `packages/stroke-zh/data/trial.json` lấy từ Hanzi Writer Data (Arphic Public License). Chỉ dùng để thử nghiệm cho tới khi có ý kiến pháp lý (việc 0.3 trong roadmap).
