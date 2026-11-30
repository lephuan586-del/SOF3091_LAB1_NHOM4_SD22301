using OpenQA.Selenium;
using OpenQA.Selenium.Support.UI;

namespace FirstTests.Pages;

public class CheckoutPage : BasePage
{
    private readonly By truongFirstName = By.Id("first-name");
    private readonly By truongLastName = By.Id("last-name");
    private readonly By truongPostalCode = By.Id("postal-code");
    private readonly By nutContinue = By.Id("continue");
    private readonly By hopThongBaoLoi = By.CssSelector("[data-test='error']");
    private readonly By nhanSubtotal = By.CssSelector("[data-test='subtotal-label']");
    private readonly By nhanTax = By.CssSelector("[data-test='tax-label']");
    private readonly By nhanTotal = By.CssSelector("[data-test='total-label']");
    private readonly By nutFinish = By.Id("finish");
    private readonly By tieuDeHoanTat = By.CssSelector("[data-test='complete-header']");
    private readonly By nutBackHome = By.Id("back-to-products");

    public CheckoutPage(IWebDriver driver) : base(driver)
    {
    }

    /// <summary>
    /// Điền thông tin người nhận ở bước 1 thanh toán.
    /// </summary>
    public CheckoutPage NhapThongTin(string firstName, string lastName, string postalCode)
    {
        wait.Until(d => d.Url.Contains("checkout-step-one.html"));

        NhapGiaTri(truongFirstName, firstName);
        NhapGiaTri(truongLastName, lastName);
        NhapGiaTri(truongPostalCode, postalCode);

        return this;
    }

    private void NhapGiaTri(By locator, string value)
    {
        if (string.IsNullOrEmpty(value))
        {
            return;
        }

        wait.IgnoreExceptionTypes(typeof(NoSuchElementException), typeof(StaleElementReferenceException));
        wait.Until(d =>
        {
            var element = d.FindElement(locator);
            if (!element.Displayed || !element.Enabled)
            {
                return false;
            }

            string current = element.GetAttribute("value") ?? string.Empty;
            if (current == value)
            {
                return true;
            }

            if (!string.IsNullOrEmpty(current))
            {
                element.Clear();
            }

            element.SendKeys(value);
            return (element.GetAttribute("value") ?? string.Empty) == value;
        });
    }

    /// <summary>
    /// Nhấn nút Continue để sang trang tổng quan (hoặc kích hoạt kiểm tra lỗi).
    /// </summary>
    public CheckoutPage BamContinue()
    {
        var btn = Tim(nutContinue);
        ((IJavaScriptExecutor)driver).ExecuteScript("arguments[0].click();", btn);
        return this;
    }

    /// <summary>
    /// Lấy thông báo lỗi khi thiếu thông tin bắt buộc.
    /// </summary>
    public string LayThongBaoLoi()
    {
        return Tim(hopThongBaoLoi).Text;
    }

    /// <summary>
    /// Kiểm tra đã chuyển sang trang tổng quan đơn hàng (checkout-step-two.html).
    /// </summary>
    public bool DangOTrangTongQuan()
    {
        try
        {
            var shortWait = new WebDriverWait(driver, TimeSpan.FromSeconds(5));
            return shortWait.Until(d => d.Url.Contains("checkout-step-two.html") && d.FindElements(nhanTotal).Count > 0);
        }
        catch (WebDriverTimeoutException)
        {
            return false;
        }
    }

    public string LaySubtotalText() => Tim(nhanSubtotal).Text;
    public string LayTaxText() => Tim(nhanTax).Text;
    public string LayTotalText() => Tim(nhanTotal).Text;

    /// <summary>
    /// Nhấn Finish để hoàn tất đơn hàng.
    /// </summary>
    public CheckoutPage BamFinish()
    {
        var btn = Tim(nutFinish);
        ((IJavaScriptExecutor)driver).ExecuteScript("arguments[0].click();", btn);
        return this;
    }

    /// <summary>
    /// Lấy tiêu đề xác nhận hoàn tất đơn hàng.
    /// </summary>
    public string LayTieuDeHoanTat()
    {
        return Tim(tieuDeHoanTat).Text;
    }

    /// <summary>
    /// Nhấn Back Home để quay về trang danh sách sản phẩm.
    /// </summary>
    public InventoryPage BamBackHome()
    {
        var btn = Tim(nutBackHome);
        ((IJavaScriptExecutor)driver).ExecuteScript("arguments[0].click();", btn);
        return new InventoryPage(driver);
    }
}
