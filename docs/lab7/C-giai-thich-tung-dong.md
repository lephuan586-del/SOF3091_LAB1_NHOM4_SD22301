# Giải thích từng dòng code giữ lại — Phần C (`CartPage.cs` & `CartTests.cs`)

Tài liệu này giải thích chi tiết từng khối/dòng code được giữ lại sau khi thẩm định để sinh viên nắm rõ tác dụng và lý do tồn tại của từng thành phần.

---

## 1. `FirstTest/Pages/CartPage.cs`

```csharp
using OpenQA.Selenium;
using OpenQA.Selenium.Support.UI;
```
- **Tác dụng:** Khai báo 2 thư viện của Selenium: `OpenQA.Selenium` cung cấp `IWebDriver`, `By`, `IWebElement`, `WebDriverTimeoutException`; `OpenQA.Selenium.Support.UI` cung cấp `WebDriverWait`.
- **Nếu bỏ đi:** Trình biên dịch báo lỗi không tìm thấy kiểu `By`, `IWebDriver`, `WebDriverWait`.

```csharp
namespace FirstTests.Pages;

public class CartPage : BasePage
```
- **Tác dụng:** Đặt lớp vào namespace chuẩn `FirstTests.Pages` và kế thừa `BasePage` để dùng chung `driver`, `wait`, `Tim()`, `TimTatCa()`, `CoHienThi()`.
- **Nếu bỏ kế thừa `BasePage`:** Phải tự khởi tạo `driver` và `WebDriverWait` thủ công, trùng lặp code và vi phạm quy ước POM của framework.

```csharp
    private readonly By tieuDeTrang = By.CssSelector("[data-test='title']");
    private readonly By danhSachItemTrongGio = By.CssSelector("[data-test='inventory-item']");
    private readonly By tenItemTrongGio = By.CssSelector("[data-test='inventory-item-name']");
    private readonly By giaItemTrongGio = By.CssSelector("[data-test='inventory-item-price']");
```
- **Tác dụng:** Lưu trữ các bộ định vị (`By`) dưới dạng `private readonly` để đóng gói hoàn toàn chi tiết DOM bên trong `CartPage`, dùng thuộc tính `data-test` bền vững hơn class CSS.
- **Nếu đổi thành `public`:** File test bên ngoài có thể truy cập trực tiếp locator, phá vỡ tính đóng gói của POM.

```csharp
    public CartPage(IWebDriver driver) : base(driver)
    {
    }
```
- **Tác dụng:** Hàm khởi tạo nhận `IWebDriver` từ bên ngoài (từ `InventoryPage.MoGioHang()`) và truyền lên `BasePage(driver)`.
- **Nếu bỏ đi:** Lớp con không truyền được `driver` lên `BasePage` nên không biên dịch được.

```csharp
    public bool DaHienThi()
    {
        try
        {
            var shortWait = new WebDriverWait(driver, TimeSpan.FromSeconds(3));
            return shortWait.Until(d =>
            {
                if (!d.Url.Contains("cart.html"))
                {
                    return false;
                }

                var elements = d.FindElements(tieuDeTrang);
                return elements.Count > 0 && elements[0].Displayed;
            });
        }
        catch (WebDriverTimeoutException)
        {
            return false;
        }
    }
```
- **Tác dụng:** Chờ tối đa 3 giây để URL chuyển sang `cart.html` và tiêu đề `[data-test='title']` hiển thị. Bọc `try/catch` để trả về `false` thay vì ném `WebDriverTimeoutException` nếu trang chưa mở.
- **Nếu bỏ `try/catch` hoặc không chờ URL:** Khi test âm tính kiểm tra `DaHienThi() == false` sẽ bị crash bởi exception; hoặc nếu không chờ URL thì có thể kiểm tra quá sớm ngay lúc trình duyệt đang chuyển trang.

```csharp
    public int LaySoLuongSanPham()
    {
        return CoHienThi(danhSachItemTrongGio) ? TimTatCa(danhSachItemTrongGio).Count : 0;
    }
```
- **Tác dụng:** Kiểm tra có item nào hiển thị không trước khi đếm bằng `TimTatCa()`, đảm bảo trả về `0` an toàn khi giỏ hàng trống mà không bị timeout 10 giây.
- **Nếu gọi thẳng `TimTatCa()` khi giỏ rỗng:** Test sẽ chờ đủ 10 giây rồi ném lỗi `WebDriverTimeoutException` thay vì trả về `0`.

