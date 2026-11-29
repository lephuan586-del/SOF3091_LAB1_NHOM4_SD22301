# Phần C — Prompt & Code thô do AI sinh (`CartPage` + 1 Test Case TC-01)

- **Công cụ AI sử dụng:** Google Gemini (Antigravity)
- **Ca kiểm thử được chọn:** `TC-01` — Thêm sản phẩm `"Sauce Labs Backpack"` vào giỏ hàng ở trang Inventory, kiểm tra badge giỏ hàng hiển thị `"1"` và mở trang Cart kiểm tra giỏ chứa đúng `"Sauce Labs Backpack"` với giá `"$29.99"`.
- **Lưu ý:** Toàn bộ code bên dưới là bản nháp nguyên văn AI sinh ra trước khi kiểm tra và thẩm định vào repo.

---

## 1. Prompt đã sử dụng (đủ 4 thành phần)

```text
[VAI TRÒ]
Bạn là kỹ sư tự động hóa kiểm thử (SDET) thành thạo Selenium WebDriver C#, NUnit 4 và mô hình Page Object Model (POM).

[NGỮ CẢNH FRAMEWORK]
Dự án kiểm thử tự động cho saucedemo.com dùng .NET 10, Selenium 4.52, NUnit 4.3.2 với cấu trúc:
- FirstTest/Core/BaseTest.cs: quản lý vòng đời [SetUp]/[TearDown], khởi tạo Driver, ghi log và chụp ảnh khi lỗi.
- FirstTest/Pages/BasePage.cs và FirstTest/Pages/*.cs (namespace FirstTests.Pages).
- FirstTest/Tests/*.cs (namespace FirstTests.Tests), kế thừa BaseTest, chạy song song ParallelScope.Fixtures.
- FirstTest/Utilities/Categories.cs (namespace FirstTests.Utilities).

File mẫu 1 — Pages/BasePage.cs:
using FirstTests.Config;
using OpenQA.Selenium;
using OpenQA.Selenium.Support.UI;

namespace FirstTests.Pages;

public abstract class BasePage
{
    protected readonly IWebDriver driver;
    protected readonly WebDriverWait wait;

    protected BasePage(IWebDriver driver)
    {
        this.driver = driver;
        int timeoutSeconds = ConfigReader.Current.TimeoutSeconds > 0 ? ConfigReader.Current.TimeoutSeconds : 10;
        this.wait = new WebDriverWait(driver, TimeSpan.FromSeconds(timeoutSeconds));
    }

    /// <summary>
    /// Tìm một phần tử có kèm Explicit Wait (chờ hiển thị và tương tác được).
    /// </summary>
    protected IWebElement Tim(By locator)
    {
        return wait.Until(d => d.FindElement(locator));
    }

    /// <summary>
    /// Tìm tất cả các phần tử khớp locator có kèm Explicit Wait (chờ ít nhất 1 phần tử xuất hiện).
    /// </summary>
    protected IReadOnlyCollection<IWebElement> TimTatCa(By locator)
    {
        return wait.Until(d =>
        {
            var elements = d.FindElements(locator);
            return elements.Count > 0 ? elements : null;
        })!;
    }

    /// <summary>
    /// Kiểm tra phần tử có hiển thị trên trang hay không.
    /// </summary>
    protected bool CoHienThi(By locator)
    {
        try
        {
            return Tim(locator).Displayed;
        }
        catch (WebDriverException)
        {
            return false;
        }
    }

    /// <summary>
    /// Tìm phần tử trực tiếp không qua cơ chế chờ (Explicit Wait), chỉ dùng cho bài test minh hoạ lỗi rớt.
    /// </summary>
    protected IWebElement TimKhongCho(By locator)
    {
        return driver.FindElement(locator);
    }
}

File mẫu 2 — Pages/LoginPage.cs:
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
Hãy viết:
1. Một Page Object mới: Pages/CartPage.cs đại diện trang giỏ hàng trên saucedemo.com.
2. Một file test (hoặc 1 test method) trong Tests/CartTests.cs cho ca kiểm thử TC-01:
   - Đăng nhập standard_user / secret_sauce.
   - Thêm sản phẩm "Sauce Labs Backpack" vào giỏ hàng.
   - Kiểm tra badge giỏ hàng hiển thị "1".
   - Mở trang Cart và kiểm tra giỏ chứa đúng 1 sản phẩm là "Sauce Labs Backpack" với giá "$29.99".

QUY ƯỚC BẮT BUỘC:
- Kế thừa BasePage (cho Page Object) và BaseTest (cho class Test).
- Mọi thao tác tìm phần tử đều dùng Tim() / TimTatCa() có chờ của BasePage.
- Tất cả locator phải khai báo là private readonly By.
- Tái sử dụng Page Object đã có (LoginPage, InventoryPage).
- KHÔNG tự tạo ChromeDriver/IWebDriver, KHÔNG dùng sleep co dinh, KHÔNG viết cứng URL, KHÔNG viết [SetUp]/[TearDown] trong test.
- Test có gắn [Category] và đặt tên theo phong cách tiếng Việt không dấu / giống test hiện có.
- Các hàm kiểm tra CÓ/KHÔNG (như DaHienThi) không được ném exception khi phần tử không tồn tại.

[ĐỊNH DẠNG ĐẦU RA]
Chỉ trả về code C# của CartPage.cs và CartTests.cs trong các code block, kèm 3–5 dòng giải thích ngắn gọn bên dưới.
```

