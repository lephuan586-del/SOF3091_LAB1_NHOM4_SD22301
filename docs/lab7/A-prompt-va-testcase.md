# Phần A — Prompt 4 thành phần & Bộ test case do AI đề xuất (Giỏ hàng & Thanh toán)

- **Công cụ AI sử dụng:** Google Gemini (Antigravity)
- **Tính năng:** Thêm sản phẩm vào giỏ hàng và thanh toán (Cart + Checkout) trên `saucedemo.com`
- **Lưu ý:** Toàn bộ phần kết quả bên dưới là đầu ra nguyên văn của AI trước khi đối chiếu với hành vi thực tế của trang web.

---

## 1. Prompt đã sử dụng (đủ 4 thành phần)

```text
[VAI TRÒ]
Bạn là một kỹ sư QA/SDET có nhiều năm kinh nghiệm kiểm thử tự động với Selenium WebDriver C# và NUnit 4.

[NGỮ CẢNH FRAMEWORK & HỆ THỐNG]
Tôi đang phát triển bộ kiểm thử tự động cho trang web thương mại điện tử saucedemo.com trên nền .NET 10, Selenium 4.52 và NUnit 4.3.2.
Cấu trúc framework hiện tại:
- Core/BaseTest.cs: lớp cơ sở cho các test class, quản lý vòng đời [SetUp]/[TearDown], khởi tạo IWebDriver qua DriverFactory, đọc cấu hình từ Config/appsettings.json, tự động ghi log qua Utilities/Log.cs và chụp ảnh màn hình khi test thất bại.
- Core/DriverFactory.cs: tạo Chrome/Edge/Firefox với ImplicitWait = 0.
- Pages/BasePage.cs: lớp cơ sở cho Page Object Model (POM), cung cấp WebDriverWait (10s) và hàm Tim(By) có Explicit Wait.
- Utilities/Categories.cs: định nghĩa các hằng số [Category] (Smoke, Login, Inventory, Slow, Alerts, Demo, Example).
- Tests/: chứa các test class kế thừa BaseTest, hỗ trợ data-driven ([TestCaseSource]) và chạy song song ở cấp Fixture (ParallelScope.Fixtures).

Tính năng cần kiểm thử: Thêm sản phẩm vào giỏ hàng và thanh toán (Cart + Checkout) trên saucedemo.com theo luồng:
Đăng nhập -> Thêm sản phẩm ở trang Inventory -> Vào giỏ hàng (Cart) -> Nhấn Checkout -> Nhập thông tin giao hàng/khách hàng -> Xem trang tổng quan (Overview) -> Hoàn tất đơn hàng.

Dưới đây là file mẫu Pages/LoginPage.cs để bạn nắm phong cách đặt tên (tiếng Việt không dấu) và cấu trúc POM của dự án:

using FirstTests.Config;
using OpenQA.Selenium;

namespace FirstTests.Pages;

public class LoginPage : BasePage
{
    private static string DuongDanUrl => ConfigReader.Current.BaseUrl;

    private readonly By truongTaiKhoan = By.Id("user-name");
    private readonly By truongMatKhau = By.Id("password");
    private readonly By nutDangNhap = By.Id("login-button");
    private readonly By hopThongBaoLoi = By.CssSelector("[data-test='error']");

    public LoginPage(IWebDriver driver) : base(driver)
    {
    }

    /// <summary>
    /// Điều hướng người dùng đến trang đăng nhập saucedemo.
    /// </summary>
    public LoginPage MoTrang()
    {
        driver.Navigate().GoToUrl(DuongDanUrl);
        return this;
    }

    /// <summary>
    /// Thực hiện đăng nhập với thông tin tài khoản hợp lệ, chuyển tiếp sang trang Inventory.
    /// </summary>
    public InventoryPage DangNhap(string tk, string mk)
    {
        Tim(truongTaiKhoan).SendKeys(tk);
        Tim(truongMatKhau).SendKeys(mk);
        Tim(nutDangNhap).Click();
        return new InventoryPage(driver);
    }

    /// <summary>
    /// Thiết kế đăng nhập không thành công trả về chính LoginPage (this) vì hệ thống
    /// giữ nguyên người dùng ở trang đăng nhập và hiển thị thông báo lỗi, cho phép gọi tiếp LayThongBaoLoi().
    /// </summary>
    public LoginPage DangNhapKhongThanhCong(string tk, string mk)
    {
        Tim(truongTaiKhoan).SendKeys(tk);
        Tim(truongMatKhau).SendKeys(mk);
        Tim(nutDangNhap).Click();
        return this;
    }

    /// <summary>
    /// Kiểm tra hộp thoại thông báo lỗi có đang hiển thị hay không.
    /// </summary>
    public bool CoThongBaoLoiHienThi()
    {
        return CoHienThi(hopThongBaoLoi);
    }

    /// <summary>
    /// Lấy nội dung văn bản của thông báo lỗi khi đăng nhập thất bại.
    /// </summary>
    public string LayThongBaoLoi()
    {
        return Tim(hopThongBaoLoi).Text;
    }
}

[YÊU CẦU RÕ]
Hãy thiết kế bộ test case đầy đủ cho tính năng giỏ hàng và thanh toán (Cart + Checkout) gồm:
- Tối thiểu 5 ca thường (happy path / luồng chính)
- Tối thiểu 5 ca biên (boundary)
- Tối thiểu 4 ca lỗi/nghịch (negative)
Mỗi ca phải gắn mã định danh (TC-01, TC-02, ...).

[ĐỊNH DẠNG ĐẦU RA]
Trả về duy nhất một bảng markdown với đúng các cột sau:
Mã | Nhóm (thường/biên/lỗi) | Tiền điều kiện | Các bước | Dữ liệu | Kết quả mong đợi | Gợi ý Assert NUnit
Không giải thích dài dòng ngoài bảng.
```

