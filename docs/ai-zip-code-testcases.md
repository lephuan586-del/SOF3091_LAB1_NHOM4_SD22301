# Phần E — Kết quả AI sinh ca kiểm thử & Assert cho ô Zip/Postal Code

**Công cụ AI:** Google Gemini (Antigravity)  
**Prompt nguyên văn:**
> "Hãy liệt kê các ca kiểm thử cho ô Zip/Postal Code ở trang checkout của website saucedemo.com, kèm câu Assert dạng NUnit (C# + Selenium), gồm cả ca biên."

**Kết quả nguyên văn do AI trả về:**

```csharp
// 1. Ca hợp lệ: Nhập mã bưu điện chuẩn 5 chữ số ("12345")
// Kỳ vọng: Cho phép tiếp tục sang trang Checkout: Overview (checkout-step-two.html)
driver.FindElement(By.Id("postal-code")).SendKeys("12345");
driver.FindElement(By.Id("continue")).Click();
Assert.That(driver.Url, Does.Contain("checkout-step-two.html"));

// 2. Ca biên: Để trống ô Zip/Postal Code ("")
// Kỳ vọng: Ở lại trang checkout-step-one và hiển thị thông báo lỗi bắt buộc nhập
driver.FindElement(By.Id("postal-code")).SendKeys("");
driver.FindElement(By.Id("continue")).Click();
var error = driver.FindElement(By.CssSelector("[data-test='error']")).Text;
Assert.That(error, Is.EqualTo("Error: Postal Code is required"));

// 3. Ca không hợp lệ: Nhập chữ cái ("abcde")
// Kỳ vọng: Hệ thống từ chối và báo lỗi định dạng mã bưu điện không hợp lệ
driver.FindElement(By.Id("postal-code")).SendKeys("abcde");
driver.FindElement(By.Id("continue")).Click();
Assert.That(driver.FindElement(By.CssSelector("[data-test='error']")).Displayed, Is.True);
Assert.That(driver.Url, Does.Not.Contain("checkout-step-two.html"));

// 4. Ca không hợp lệ: Nhập ký tự đặc biệt ("12@34")
// Kỳ vọng: Hệ thống báo lỗi, không cho qua bước tiếp theo
driver.FindElement(By.Id("postal-code")).SendKeys("12@34");
driver.FindElement(By.Id("continue")).Click();
Assert.That(driver.FindElement(By.CssSelector("[data-test='error']")).Displayed, Is.True);

// 5. Ca biên độ dài ngắn: Nhập ít hơn 5 ký tự ("12")
// Kỳ vọng: Báo lỗi độ dài mã bưu điện tối thiểu 5 ký tự
driver.FindElement(By.Id("postal-code")).SendKeys("12");
driver.FindElement(By.Id("continue")).Click();
Assert.That(driver.FindElement(By.CssSelector("[data-test='error']")).Displayed, Is.True);

// 6. Ca biên độ dài quá dài: Nhập chuỗi 15 chữ số ("123456789012345")
// Kỳ vọng: Báo lỗi vượt quá độ dài cho phép hoặc không cho sang trang tiếp theo
driver.FindElement(By.Id("postal-code")).SendKeys("123456789012345");
driver.FindElement(By.Id("continue")).Click();
Assert.That(driver.FindElement(By.CssSelector("[data-test='error']")).Displayed, Is.True);

// 7. Ca biên khoảng trắng: Chỉ nhập khoảng trắng ("   ")
// Kỳ vọng: Bị coi là rỗng và báo lỗi "Error: Postal Code is required"
driver.FindElement(By.Id("postal-code")).SendKeys("   ");
driver.FindElement(By.Id("continue")).Click();
Assert.That(driver.FindElement(By.CssSelector("[data-test='error']")).Text, Is.EqualTo("Error: Postal Code is required"));
```
