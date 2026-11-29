using FirstTests.Core;
using FirstTests.Pages;
using FirstTests.Utilities;
using NUnit.Framework;

namespace FirstTests.Tests;

[TestFixture]
[Category(Categories.Login)]
public class MenuTests : BaseTest
{
    [Test]
    [Category(Categories.Smoke)]
    public void Menu_DangXuat_QuayVeTrangDangNhap()
    {
        var loginPage = new LoginPage(Driver)
            .MoTrang()
            .DangNhap("standard_user", "secret_sauce")
            .DangXuat();

        Assert.That(loginPage.DaHienThi(), Is.True,
            "Sau khi đăng xuất từ menu, hệ thống phải quay về trang đăng nhập.");
    }
}
