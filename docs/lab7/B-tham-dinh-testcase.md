# Phần B — Chọn lọc & Thẩm định Test Case (GIỮ / BỎ / SỬA)

- **Phương pháp thẩm định:** Viết script kiểm thử tạm chạy trực tiếp trên `https://www.saucedemo.com` (Chrome Headless) để kiểm tra DOM thực tế (số lượng phần tử khớp locator), thông báo lỗi, URL chuyển hướng và giá trị tính toán cho toàn bộ 15 ca do AI đề xuất ở Phần A.
- **Tổng hợp kết quả:** **10 GIỮ** | **1 SỬA** | **4 BỎ** (Tổng: 15 ca).

---

## 1. Bảng phân loại toàn bộ test case

| Mã | Kết luận | Hành vi thật quan sát được trên `saucedemo.com` | Lý do |
|:---|:---:|:---|:---|
| TC-01 | **GIỮ** | Nhấn `#add-to-cart-sauce-labs-backpack` (1 phần tử) → nút đổi thành `#remove-sauce-labs-backpack` (`"Remove"`), badge `[data-test='shopping-cart-badge']` hiện `"1"`. Vào Cart (`cart.html`) thấy `Sauce Labs Backpack` giá `$29.99`. | Hành vi và locator khớp hoàn toàn thực tế. |
| TC-02 | **GIỮ** | Thêm `Sauce Labs Backpack` và `Sauce Labs Bike Light` → badge hiện `"2"`, trang Cart liệt kê đủ 2 `[data-test='inventory-item']` với tên và giá `$29.99`, `$9.99`. | Khớp thực tế. |
| TC-03 | **GIỮ** | Nhấn `#remove-sauce-labs-bike-light` tại Cart → số item giảm từ 2 xuống 1, badge cập nhật còn `"1"`. | Khớp thực tế. |
| TC-04 | **GIỮ** | Nhấn `#continue-shopping` tại Cart → URL quay về `https://www.saucedemo.com/inventory.html`, badge `"1"` vẫn giữ nguyên. | Khớp thực tế. |
| TC-05 | **GIỮ** | Nhấn `#checkout` → nhập `first-name`, `last-name`, `postal-code` → nhấn `#continue` → sang `checkout-step-two.html` có `[data-test='subtotal-label']`, `[data-test='tax-label']`, `[data-test='total-label']` → nhấn `#finish` → sang `checkout-complete.html` có `[data-test='complete-header']` = `"Thank you for your order!"`. | Khớp thực tế. |
| TC-06 | **GIỮ** | Ở `checkout-complete.html`, nhấn `#back-to-products` (nút "Back Home") → quay về `inventory.html`, `[data-test='shopping-cart-badge']` có `Count == 0`. | Khớp thực tế. |
| TC-07 | **SỬA** | Mở Cart khi giỏ rỗng: nút `#checkout` vẫn bật (`Enabled == true`), bấm vào không hiện `[data-test='error']` (`Count == 0`) mà chuyển thẳng sang `https://www.saucedemo.com/checkout-step-one.html`. | AI kỳ vọng hệ thống chặn thanh toán giỏ rỗng. **Sửa thành:** ghi nhận hành vi thực tế của `saucedemo.com` là vẫn cho phép điều hướng sang `checkout-step-one.html` khi giỏ rỗng, đổi Assert thành kiểm tra URL chuyển sang `checkout-step-one.html` (hoặc đánh dấu đây là hạn chế nghiệp vụ của site demo). |
| TC-08 | **BỎ** | Trong `cart.html`, phần tử `[data-test='item-quantity']` là thẻ `<div>` tĩnh hiển thị `"1"`. Không tồn tại `input` chỉnh số lượng (`input[type='number'], input.cart_quantity` có `Count == 0`). | Tính năng không tồn tại trên `saucedemo.com`. |
| TC-09 | **BỎ** | Nhập `"   "` (3 khoảng trắng) vào `first-name`, `last-name`, `postal-code` rồi nhấn `#continue` → hệ thống KHÔNG `trim()`, không báo lỗi (`errorCount == 0`), cho đi tiếp sang `checkout-step-two.html`. | Kỳ vọng của AI sai hoàn toàn với hành vi thật của site (`saucedemo.com` chỉ kiểm tra `length === 0`, không kiểm tra khoảng trắng). |
| TC-10 | **BỎ** | Nhập chuỗi 255 ký tự `'a'` vào `first-name`, `last-name`, `postal-code` → ô input nhận đủ `255` ký tự (không có `maxlength`), nhấn `#continue` đi tiếp sang `checkout-step-two.html` không báo lỗi. | Kỳ vọng và Assert của AI (`Length <= 50`) sai so với thực tế; site không giới hạn độ dài chuỗi nhập. |
| TC-11 | **GIỮ** | Thêm toàn bộ 6 sản phẩm → badge hiện `"6"`; sang `checkout-step-two.html` hiển thị `Item total: $129.94 | Tax: $10.40 | Total: $140.34`. | Khớp thực tế, phép tính cộng và thuế 8% chính xác. |
| TC-12 | **GIỮ** | Để trống `first-name`, nhập `last-name="Le"`, `postal-code="70000"`, nhấn `#continue` → `[data-test='error']` hiển thị `"Error: First Name is required"`. | Khớp thực tế từng ký tự. |
| TC-13 | **GIỮ** | Nhập `first-name="An"`, để trống `last-name`, nhập `postal-code="70000"`, nhấn `#continue` → `[data-test='error']` hiển thị `"Error: Last Name is required"`. | Khớp thực tế từng ký tự. |
| TC-14 | **GIỮ** | Nhập `first-name="An"`, `last-name="Le"`, để trống `postal-code`, nhấn `#continue` → `[data-test='error']` hiển thị `"Error: Postal Code is required"`. | Khớp thực tế từng ký tự. |
| TC-15 | **BỎ** | Trên `checkout-step-one.html` và `checkout-step-two.html` hoàn toàn không có ô nhập mã giảm giá (Promo/Coupon) hay form nhập thẻ thanh toán (`Count == 0`). Trang Overview chỉ hiển thị text tĩnh `SauceCard #31337`. | AI tự suy diễn từ các website thương mại điện tử thông thường; tính năng không tồn tại trên `saucedemo.com`. |