---

## 2. Kết quả nguyên văn do AI trả về

| Mã | Nhóm (thường/biên/lỗi) | Tiền điều kiện | Các bước | Dữ liệu | Kết quả mong đợi | Gợi ý Assert NUnit |
|:---|:---|:---|:---|:---|:---|:---|
| TC-01 | thường | Đã đăng nhập với `standard_user` ở trang Inventory, giỏ hàng trống | 1. Nhấn `Add to cart` ở sản phẩm "Sauce Labs Backpack"<br>2. Quan sát biểu tượng giỏ hàng và mở trang Cart | Sản phẩm: `Sauce Labs Backpack` | Nút đổi thành `Remove`, badge giỏ hàng hiển thị `1`, trang Cart liệt kê đúng sản phẩm và giá `$29.99` | `Assert.That(cartBadge, Is.EqualTo("1")); Assert.That(cartItems, Does.Contain("Sauce Labs Backpack"));` |
| TC-02 | thường | Đã đăng nhập ở trang Inventory, giỏ hàng trống | 1. Thêm 2 sản phẩm khác nhau vào giỏ<br>2. Mở trang Cart | `Sauce Labs Backpack`, `Sauce Labs Bike Light` | Badge giỏ hàng hiển thị `2`, trang Cart hiển thị đủ 2 sản phẩm đúng tên và giá | `Assert.That(cartPage.LaySoLuongSanPham(), Is.EqualTo(2));` |
| TC-03 | thường | Đã có 2 sản phẩm trong giỏ hàng, đang ở trang Cart | 1. Nhấn nút `Remove` tại 1 sản phẩm<br>2. Quan sát danh sách giỏ hàng và badge | Xóa `Sauce Labs Bike Light` | Sản phẩm bị xóa biến mất khỏi giỏ, badge cập nhật còn `1`, sản phẩm còn lại vẫn giữ nguyên | `Assert.That(cartBadge, Is.EqualTo("1")); Assert.That(cartItems, Does.Not.Contain("Sauce Labs Bike Light"));` |
| TC-04 | thường | Đã có sản phẩm trong giỏ, đang ở trang Cart | 1. Nhấn nút `Continue Shopping` | Không có | Điều hướng quay lại trang Inventory, số lượng trên badge giỏ hàng vẫn được giữ nguyên | `Assert.That(driver.Url, Does.Contain("inventory.html")); Assert.That(cartBadge, Is.EqualTo("1"));` |
| TC-05 | thường | Đã có 1 sản phẩm trong giỏ (`$29.99`), đang ở trang Cart | 1. Nhấn `Checkout`<br>2. Nhập First Name, Last Name, Zip Code hợp lệ và nhấn `Continue`<br>3. Kiểm tra trang Overview và nhấn `Finish` | FirstName: `An`, LastName: `Le`, Zip: `70000` | Chuyển sang trang `checkout-step-two.html` hiển thị Item total, Tax, Total; sau khi nhấn `Finish` chuyển sang `checkout-complete.html` với thông báo `Thank you for your order!` | `Assert.That(completeHeader, Is.EqualTo("Thank you for your order!")); Assert.That(driver.Url, Does.Contain("checkout-complete.html"));` |
| TC-06 | thường | Đã hoàn tất đơn hàng ở trang Checkout Complete | 1. Nhấn nút `Back Home` | Không có | Quay về trang Inventory và badge giỏ hàng được đặt lại về trạng thái trống | `Assert.That(driver.Url, Does.Contain("inventory.html")); Assert.That(cartBadgeVisible, Is.False);` |
| TC-07 | biên | Đã đăng nhập, giỏ hàng trống (0 sản phẩm) | 1. Mở trang Cart<br>2. Nhấn nút `Checkout` | Giỏ hàng: `0` sản phẩm | Hệ thống không cho phép thanh toán giỏ rỗng, hiển thị cảnh báo hoặc vô hiệu hóa nút `Checkout` | `Assert.That(driver.Url, Does.Not.Contain("checkout-step-one.html"));` |
| TC-08 | biên | Đã có sản phẩm trong giỏ, đang ở trang Cart | 1. Nhấn chọn ô số lượng (Quantity) của sản phẩm<br>2. Đổi số lượng thành `0` hoặc `99` | Quantity: `0` / `99` | Khi nhập `0` hệ thống xóa hoặc báo lỗi; khi nhập `99` tổng tiền tự động nhân theo số lượng mới | `Assert.That(itemTotal, Is.EqualTo(expectedTotal));` |
| TC-09 | biên | Đang ở trang Checkout Step One (`checkout-step-one.html`) | 1. Nhập chỉ khoảng trắng vào các trường bắt buộc<br>2. Nhấn `Continue` | FirstName: `"   "`, LastName: `"   "`, Zip: `"   "` | Hệ thống trim khoảng trắng, coi như bỏ trống và báo lỗi bắt buộc nhập | `Assert.That(errorText, Does.Contain("is required"));` |
| TC-10 | biên | Đang ở trang Checkout Step One | 1. Nhập chuỗi rất dài (255 ký tự) vào First Name, Last Name, Postal Code<br>2. Nhấn `Continue` | Chuỗi 255 ký tự `'a'` | Hệ thống giới hạn độ dài tối đa hoặc báo lỗi vượt quá ký tự cho phép | `Assert.That(firstNameValue.Length, Is.LessThanOrEqualTo(50));` |
| TC-11 | biên | Đang ở trang Inventory, giỏ hàng trống | 1. Thêm toàn bộ tất cả sản phẩm hiện có trên trang vào giỏ<br>2. Mở trang Cart | Tất cả 6 sản phẩm | Badge hiển thị `6`, trang Cart liệt kê đủ 6 sản phẩm và trang Overview tính tổng tiền chính xác | `Assert.That(cartBadge, Is.EqualTo("6")); Assert.That(cartItems.Count, Is.EqualTo(6));` |
| TC-12 | lỗi | Đang ở trang Checkout Step One | 1. Để trống First Name, nhập đủ Last Name và Postal Code<br>2. Nhấn `Continue` | FirstName: `""`, LastName: `Le`, Zip: `70000` | Ở lại trang Checkout Step One và hiển thị thông báo lỗi `Error: First Name is required` | `Assert.That(errorText, Is.EqualTo("Error: First Name is required"));` |
| TC-13 | lỗi | Đang ở trang Checkout Step One | 1. Nhập First Name, để trống Last Name, nhập Postal Code<br>2. Nhấn `Continue` | FirstName: `An`, LastName: `""`, Zip: `70000` | Ở lại trang Checkout Step One và hiển thị thông báo lỗi `Error: Last Name is required` | `Assert.That(errorText, Is.EqualTo("Error: Last Name is required"));` |
| TC-14 | lỗi | Đang ở trang Checkout Step One | 1. Nhập First Name và Last Name, để trống Postal Code<br>2. Nhấn `Continue` | FirstName: `An`, LastName: `Le`, Zip: `""` | Ở lại trang Checkout Step One và hiển thị thông báo lỗi `Error: Postal Code is required` | `Assert.That(errorText, Is.EqualTo("Error: Postal Code is required"));` |
| TC-15 | lỗi | Đang ở trang Checkout (Step One hoặc Overview) | 1. Nhập mã giảm giá (Promo/Coupon code) không hợp lệ hoặc số thẻ thanh toán sai định dạng<br>2. Xác nhận áp dụng | Coupon: `INVALID123` | Hệ thống hiển thị thông báo mã giảm giá không hợp lệ hoặc thông tin thanh toán sai, không cho hoàn tất đơn | `Assert.That(errorBanner, Is.True);` |
