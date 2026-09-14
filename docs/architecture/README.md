# Architecture — Study Lingo

Tài liệu kiến trúc cho ứng dụng học **tiếng Anh và tiếng Nhật** Study Lingo.

## Nội dung

| Tài liệu | Mô tả |
|---|---|
| [Tổng quan](./overview.md) | Big picture: stack, nguyên tắc, sơ đồ phụ thuộc tổng. |
| [Tính năng (feature map)](./feature-map.md) | Tóm tắt từng feature, cách chúng kết nối qua singleton. |
| [Đa ngôn ngữ (i18n)](./localization.md) | App chrome (ARB) vs học liệu (data layer), `LocaleCubit`. |
| [Testing](./testing.md) | Mock use case, GetIt test helper, GoRouter test helper. |
| [Database schema](./database-schema.md) | Lược đồ database đề xuất khi chuyển sang SQL thật. |

## Tech Decisions

| Module | Tài liệu |
|---|---|
| Mobile (Flutter) | [mobile-tech-decisions.md](./mobile-tech-decisions.md) |
| Backend (Go) | [backend-tech-decisions.md](./backend-tech-decisions.md) |

## Quy ước tài liệu

- Đường dẫn code dùng `mobile/lib/...` (Flutter) hoặc `golang-services/...` (Go) tính từ project root.
- Tham chiếu file kèm số dòng theo dạng `path/to/file.dart:LINE` khi cần chỉ chính xác.
- Sơ đồ Mermaid để có thể render trực tiếp trên GitHub.