---

## 2. Giải thích chi tiết các ca BỎ (4 ca)

1. **TC-08 (Thay đổi số lượng Quantity trong giỏ thành 0 / 99):**
   - **Lý do bỏ:** `saucedemo.com` thiết kế số lượng mỗi mặt hàng trong giỏ là cố định `1` (thẻ `<div class="cart_quantity" data-test="item-quantity">1</div>`), không có ô `<input>` hay nút tăng/giảm số lượng. Việc viết test tự động tìm ô nhập số lượng sẽ luôn thất bại với `NoSuchElementException`.
2. **TC-09 (Nhập chỉ khoảng trắng `"   "` vào các trường Checkout):**
   - **Lý do bỏ:** AI suy diễn theo chuẩn validation phổ biến (tự động `trim()` khoảng trắng trước khi kiểm tra rỗng). Thực tế chạy trên `saucedemo.com` cho thấy trang chỉ kiểm tra chuỗi có độ dài bằng 0 hay không; nhập `"   "` vẫn đi qua được `checkout-step-two.html` mà không hiện lỗi.
3. **TC-10 (Nhập chuỗi 255 ký tự để kiểm tra giới hạn `<= 50` ký tự):**
   - **Lý do bỏ:** Kiểm tra DOM thực tế cho thấy các ô `first-name`, `last-name`, `postal-code` không có thuộc tính `maxlength` và JavaScript của trang cũng không chặn độ dài. Kết quả đo thực tế sau khi `SendKeys` chuỗi 255 ký tự `'a'` là `value.Length == 255` và vẫn chuyển sang bước tiếp theo bình thường.
4. **TC-15 (Nhập mã giảm giá / số thẻ thanh toán sai định dạng):**
   - **Lý do bỏ:** Trang demo `saucedemo.com` không có chức năng áp dụng mã giảm giá (Coupon/Promo) và không có form nhập thông tin thẻ tín dụng (chỉ hiển thị thông tin thanh toán giả lập tĩnh `SauceCard #31337`). Đây là trường hợp điển hình AI "ảo giác" tính năng dựa trên kinh nghiệm chung thay vì hệ thống thực tế.
