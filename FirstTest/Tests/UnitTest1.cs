using FirstTests.Core;
using FirstTests.Pages;
using FirstTests.Utilities;
using NUnit.Framework;

namespace FirstTests.Tests;

[TestFixture]
[Category(Categories.Example)]
public class Tests : BaseTest
{
    protected override string StartUrl => Config.ExampleUrl;

    [Test]
    public void OpenExampleSite_TitleIsCorrect()
    {
        var examplePage = new ExamplePage(Driver);
        examplePage.MoTrang();

        string title = examplePage.LayTieuDeTrang();
        TestContext.Out.WriteLine("Tiêu đề trang: " + title);

        Assert.That(title, Is.EqualTo("Sai Co Tinh De Chung Minh CI Do"));
    }
}
