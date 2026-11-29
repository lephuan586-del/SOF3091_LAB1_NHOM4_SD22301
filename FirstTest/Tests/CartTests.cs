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
