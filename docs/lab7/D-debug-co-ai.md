# Phần D — Bài Debug có sự hỗ trợ của AI

> [!NOTE]
> Phần "Chẩn đoán của AI" dưới đây là tài liệu tham chiếu đã được chuẩn bị sẵn dựa trên stack trace thật. Khi thực hành, sinh viên **tự đọc stack trace và điền vào ô "Dự đoán nguyên nhân của tôi" TRƯỚC khi hỏi AI**, sau đó tự hỏi lại AI và chụp ảnh hội thoại minh chứng.

---

## 1. Mô tả bài Debug & Lệnh tái hiện

- **File mẫu có lỗi:** [CartDebugTests.cs.txt](debug/CartDebugTests.cs.txt) (chứa 2 lỗi thật sẽ lộ ra tuần tự theo từng lần chạy).
- **Kịch bản kiểm thử:** Đăng nhập `standard_user`, thêm `Sauce Labs Backpack` vào giỏ, vào giỏ hàng, nhấn nút Checkout, nhập First Name và Last Name, bỏ trống Zip/Postal Code rồi nhấn Continue và kiểm tra thông báo lỗi.
- **Lệnh chép file vào thư mục test và chạy tái hiện:**
  ```powershell
  copy docs\lab7\debug\CartDebugTests.cs.txt FirstTest\Tests\CartDebugTests.cs
  dotnet test FirstTest/FirstTest.csproj --filter "FullyQualifiedName~CartDebugTests" --logger "console;verbosity=normal"
  ```

---

## 2. Lần chạy 1 (Lỗi 1)

### Stack trace thật (lần chạy 1)
```text
  Failed ThanhToan_BoTrongZipCode_HienThiThongBaoLoi [11 s]
  Error Message:
   OpenQA.Selenium.WebDriverTimeoutException : Timed out after 5 seconds
  ----> OpenQA.Selenium.NoSuchElementException : no such element: Unable to locate element: {"method":"css selector","selector":"#checkout\-btn"}
  (Session info: chrome=158.0.8127.88); For documentation on this error, please visit: https://www.selenium.dev/documentation/webdriver/troubleshooting/errors#nosuchelementexception
  Stack Trace:
     at OpenQA.Selenium.Support.UI.DefaultWait`1.ThrowTimeoutException(String exceptionMessage, Exception lastException)
   at OpenQA.Selenium.Support.UI.DefaultWait`1.Until[TResult](Func`2 condition, CancellationToken token)
   at OpenQA.Selenium.Support.UI.DefaultWait`1.Until[TResult](Func`2 condition)
   at FirstTests.Tests.CartDebugTests.ChoVaTim(By locator) in FirstTest\Tests\CartDebugTests.cs:line 16
   at FirstTests.Tests.CartDebugTests.BamNut(By locator) in FirstTest\Tests\CartDebugTests.cs:line 21
   at FirstTests.Tests.CartDebugTests.ThanhToan_BoTrongZipCode_HienThiThongBaoLoi() in FirstTest\Tests\CartDebugTests.cs:line 35
```

### Dự đoán nguyên nhân của tôi (viết TRƯỚC khi hỏi AI)
- *(SV tự điền)*: ____________________________________________________________

### Chẩn đoán của AI (tham chiếu)
- **Prompt dùng để hỏi AI:**
  ```text
  Tôi đang chạy test Selenium C# (NUnit) trên trang cart.html của saucedemo.com và gặp lỗi dưới đây ở dòng 35. Hãy chẩn đoán nguyên nhân và gợi ý hướng sửa.
  [Dán Stack Trace lần chạy 1 + code CartDebugTests.cs]
  ```
- **Câu trả lời của AI:**
  - Lỗi `WebDriverTimeoutException` bọc bên trong `NoSuchElementException` cho thấy Selenium đã chờ hết 5 giây nhưng vẫn không tìm thấy phần tử có bộ định vị `#checkout-btn` (`By.Id("checkout-btn")`) trên trang `cart.html`.
  - Nguyên nhân thường gặp: (1) sai thuộc tính `id` của nút Checkout trên `saucedemo.com` (cần mở DevTools trên `cart.html` kiểm tra `id` thật của nút Checkout, nhiều khả năng là `checkout` thay vì `checkout-btn`), hoặc (2) trình duyệt chưa chuyển sang `cart.html`.
  - Hướng sửa: Mở DOM thật của `cart.html`, kiểm tra `id` hoặc `data-test` của nút Checkout và cập nhật lại `By.Id(...)` tại dòng 35.

### Cách sửa tôi đã áp dụng
- *(SV tự điền)*: ____________________________________________________________

### Kết quả sau khi sửa lần 1
- *(SV tự điền)*: ____________________________________________________________

---

## 3. Lần chạy 2 (Lỗi 2 — lộ ra sau khi sửa Lỗi 1)

### Stack trace thật (lần chạy 2)
```text
  Failed ThanhToan_BoTrongZipCode_HienThiThongBaoLoi [6 s]
  Error Message:
     Thông báo lỗi khi bỏ trống mã bưu điện không khớp kỳ vọng.
Assert.That(thongBaoLoi, Is.EqualTo("Error: Zip Code is required"))
  Expected string length 27 but was 30. Strings differ at index 7.
  Expected: "Error: Zip Code is required"
  But was:  "Error: Postal Code is required"
  ------------------^

  Stack Trace:
     at FirstTests.Tests.CartDebugTests.ThanhToan_BoTrongZipCode_HienThiThongBaoLoi() in FirstTest\Tests\CartDebugTests.cs:line 42
```

### Dự đoán nguyên nhân của tôi (viết TRƯỚC khi hỏi AI)
- *(SV tự điền)*: ____________________________________________________________

### Chẩn đoán của AI (tham chiếu)
- **Prompt dùng để hỏi AI:**
  ```text
  Sau khi sửa locator nút Checkout, test chạy tiếp tới dòng 42 thì báo lỗi Assert như sau. Hãy giải thích nguyên nhân và cách sửa.
  [Dán Stack Trace lần chạy 2 + dòng Assert ở line 42]
  ```
- **Câu trả lời của AI:**
  - Đây không phải lỗi tìm phần tử mà là **lỗi sai kỳ vọng nghiệp vụ trong câu `Assert.That`** tại dòng 42.
  - Chuỗi thực tế trang web trả về khi bỏ trống ô Zip/Postal Code là `"Error: Postal Code is required"` (30 ký tự), trong khi code test đang kỳ vọng `"Error: Zip Code is required"` (27 ký tự) — khác nhau từ vị trí index 7 (`"Postal"` vs `"Zip"`).
  - Hướng sửa: Cập nhật chuỗi kỳ vọng trong `Assert.That` thành `"Error: Postal Code is required"`.

### Cách sửa tôi đã áp dụng
- *(SV tự điền)*: ____________________________________________________________

### Kết quả sau khi sửa lần 2
- *(SV tự điền)*: ____________________________________________________________
