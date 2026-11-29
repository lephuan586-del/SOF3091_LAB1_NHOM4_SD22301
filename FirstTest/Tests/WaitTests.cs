using FirstTests.Core;
using FirstTests.Pages;
using FirstTests.Utilities;
using NUnit.Framework;

namespace FirstTests.Tests;

[TestFixture]
public class WaitTests : BaseTest
{
    protected override string StartUrl => Config.TheInternetUrl;

    [Test]
    [Category(Categories.Slow)]
    public void PartA_CoWait_Pass()
    {
        var dynamicLoadingPage = new DynamicLoadingPage(Driver);
        dynamicLoadingPage.MoTrang().BamStart();

        // Có chờ: Explicit Wait đợi phần tử xuất hiện trong DOM
        string ketQua = dynamicLoadingPage.LayKetQua();

        Assert.That(ketQua, Does.Contain("Hello World!"));
    }
}
