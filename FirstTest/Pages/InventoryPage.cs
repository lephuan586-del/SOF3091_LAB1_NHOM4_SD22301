using System.Globalization;
using OpenQA.Selenium;
using OpenQA.Selenium.Support.UI;

namespace FirstTests.Pages;

public record ThongTinSanPham(string Ten, string Gia);

public class InventoryPage : BasePage
{
    private readonly By vungChuaSanPham = By.CssSelector("[data-test='inventory-container']");
    private readonly By danhSachItem = By.CssSelector("[data-test='inventory-item']");
    private readonly By tenItem = By.CssSelector("[data-test='inventory-item-name']");
    private readonly By giaItem = By.CssSelector("[data-test='inventory-item-price']");
    private readonly By hopChonSapXep = By.CssSelector("[data-test='product-sort-container']");
    private readonly By danhSachTheGia = By.CssSelector(".inventory_item_price");
    private readonly By badgeGioHang = By.CssSelector("[data-test='shopping-cart-badge']");
    private readonly By nutMoGioHang = By.CssSelector("[data-test='shopping-cart-link']");
    private readonly By nutMenu = By.Id("react-burger-menu-btn");
    private readonly By linkDangXuat = By.Id("logout_sidebar_link");

    public InventoryPage(IWebDriver driver) : base(driver)
    {
    }

    /// <summary>
    /// Kiem tra trang danh sach san pham da hien thi thanh cong hay chua.
    /// Ham dung WebDriverWait voi timeout ngan (~3 giay) va FindElements (so nhieu),
    /// duoc boc try/catch de tra ve false thay vi nem WebDriverTimeoutException.
    /// Ly do: Trong cac ca test dang nhap that bai (ca am tinh hoac ca bien),
    /// nguoi dung van o trang login, trang inventory khong bao gio xuat hien.
    /// Neu dung wait mac dinh (10s) hoac de nem exception, ca test DDT se bi cham
    /// va bao loi Error ngoai y muon thay vi tra ve ket qua false de Assert.That dung ky vong.
    /// </summary>
    public bool DaHienThi()
    {
        if (!driver.Url.Contains("inventory.html"))
        {
            return false;
        }

        try
        {
            var shortWait = new WebDriverWait(driver, TimeSpan.FromSeconds(3));
            return shortWait.Until(d =>
            {
                var elements = d.FindElements(vungChuaSanPham);
                return elements.Count > 0 && elements[0].Displayed;
            });
        }
        catch (WebDriverTimeoutException)
        {
            return false;
        }
    }

    /// <summary>
    /// Chọn phương thức sắp xếp danh mục sản phẩm theo giá trị value và trả về chính InventoryPage.
    /// </summary>
    public InventoryPage SapXep(string value)
    {
        var phanTuChon = Tim(hopChonSapXep);
        var select = new SelectElement(phanTuChon);
        select.SelectByValue(value);
        return this;
    }

    /// <summary>
    /// Lấy danh sách số tiền của tất cả sản phẩm, chuẩn hóa bỏ dấu $ và chuyển thành decimal.
    /// </summary>
    public List<decimal> LayDanhSachGia()
    {
        var phanTuGia = TimTatCa(danhSachTheGia);
        return phanTuGia
            .Select(el => decimal.Parse(el.Text.Replace("$", string.Empty).Trim(), CultureInfo.InvariantCulture))
            .ToList();
    }

    /// <summary>
    /// Lấy danh sách thông tin chi tiết (tên, giá) của toàn bộ sản phẩm đang hiển thị.
    /// </summary>
    public List<ThongTinSanPham> LayDanhSachSanPham()
    {
        var cacPhanTu = TimTatCa(danhSachItem);
        var ketQua = new List<ThongTinSanPham>();

        foreach (var item in cacPhanTu)
        {
            string ten = item.FindElement(tenItem).Text;
            string gia = item.FindElement(giaItem).Text;
            ketQua.Add(new ThongTinSanPham(ten, gia));
        }

        return ketQua;
    }

    /// <summary>
    /// Thêm sản phẩm vào giỏ hàng theo mã slug (ví dụ: "sauce-labs-backpack").
    /// </summary>
    public InventoryPage ThemSanPhamVaoGio(string slug)
    {
        var nutThem = Tim(By.Id($"add-to-cart-{slug}"));
        ((IJavaScriptExecutor)driver).ExecuteScript("arguments[0].click();", nutThem);
        return this;
    }

    /// <summary>
    /// Lấy số lượng hiển thị trên badge biểu tượng giỏ hàng (trả về "0" nếu badge không hiển thị).
    /// </summary>
    public string LaySoLuongBadgeGioHang()
    {
        return CoHienThi(badgeGioHang) ? Tim(badgeGioHang).Text : "0";
    }

    /// <summary>
    /// Nhấn vào biểu tượng giỏ hàng để chuyển sang trang CartPage.
    /// </summary>
    public CartPage MoGioHang()
    {
        var link = Tim(nutMoGioHang);
        ((IJavaScriptExecutor)driver).ExecuteScript("arguments[0].click();", link);
        return new CartPage(driver);
    }

    /// <summary>
    /// Mở menu điều hướng và nhấn Đăng xuất để quay về LoginPage.
    /// </summary>
    public LoginPage DangXuat()
    {
        var menuBtn = Tim(nutMenu);
        ((IJavaScriptExecutor)driver).ExecuteScript("arguments[0].click();", menuBtn);
        var logoutLink = Tim(linkDangXuat);
        ((IJavaScriptExecutor)driver).ExecuteScript("arguments[0].click();", logoutLink);
        return new LoginPage(driver);
    }
}
