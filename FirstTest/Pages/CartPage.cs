using OpenQA.Selenium;
using OpenQA.Selenium.Support.UI;

namespace FirstTests.Pages;

public class CartPage : BasePage
{
    private readonly By tieuDeTrang = By.CssSelector("[data-test='title']");
    private readonly By danhSachItemTrongGio = By.CssSelector("[data-test='inventory-item']");
    private readonly By tenItemTrongGio = By.CssSelector("[data-test='inventory-item-name']");
    private readonly By giaItemTrongGio = By.CssSelector("[data-test='inventory-item-price']");
    private readonly By nutCheckout = By.Id("checkout");
    private readonly By badgeGioHang = By.CssSelector("[data-test='shopping-cart-badge']");

    public CartPage(IWebDriver driver) : base(driver)
    {
    }

    /// <summary>
    /// Kiểm tra trang giỏ hàng (cart.html) đã hiển thị thành công hay chưa mà không ném ngoại lệ.
    /// </summary>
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

    /// <summary>
    /// Đếm số lượng sản phẩm hiện có trong giỏ hàng (có chờ danh sách item hiển thị nếu có).
    /// </summary>
    public int LaySoLuongSanPham()
    {
        return CoHienThi(danhSachItemTrongGio) ? TimTatCa(danhSachItemTrongGio).Count : 0;
    }

    /// <summary>
    /// Lấy danh sách tên các sản phẩm đang nằm trong giỏ hàng.
    /// </summary>
    public List<string> LayDanhSachTenSanPham()
    {
        return TimTatCa(tenItemTrongGio).Select(el => el.Text).ToList();
    }

    /// <summary>
    /// Lấy danh sách giá các sản phẩm đang nằm trong giỏ hàng.
    /// </summary>
    public List<string> LayDanhSachGiaSanPham()
    {
        return TimTatCa(giaItemTrongGio).Select(el => el.Text).ToList();
    }

    /// <summary>
    /// Xóa một sản phẩm khỏi giỏ hàng theo mã slug.
    /// </summary>
    public CartPage XoaSanPham(string slug)
    {
        var nutXoa = Tim(By.Id($"remove-{slug}"));
        ((IJavaScriptExecutor)driver).ExecuteScript("arguments[0].click();", nutXoa);
        return this;
    }

    /// <summary>
    /// Lấy số lượng hiển thị trên badge biểu tượng giỏ hàng ("0" nếu không hiển thị).
    /// </summary>
    public string LaySoLuongBadgeGioHang()
    {
        return CoHienThi(badgeGioHang) ? Tim(badgeGioHang).Text : "0";
    }

    /// <summary>
    /// Nhấn nút Checkout để chuyển sang trang nhập thông tin thanh toán.
    /// </summary>
    public CheckoutPage BamCheckout()
    {
        var btn = Tim(nutCheckout);
        ((IJavaScriptExecutor)driver).ExecuteScript("arguments[0].click();", btn);
        return new CheckoutPage(driver);
    }
}
