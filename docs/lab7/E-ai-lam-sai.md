# Phần E — Ghi nhận các chỗ AI làm sai (Từ dữ liệu thực nghiệm)

Tài liệu này tổng hợp các lỗi thực tế của AI được phát hiện trong quá trình kiểm chứng từ Phần A đến Phần D trên `https://www.saucedemo.com` và mã nguồn của dự án.

---

## Trường hợp 1: AI "ảo giác" tính năng không tồn tại trên hệ thống (TC-08, TC-15 — Phần A)

- **Prompt gây ra:** Prompt Phần A yêu cầu thiết kế bộ test case (gồm ca thường, ca biên, ca lỗi) cho tính năng Giỏ hàng & Thanh toán trên `saucedemo.com` mà AI chưa kiểm tra DOM thực tế.
- **Đoạn trả lời sai (trích nguyên văn từ [A-prompt-va-testcase.md](A-prompt-va-testcase.md)):**
  - **TC-08:** *"1. Nhấn chọn ô số lượng (Quantity) của sản phẩm / 2. Đổi số lượng thành `0` hoặc `99` ... `Assert.That(itemTotal, Is.EqualTo(expectedTotal));`"*
  - **TC-15:** *"1. Nhập mã giảm giá (Promo/Coupon code) không hợp lệ hoặc số thẻ thanh toán sai định dạng ... Coupon: `INVALID123` ... `Assert.That(errorBanner, Is.True);`"*
- **Vì sao sai:** AI tự suy diễn dựa trên các website thương mại điện tử thông thường (có ô nhập số lượng, có mã giảm giá và form thẻ tín dụng), trong khi `saucedemo.com` không có các chức năng này.
- **Bằng chứng khách quan:** Chạy script Selenium kiểm tra DOM thật trên `cart.html` và `checkout-step-one.html` / `checkout-step-two.html`:
  - `Driver.FindElements(By.CssSelector("input[type='number'], input.cart_quantity")).Count == 0` (số lượng `[data-test='item-quantity']` là thẻ `<div>` tĩnh `"1"`).
  - `Driver.FindElements(By.CssSelector("input[placeholder*='promo' i], input[placeholder*='coupon' i], input[name*='card' i], input[id*='coupon' i]")).Count == 0`.
- **Tôi phát hiện bằng cách nào (lời của tôi):** *(SV tự điền)* ____________________________________________________________

---

## Trường hợp 2: AI suy diễn sai quy tắc kiểm tra dữ liệu của `saucedemo.com` (TC-07, TC-09, TC-10 — Phần A)

- **Prompt gây ra:** Prompt Phần A yêu cầu sinh các ca biên cho tính năng Giỏ hàng & Thanh toán.
- **Đoạn trả lời sai (trích nguyên văn từ [A-prompt-va-testcase.md](A-prompt-va-testcase.md)):**
  - **TC-07:** *"Hệ thống không cho phép thanh toán giỏ rỗng, hiển thị cảnh báo hoặc vô hiệu hóa nút `Checkout`"* (`Assert.That(driver.Url, Does.Not.Contain("checkout-step-one.html"));`)
  - **TC-09:** *"Hệ thống trim khoảng trắng, coi như bỏ trống và báo lỗi bắt buộc nhập"* (`Assert.That(errorText, Does.Contain("is required"));`)
  - **TC-10:** *"Hệ thống giới hạn độ dài tối đa hoặc báo lỗi vượt quá ký tự cho phép"* (`Assert.That(firstNameValue.Length, Is.LessThanOrEqualTo(50));`)
- **Vì sao sai:** AI áp đặt các quy tắc nghiệp vụ chặt chẽ của ứng dụng thực tế vào trang demo `saucedemo.com`, dẫn đến cả 3 câu `Assert.That` đều sẽ rớt oan khi chạy thật.
- **Bằng chứng khách quan:** Kết quả chạy thật trên `saucedemo.com`:
  - **TC-07:** Nút `#checkout` vẫn bật (`Enabled == true`), bấm vào không hiện lỗi (`errorCount == 0`) và điều hướng thẳng sang `https://www.saucedemo.com/checkout-step-one.html`.
  - **TC-09:** Nhập `"   "` vào cả 3 ô `first-name`, `last-name`, `postal-code` rồi bấm `#continue` → chuyển sang `https://www.saucedemo.com/checkout-step-two.html` với `errorCount == 0`.
  - **TC-10:** Nhập chuỗi 255 ký tự `'a'` → `GetAttribute("value").Length == 255`, không bị cắt bớt và vẫn đi tiếp sang `checkout-step-two.html`.
- **Tôi phát hiện bằng cách nào (lời của tôi):** *(SV tự điền)* ____________________________________________________________

---

## Trường hợp 3: Code AI sinh gọi hàm chưa tồn tại và còn mã thừa (Phần C)

- **Prompt gây ra:** Prompt Phần C chỉ đính kèm `BasePage.cs` và `LoginPage.cs` (không đính kèm `InventoryPage.cs`), yêu cầu AI sinh `CartPage.cs` và `CartTests.cs`.
- **Đoạn trả lời sai (trích nguyên văn từ [C-prompt-va-code-ai-sinh.md](C-prompt-va-code-ai-sinh.md)):**
  - Trong `CartTests.cs`, AI gọi: `inventoryPage.ThemSanPhamVaoGio("sauce-labs-backpack")`, `inventoryPage.LaySoLuongBadgeGioHang()`, `inventoryPage.MoGioHang()`.
  - Trong `CartPage.cs`, AI khai báo `nutTiepTucMuaSam`, `nutThanhToan`, `TiepTucMuaSam()` không được sử dụng trong phạm vi bài test và dùng `driver.FindElements(danhSachItemTrongGio).Count` không qua cơ chế chờ.
- **Vì sao sai:** `InventoryPage.cs` hiện có trong repo chưa định nghĩa 3 phương thức mà `CartTests.cs` gọi (nếu dán nguyên văn sẽ lỗi biên dịch `CS1061`). Đồng thời `CartPage.cs` chứa phần tử thừa và hàm đếm không chờ.
- **Bằng chứng khách quan:** Kiểm tra trực tiếp file `FirstTest/Pages/InventoryPage.cs` trước khi chỉnh sửa và đối chiếu với checklist 6 điểm tại [C-thamdinh-checklist.md](C-thamdinh-checklist.md).
- **Tôi phát hiện bằng cách nào (lời của tôi):** *(SV tự điền)* ____________________________________________________________