```csharp
    public List<string> LayDanhSachTenSanPham()
    {
        return TimTatCa(tenItemTrongGio).Select(el => el.Text).ToList();
    }

    public List<string> LayDanhSachGiaSanPham()
    {
        return TimTatCa(giaItemTrongGio).Select(el => el.Text).ToList();
    }
```
- **Tác dụng:** Dùng `TimTatCa()` có Explicit Wait để lấy toàn bộ tên và giá của các sản phẩm trong giỏ, chuyển từ `IWebElement` sang `List<string>` để file test dùng `Assert.That` kiểm tra nghiệp vụ.
- **Nếu trả về `IWebElement`:** Vi phạm quy ước POM (Page Object không để lộ `IWebElement` ra ngoài).

---

## 2. `FirstTest/Tests/CartTests.cs`

```csharp
using FirstTests.Core;
using FirstTests.Pages;
using FirstTests.Utilities;
using NUnit.Framework;

namespace FirstTests.Tests;

[TestFixture]
[Category(Categories.Inventory)]
public class CartTests : BaseTest
```
- **Tác dụng:** Kế thừa `BaseTest` để tự động có `Driver`, `Config`, `[SetUp]` mở trình duyệt, `[TearDown]` ghi log & chụp ảnh khi lỗi, và gắn `[Category(Categories.Inventory)]` để lọc khi chạy test.
- **Nếu bỏ `: BaseTest`:** `Driver` không được khởi tạo và `NullReferenceException` sẽ xảy ra ngay khi chạy.

```csharp
    [Test]
    [Category(Categories.Smoke)]
    public void ThemSanPhamVaoGio_SauceLabsBackpack_HienThiDungTrongGioHang()
    {
        var inventoryPage = new LoginPage(Driver)
            .MoTrang()
            .DangNhap("standard_user", "secret_sauce");
```
- **Tác dụng:** Gắn `[Test]` và `[Category(Categories.Smoke)]`, tái sử dụng `LoginPage` để mở trang và đăng nhập, nhận lại đối tượng `InventoryPage`.
- **Nếu tự gọi `Driver.Navigate().GoToUrl("https://...")`:** Vi phạm quy ước không viết cứng URL và không tái sử dụng Page Object.

```csharp
        inventoryPage.ThemSanPhamVaoGio("sauce-labs-backpack");
        Assert.That(inventoryPage.LaySoLuongBadgeGioHang(), Is.EqualTo("1"),
            "Badge giỏ hàng phải hiển thị số lượng là 1.");
```
- **Tác dụng:** Thực hiện hành vi thêm sản phẩm `"Sauce Labs Backpack"` vào giỏ và kiểm tra badge hiển thị đúng `"1"`.

```csharp
        var cartPage = inventoryPage.MoGioHang();
        Assert.That(cartPage.DaHienThi(), Is.True, "Trang giỏ hàng phải được hiển thị.");
        Assert.That(cartPage.LaySoLuongSanPham(), Is.EqualTo(1), "Giỏ hàng phải có đúng 1 sản phẩm.");
        Assert.That(cartPage.LayDanhSachTenSanPham(), Does.Contain("Sauce Labs Backpack"),
            "Giỏ hàng phải chứa sản phẩm 'Sauce Labs Backpack'.");
        Assert.That(cartPage.LayDanhSachGiaSanPham(), Does.Contain("$29.99"),
            "Giá sản phẩm trong giỏ phải là '$29.99'.");
    }
```
- **Tác dụng:** Chuyển sang `CartPage` qua `MoGioHang()`, xác nhận trang giỏ hàng đã mở, đếm đúng 1 sản phẩm, đúng tên `"Sauce Labs Backpack"` và đúng giá `"$29.99"`.
- **Nếu bỏ các câu `Assert.That`:** Test vẫn chạy nhưng không kiểm chứng được kết quả nghiệp vụ (mất ý nghĩa kiểm thử).
