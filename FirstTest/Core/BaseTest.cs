using FirstTests.Config;
using FirstTests.Utilities;
using NUnit.Framework;
using NUnit.Framework.Interfaces;
using OpenQA.Selenium;

namespace FirstTests.Core;

public abstract class BaseTest
{
    protected IWebDriver Driver = null!;
    protected TestConfig Config = null!;

    protected virtual string StartUrl => Config.BaseUrl;

    [SetUp]
    public virtual void Setup()
    {
        Config = ConfigReader.Current;
        Driver = DriverFactory.Create(Config);

        string sessionId = (Driver as IHasSessionId)?.SessionId?.ToString()
            ?? (Driver as WebDriver)?.SessionId?.ToString()
            ?? "N/A";
        Log.Info($"BAT DAU: {TestContext.CurrentContext.Test.Name} | Browser={Config.Browser} Headless={Config.Headless} SessionId={sessionId}");

        if (!string.IsNullOrWhiteSpace(StartUrl))
        {
            Driver.Navigate().GoToUrl(StartUrl);
        }
    }

    [TearDown]
    public virtual void TearDown()
    {
        try
        {
            var outcome = TestContext.CurrentContext.Result.Outcome.Status;
            string testName = TestContext.CurrentContext.Test.Name;

            if (outcome == TestStatus.Failed)
            {
                string errorMsg = TestContext.CurrentContext.Result.Message ?? string.Empty;
                string firstLine = errorMsg
                    .Split(new[] { '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries)
                    .FirstOrDefault() ?? "Khong co thong diep loi";

                Log.Error($"KET QUA: ROT - {testName} | {firstLine}");

                if (Driver != null)
                {
                    string? screenshotPath = ScreenshotHelper.Capture(Driver, testName);
                    if (!string.IsNullOrEmpty(screenshotPath))
                    {
                        Log.Error($"Anh loi: {screenshotPath}");
                    }
                }
            }
            else
            {
                Log.Info($"KET QUA: OK - {testName}");
            }
        }
        catch (Exception ex)
        {
            Log.Error($"Loi trong TearDown: {ex.Message}");
        }
        finally
        {
            Driver?.Quit();
            Driver?.Dispose();
        }
    }
}