---

## 2. Kết quả nguyên văn do AI trả về

```csharp
// Pages/CartPage.cs
using OpenQA.Selenium;

namespace FirstTests.Pages;

public class CartPage : BasePage
{
    private readonly By tieuDeTrang = By.CssSelector("[data-test='title']");
    private readonly By danhSachItemTrongGio = By.CssSelector("[data-test='inventory-item']");
    private readonly By tenItemTrongGio = By.CssSelector("[data-test='inventory-item-name']");
    private readonly By giaItemTrongGio = By.CssSelector("[data-test='inventory-item-price']");
    private readonly By nutTiepTucMuaSam = By.Id("continue-shopping");
    private readonly By nutThanhToan = By.Id("checkout");

    public CartPage(IWebDriver driver) : base(driver)
    {
    }

    public bool DaHienThi()
    {
        return driver.Url.Contains("cart.html") && CoHienThi(tieuDeTrang);
    }

    public int LaySoLuongSanPham()
    {
        return driver.FindElements(danhSachItemTrongGio).Count;
    }

    public List<string> LayDanhSachTenSanPham()
    {
        return TimTatCa(tenItemTrongGio).Select(el => el.Text).ToList();
    }

    public List<string> LayDanhSachGiaSanPham()
    {
        return TimTatCa(giaItemTrongGio).Select(el => el.Text).ToList();
    }

    public InventoryPage TiepTucMuaSam()
    {
        Tim(nutTiepTucMuaSam).Click();
        return new InventoryPage(driver);
    }
}
```

```csharp
// Tests/CartTests.cs
using FirstTests.Core;
using FirstTests.Pages;
using FirstTests.Utilities;
using NUnit.Framework;

namespace FirstTests.Tests;

[TestFixture]
[Category(Categories.Inventory)]
public class CartTests : BaseTest
{
    [Test]
    [Category(Categories.Smoke)]
    public void ThemSanPhamVaoGio_SauceLabsBackpack_HienThiDungTrongGioHang()
    {
        var inventoryPage = new LoginPage(Driver)
            .MoTrang()
            .DangNhap("standard_user", "secret_sauce");

        inventoryPage.ThemSanPhamVaoGio("sauce-labs-backpack");
        Assert.That(inventoryPage.LaySoLuongBadgeGioHang(), Is.EqualTo("1"),
            "Badge giỏ hàng phải hiển thị số lượng là 1.");

        var cartPage = inventoryPage.MoGioHang();
        Assert.That(cartPage.DaHienThi(), Is.True, "Trang giỏ hàng phải được hiển thị.");
        Assert.That(cartPage.LaySoLuongSanPham(), Is.EqualTo(1), "Giỏ hàng phải có đúng 1 sản phẩm.");
        Assert.That(cartPage.LayDanhSachTenSanPham(), Does.Contain("Sauce Labs Backpack"),
            "Giỏ hàng phải chứa sản phẩm 'Sauce Labs Backpack'.");
        Assert.That(cartPage.LayDanhSachGiaSanPham(), Does.Contain("$29.99"),
            "Giá sản phẩm trong giỏ phải là '$29.99'.");
    }
}
```

**Giải thích ngắn gọn:**
- `CartPage` kế thừa `BasePage`, toàn bộ locator đặt `private readonly By` và tương tác qua `Tim()` / `TimTatCa()` / `CoHienThi()`, không ném ngoại lệ ở `DaHienThi()`.
- `CartTests` kế thừa `BaseTest`, tái sử dụng `LoginPage` và `InventoryPage`, không tự tạo driver, không viết cứng URL hay `sleep co dinh`.
- Lưu ý: `CartTests` giả định `InventoryPage` đã có sẵn các hàm `ThemSanPhamVaoGio(string slug)`, `LaySoLuongBadgeGioHang()` và `MoGioHang()`. Nếu `InventoryPage` chưa có, cần bổ sung tối thiểu 3 hàm này.
