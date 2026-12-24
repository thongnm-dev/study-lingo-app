package service

const verifyBody = `Chào bạn,

Mã xác minh LangLoop của bạn là: %s

Mã dùng được trong 15 phút. Đừng gửi mã này cho ai.
Nếu bạn không đăng ký LangLoop, hãy bỏ qua thư này.
`

const existingAccountBody = `Chào bạn,

Có người vừa đăng ký LangLoop bằng email này, nhưng bạn đã có tài khoản rồi.
Hãy mở LangLoop và chọn Đăng nhập. Nếu quên mật khẩu, chọn Quên mật khẩu.

Nếu không phải bạn, hãy bỏ qua thư này. Tài khoản của bạn không thay đổi.
`

const resetBody = `Chào bạn,

Mã đặt lại mật khẩu LangLoop của bạn là: %s

Mã dùng được trong 15 phút. Đừng gửi mã này cho ai.
Nếu bạn không yêu cầu, hãy bỏ qua thư này. Mật khẩu của bạn không thay đổi.
`
