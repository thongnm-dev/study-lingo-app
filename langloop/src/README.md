# Mã nguồn LangLoop

Khung dự án của Giai đoạn 0. Chưa có tính năng cho người học.

## Chạy trên máy cá nhân

Cần Go 1.27, Node.js 22 trở lên, pnpm và Docker. Backend viết bằng Go, Web và app viết bằng TypeScript.

```bash
pnpm install
docker compose up -d
pnpm migrate
make -C apps/api run                 # http://localhost:4000/health/ready
pnpm --filter @langloop/web dev      # http://localhost:3000
pnpm --filter @langloop/mobile start # quét mã bằng Expo Go hoặc bản phát triển
```

## Kiểm tra

| Lệnh | Việc |
|---|---|
| `pnpm typecheck` | Kiểm tra kiểu |
| `pnpm test` | Kiểm thử phần TypeScript |
| `make -C apps/api test lint` | Kiểm thử và soát lỗi backend Go. Đặt `TEST_DATABASE_URL` để chạy thêm phần cần PostgreSQL |
| `pnpm boundaries` | Chặn gói TypeScript nhập sai chiều |
| `pnpm build` | Dựng Web, gói app iOS và Android |
| `pnpm trial 2 1` | Đo bộ chấm nét: hạt giống 2, mức viết ẩu 1 |
| `pnpm lab` | Gói trang thử viết tay vào `tools/stroke-lab/dist/` |

## Môi trường

`APP_ENV` là `local`, `staging` hoặc `production`. Ngoài máy cá nhân, API dừng ngay nếu thiếu `DATABASE_URL`.

## Dữ liệu nét

`packages/stroke-ja/data/trial.json` lấy từ KanjiVG (CC BY-SA 3.0), `packages/stroke-zh/data/trial.json` lấy từ Hanzi Writer Data (Arphic Public License). Chỉ dùng để thử nghiệm cho tới khi có ý kiến pháp lý (việc 0.3 trong roadmap).
