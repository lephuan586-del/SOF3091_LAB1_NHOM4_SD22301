[![Tests](https://github.com/lephuan586-del/SOF3091_LAB1_NHOM4_SD22301/actions/workflows/tests.yml/badge.svg?branch=main)](https://github.com/lephuan586-del/SOF3091_LAB1_NHOM4_SD22301/actions/workflows/tests.yml)

# Kiểm thử tự động SauceDemo (Selenium C# / NUnit)

Bộ kiểm thử tự động UI theo mô hình Page Object Model (POM) viết bằng C# (.NET 10), Selenium WebDriver và NUnit 4 cho hệ thống thương mại điện tử mẫu `saucedemo.com` (kèm một số ca thực hành Wait/Alert/iFrame trên `the-internet.herokuapp.com` và `example.com`).

---

## Tổng quan trong 30 giây

- **Đối tượng kiểm thử:** Luồng nghiệp vụ chính trên `saucedemo.com` (đăng nhập, danh sách sản phẩm & sắp xếp, giỏ hàng, thanh toán, menu/đăng xuất) và các ca thực hành Wait/Alert/iFrame.
- **Công nghệ:** .NET 10, Selenium WebDriver 4.52.0, NUnit 4.3.2, GitHub Actions CI.
- **Quy mô bộ test:** 27 ca thực thi (trong đó 14 ca sinh từ dữ liệu: 11 ca từ `Data/users.json` và 3 ca `[TestCase]` thiếu thông tin thanh toán).
- **Thực thi:** Hỗ trợ chạy song song cấp Fixture (`ParallelScope.Fixtures`, `LevelOfParallelism(4)`), không dùng `sleep` cố định.
- **CI/CD:** Tự động build và chạy toàn bộ 27 ca headless trên `ubuntu-latest` mỗi khi `push` hoặc mở `pull_request` vào `main`.

**3 lệnh chạy nhanh:**

```powershell
dotnet restore FirstTest.slnx
dotnet build FirstTest.slnx --no-restore
dotnet test FirstTest.slnx --no-build --logger "console;verbosity=normal"
```

---

## Công nghệ sử dụng

Phiên bản thực tế khai báo trong [FirstTest.csproj](FirstTest/FirstTest.csproj):

| Thành phần | Công nghệ / Gói | Phiên bản |
|:---|:---|:---|
| Nền tảng | .NET (`net10.0`) | 10.0 |
| Tự động hóa trình duyệt | `Selenium.WebDriver`, `Selenium.Support` | 4.52.0 |
| Framework kiểm thử | `NUnit` | 4.3.2 |
| Trình chạy & Adapter | `Microsoft.NET.Test.Sdk` / `NUnit3TestAdapter` | 17.14.0 / 5.0.0 |
| Đọc cấu hình JSON | `Microsoft.Extensions.Configuration.Json`, `.Binder` | 11.0.0 |
| CI/CD | GitHub Actions (`ubuntu-latest`, Chrome headless) | - |

---

## Cấu trúc thư mục

```text
SOF3091_LAB1_NHOM4_SD22301/
├── .github/workflows/tests.yml   # Workflow GitHub Actions chạy test tự động
├── FirstTest/
│   ├── Config/                   # Cấu hình URL, trình duyệt, headless, timeout (appsettings.json, ConfigReader)
│   ├── Core/                     # Vòng đời test và khởi tạo driver (BaseTest, DriverFactory, ParallelSettings)
│   ├── Data/                     # Dữ liệu kiểm thử JSON (users.json, UserTestData)
│   ├── Pages/                    # Page Object Model kế thừa BasePage (LoginPage, InventoryPage, CartPage, CheckoutPage...)
│   ├── Tests/                    # Các lớp kiểm thử kế thừa BaseTest (LoginTests, CartTests, CheckoutTests, SortTests...)
│   └── Utilities/                # Hằng số Category, ghi log (Log.cs), chụp ảnh lỗi (ScreenshotHelper.cs)
├── docs/                         # Tài liệu Lab 1–7, thẩm định AI, kết quả ổn định, hồ sơ dự án
├── logs/                         # Nhật ký chạy mẫu
├── reports/                      # Kết quả .trx và báo cáo HTML (ketqua.html)
├── screenshots/                  # Ảnh minh họa cho README
├── tools/                        # Script tiện ích (tạo file Word từ README)
├── FirstTest.slnx                # Solution .NET
├── run-report.ps1                # Script chạy test và xuất báo cáo HTML bằng trxlog2html
└── sequential.runsettings        # Cấu hình chạy tuần tự khi cần gỡ lỗi
```

---

## Yêu cầu môi trường & Cách chạy

### Yêu cầu
- [.NET 10 SDK](https://dotnet.microsoft.com/download/dotnet/10.0)
- Trình duyệt Chrome (hoặc Edge/Firefox) đã cài đặt trên máy; Selenium Manager tự quản lý WebDriver tương ứng.
- (Tùy chọn để xuất báo cáo HTML) Công cụ toàn cục `trxlog2html`: `dotnet tool install -g trxlog2html`.

### Các lệnh thường dùng (Windows PowerShell)

1. **Clone, khôi phục gói và chạy toàn bộ bộ test:**
   ```powershell
   git clone https://github.com/lephuan586-del/SOF3091_LAB1_NHOM4_SD22301.git
   cd SOF3091_LAB1_NHOM4_SD22301
   dotnet restore FirstTest.slnx
   dotnet build FirstTest.slnx --no-restore
   dotnet test FirstTest.slnx --no-build
   ```

2. **Đổi trình duyệt / chế độ Headless / timeout:**
   Chỉnh trong `FirstTest/Config/appsettings.json`:
   ```json
   {
     "Browser": "chrome",
     "Headless": true,
     "TimeoutSeconds": 10
   }
   ```
   Giá trị `Browser` hợp lệ: `chrome`, `firefox`, `edge`.

3. **Thêm dữ liệu kiểm thử đăng nhập:**
   Thêm phần tử JSON vào `FirstTest/Data/users.json` với 4 trường: `Username`, `Password`, `ThanhCong` (`true`/`false`), `GhiChu`.

4. **Chạy lọc theo `[Category]`:**
   ```powershell
   dotnet test FirstTest.slnx --no-build --filter "TestCategory=Smoke"
   dotnet test FirstTest.slnx --no-build --filter "TestCategory=Checkout"
   dotnet test FirstTest.slnx --no-build --filter "TestCategory=Login"
   ```

5. **Chạy song song vs Chạy tuần tự:**
   - Mặc định chạy song song cấp Fixture (`ParallelScope.Fixtures`, `LevelOfParallelism(4)` trong `FirstTest/Core/ParallelSettings.cs`).
   - Chạy tuần tự bằng file cấu hình đi kèm:
     ```powershell
     dotnet test FirstTest.slnx --no-build --settings sequential.runsettings
     ```

6. **Xem log và sinh báo cáo HTML:**
   - Log chạy chi tiết in trực tiếp ra console theo định dạng `[INFO]` / `[ERROR]` với mã luồng `[Txx]` và `SessionId`. Mẫu log được lưu trong `logs/nhat-ky-lab6.txt`.
   - Sinh file `.trx` và chuyển sang HTML (`reports/ketqua.html`):
     ```powershell
     dotnet test FirstTest.slnx --no-build --logger "trx;LogFileName=ketqua.trx"
     $env:DOTNET_ROLL_FORWARD = "Major"
     trxlog2html -i FirstTest\TestResults\ketqua.trx -o reports\ketqua.html
     ```
     Hoặc chạy sẵn script `./run-report.ps1`.

---

## Bộ ca kiểm thử (27 ca thực thi)

| Nhóm chức năng | Lớp kiểm thử | Số ca | Mô tả ngắn |
|:---|:---|---:|:---|
| Đăng nhập (Data-driven) | `LoginTests` | 11 | Đọc từ `Data/users.json`: tài khoản hợp lệ (`standard_user`, `problem_user`, `visual_user`), bị khóa (`locked_out_user`), sai mật khẩu, rỗng, khoảng trắng, chuỗi ký tự đặc biệt |
| Sản phẩm & Sắp xếp | `LoginTests`, `SortTests` | 2 | Kiểm tra danh sách 6 sản phẩm (tên, giá `$`) và sắp xếp giá tăng dần (`lohi`) |
| Giỏ hàng | `CartTests` | 3 | Thêm 1 sản phẩm, thêm nhiều sản phẩm, xóa sản phẩm và kiểm tra badge + danh sách giỏ |
| Thanh toán (Checkout) | `CheckoutTests` | 4 | Hoàn tất đơn hàng hợp lệ (Subtotal, Tax, Total, Back Home) và 3 ca `[TestCase]` kiểm tra lỗi thiếu First Name / Last Name / Postal Code |
| Menu & Đăng xuất | `MenuTests` | 1 | Mở menu điều hướng, nhấn Logout và xác nhận quay về trang đăng nhập |
| Thực hành Wait / Alert / iFrame | `WaitTests`, `AlertIframeTests`, `UnitTest1` | 6 | Explicit Wait (`PartA_CoWait_Pass`), JS Alert/Confirm/Prompt, TinyMCE iFrame, tiêu đề `example.com` |
| **Tổng cộng** | | **27** | **Trong đó 14 ca sinh từ dữ liệu** |

---

## Logging, Báo cáo & CI

- **Logging & Chụp ảnh lỗi:** `BaseTest` ghi log bắt đầu/kết thúc từng ca; khi test thất bại, `ScreenshotHelper` tự động chụp màn hình vào `TestResults/Screenshots/`.
- **Kiểm chứng độ ổn định:** Kết quả 3 lần chạy song song liên tiếp xem tại [docs/on-dinh-3-lan-chay.md](docs/on-dinh-3-lan-chay.md).
- **GitHub Actions CI:** Workflow [.github/workflows/tests.yml](.github/workflows/tests.yml) tự động restore, build (`Release`) và chạy toàn bộ 27 ca trên `ubuntu-latest`, tải lên artifact `ketqua/` và `TestResults/`. Bằng chứng chu trình CI đỏ → xanh được ghi tại [docs/ci-chung-minh.md](docs/ci-chung-minh.md).

---

## Quy trình Git

- Không commit trực tiếp lên `main`; mọi thay đổi thực hiện qua nhánh tính năng theo việc (`ci/...`, `test/...`, `docs/...`) và Pull Request.
- Commit theo chuẩn Conventional Commits, tiếng Việt không dấu (`feat:`, `fix:`, `test:`, `refactor:`, `docs:`, `ci:`).
- Chỉ merge PR khi trạng thái CI trên GitHub Actions xanh.

---

## Sử dụng AI có kiểm chứng

Dự án có sử dụng công cụ AI (Google Gemini / Antigravity) để hỗ trợ sinh dữ liệu mẫu, đề xuất bộ test case giỏ hàng/thanh toán và khung mã Page Object; toàn bộ đầu ra của AI đều được kiểm chứng thực tế trên DOM của `saucedemo.com` và checklist kỹ thuật.
Xem chi tiết tại [docs/AI-tham-dinh.md](docs/AI-tham-dinh.md) và thư mục [docs/lab7/](docs/lab7/).

---

## Tài liệu & Xuất bản Word

- Tài liệu tổng hợp các Lab 1–7 được lưu tại [docs/README-Lab1-7.md](docs/README-Lab1-7.md).
- Phiên bản Word của tài liệu này nằm tại [docs/README-DuAn-Capstone.docx](docs/README-DuAn-Capstone.docx). Để tái sinh file Word sau khi cập nhật `README.md` hoặc thêm ảnh vào `screenshots/`:
  ```powershell
  powershell -ExecutionPolicy Bypass -File .\tools\readme-to-docx.ps1
  ```

---

## Ảnh minh họa

| Minh họa | Đường dẫn |
|:---|:---|
| Báo cáo HTML kết quả chạy bộ kiểm thử (`reports/ketqua.html`) | `screenshots/bao-cao-test.png` |
| Lần chạy GitHub Actions CI xanh trên nhánh `main` | `screenshots/workflow-xanh.png` |
| Lần chạy GitHub Actions CI đỏ khi cố ý làm sai 1 ca kiểm thử | `screenshots/workflow-do.png` |
| Pull Request minh chứng thay đổi và nút Merge trên GitHub | `screenshots/pull-request.png` |
| Trang GitHub Profile cá nhân sau khi hoàn thiện | `screenshots/github-profile.png` |

![Báo cáo kết quả kiểm thử](screenshots/bao-cao-test.png)
![Workflow CI xanh](screenshots/workflow-xanh.png)
![Workflow CI đỏ](screenshots/workflow-do.png)
![Pull Request trên GitHub](screenshots/pull-request.png)
![GitHub Profile](screenshots/github-profile.png)

---

## Lưu ý bảo mật

- Các tài khoản như `standard_user` / `secret_sauce` là **tài khoản demo công khai** do `saucedemo.com` cung cấp cho mục đích học tập và kiểm thử, không phải thông tin xác thực thật.
- Repo không chứa mật khẩu cá nhân, token, khóa API hay chuỗi kết nối bí mật nào (xem kết quả rà soát tại [docs/ra-soat-bi-mat.md](docs/ra-soat-bi-mat.md)).
