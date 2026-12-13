# Quy trình Git của Todart

- Mặc định làm việc trên `master`. Khi hoàn thành một yêu cầu có thay đổi file, tự kiểm tra diff, stage đúng các file thuộc yêu cầu, commit và push lên `origin/master` mà không cần chờ người dùng nhắc.
- Không đưa thay đổi ngoài phạm vi, file `.env` thật, khóa bí mật hay sản phẩm build vào commit. Chỉ lưu giá trị mẫu trong `.env.example`.
- Không tự tạo nhánh, mở PR hoặc force push. Nếu người dùng chỉ định quy trình khác cho một yêu cầu, làm theo chỉ định đó.
- Xác nhận kết quả push và báo mã commit. Nếu push thất bại, báo rõ nguyên nhân và trạng thái commit local.
