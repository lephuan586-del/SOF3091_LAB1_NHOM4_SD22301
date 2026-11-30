using FirstTests.Core;
using FirstTests.Pages;
using FirstTests.Utilities;
using NUnit.Framework;

namespace FirstTests.Tests;

[TestFixture]
[Category(Categories.Checkout)]
public class CheckoutTests : BaseTest
{
    [Test]
    [Category(Categories.Smoke)]
    public void ThanhToan_ThongTinHopLe_HoanTatDonHang()
    {
        var checkoutPage = new LoginPage(Driver)
            .MoTrang()
            .DangNhap("standard_user", "secret_sauce")
            .ThemSanPhamVaoGio("sauce-labs-backpack")
            .MoGioHang()
            .BamCheckout();

        checkoutPage
            .NhapThongTin("An", "Le", "70000")
            .BamContinue();

        Assert.That(checkoutPage.DangOTrangTongQuan(), Is.True, "Phải chuyển sang trang tổng quan thanh toán.");
        Assert.That(checkoutPage.LaySubtotalText(), Does.Contain("$29.99"));
        Assert.That(checkoutPage.LayTaxText(), Does.Contain("$2.40"));
        Assert.That(checkoutPage.LayTotalText(), Does.Contain("$32.39"));

        checkoutPage.BamFinish();
        Assert.That(checkoutPage.LayTieuDeHoanTat(), Is.EqualTo("Thank you for your order!"));

        var inventoryPage = checkoutPage.BamBackHome();
        Assert.That(inventoryPage.DaHienThi(), Is.True, "Phải quay về trang danh sách sản phẩm.");
        Assert.That(inventoryPage.LaySoLuongBadgeGioHang(), Is.EqualTo("0"), "Giỏ hàng phải trống sau khi hoàn tất đơn.");
    }

    [TestCase("", "Le", "70000", "Error: First Name is required")]
    [TestCase("An", "", "70000", "Error: Last Name is required")]
    [TestCase("An", "Le", "", "Error: Postal Code is required")]
    public void ThanhToan_ThieuThongTinBatBuoc_HienThiThongBaoLoi(
        string firstName, string lastName, string postalCode, string expectedError)
    {
        var checkoutPage = new LoginPage(Driver)
            .MoTrang()
            .DangNhap("standard_user", "secret_sauce")
            .ThemSanPhamVaoGio("sauce-labs-backpack")
            .MoGioHang()
            .BamCheckout();

        checkoutPage
            .NhapThongTin(firstName, lastName, postalCode)
            .BamContinue();

        Assert.That(checkoutPage.LayThongBaoLoi(), Is.EqualTo(expectedError),
            "Thông báo lỗi bắt buộc nhập không khớp kỳ vọng.");
    }
}
