# Module của backend

Mỗi thư mục là một module: `identity`, `content`, `learning`, `langen`, `langja`, `langzh`, `exam`, `gamification`, `notification`.

Trong mỗi module dùng các lớp theo quy ước Go của kho: `transport` gọi `service`, `service` gọi `repository`, và `domain` không phụ thuộc gì.

- Module khác chỉ được nhập gói gốc, ví dụ `internal/modules/learning`.
- Module ngôn ngữ không gọi lẫn nhau. `gamification` và `notification` chỉ nhận sự kiện.
- `boundaries_test.go` chặn việc nhập sai chiều ở mỗi lần chạy kiểm thử.
