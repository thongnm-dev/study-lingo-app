# Module của backend

Mỗi thư mục là một module: `identity`, `content`, `learning`, `lang-en`, `lang-ja`, `lang-zh`, `exam`, `gamification`, `notification`.

- Module khác chỉ được nhập từ `index.ts`.
- Chiều phụ thuộc nằm trong `tools/check-boundaries.mjs` và được kiểm tra ở mỗi lần CI chạy.
- Module ngôn ngữ không gọi lẫn nhau. `gamification` và `notification` chỉ nhận sự kiện.
