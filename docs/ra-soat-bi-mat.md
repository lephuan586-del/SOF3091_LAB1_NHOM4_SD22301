# Kết quả rà soát bí mật (Secret Scan)

- **Ngày thực hiện:** 2026-11-30
- **Phạm vi kiểm tra:** Toàn bộ cây làm việc hiện tại và toàn bộ lịch sử commit Git (`git log --all`).
- **Mẫu kiểm tra:** `ghp_`, `github_pat_`, `AKIA`, `PRIVATE KEY`, `password`, `passwd`, `secret`, `token`, `api_key`/`apikey`, các tệp `.env`, `.pfx`, `.pem`.

## Kết quả phân loại

| Loại phát hiện | Vị trí | Phân loại | Xử lý |
|:---|:---|:---|:---|
| `ghp_`, `github_pat_`, `AKIA`, `PRIVATE KEY`, `.env`, `.pfx`, `.pem` | Toàn bộ cây làm việc & `git log --all` | Không có kết quả | An toàn |
| Chuỗi `"secret_sauce"` | `FirstTest/Data/users.json`, `FirstTest/Tests/*.cs` | Tài khoản demo công khai của `saucedemo.com` | Chấp nhận, đã ghi chú rõ trong `README.md` |
| Định danh kỹ thuật (`By.Id("password")`, `user.Password`, `profile.password_manager_enabled`) | `FirstTest/Pages/LoginPage.cs`, `FirstTest/Tests/LoginTests.cs`, `FirstTest/Core/DriverFactory.cs`, `.gitignore` | Mã nguồn/cấu hình thông thường, không phải bí mật | An toàn |

**Kết luận:** Không phát hiện mật khẩu cá nhân, token, khóa API hay chứng chỉ bí mật nào trong cây làm việc hoặc lịch sử commit.
