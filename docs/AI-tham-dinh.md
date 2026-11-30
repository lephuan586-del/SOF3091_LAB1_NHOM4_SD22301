# Trang thẩm định việc sử dụng AI (Lab 7 & Lab 8)

Tài liệu này tổng hợp trung thực quá trình sử dụng công cụ AI (Google Gemini / Antigravity) trong dự án kiểm thử tự động Selenium C# / NUnit trên `saucedemo.com`, dựa trên các bằng chứng thực nghiệm đã lưu tại `docs/lab7/`.

---

## 1. Các công việc đã nhờ AI hỗ trợ

1. **Sinh dữ liệu kiểm thử đăng nhập (`FirstTest/Data/ai_generated_users.json`):** Tạo danh sách bộ dữ liệu biên/âm tính để tham chiếu bổ sung vào `Data/users.json`.
2. **Sinh bộ test case giỏ hàng & thanh toán (`docs/lab7/A-prompt-va-testcase.md`):** Dùng prompt 4 thành phần (Vai trò, Ngữ cảnh framework + mã nguồn `LoginPage.cs`, Yêu cầu rõ 5 ca thường + 5 ca biên + 4 ca lỗi) để sinh 15 test case (`TC-01` đến `TC-15`).
3. **Sinh mã nguồn Page Object & Test (`docs/lab7/C-prompt-va-code-ai-sinh.md`):** Sinh `CartPage.cs` và `CartTests.cs` theo chuẩn POM của dự án.
4. **Hỗ trợ chẩn đoán lỗi (Debug) (`docs/lab7/D-debug-co-ai.md`):** Phân tích log lỗi và đề xuất nguyên nhân/cách sửa trong bài thực hành debug có AI.
5. **Tổng hợp tài liệu & kiểm chứng CI/CD (Lab 8):** Hỗ trợ hoàn thiện workflow CI, mở rộng ca kiểm thử (Giỏ hàng, Thanh toán, Menu/Đăng xuất) và chuẩn hóa tài liệu `README.md`.

---

## 2. Prompt sinh ca kiểm thử & Bảng chọn lọc GIỮ / BỎ / SỬA

- **Prompt đầy đủ (4 thành phần):** xem chi tiết tại [`docs/lab7/A-prompt-va-testcase.md`](lab7/A-prompt-va-testcase.md).
- **Bảng thẩm định toàn bộ 15 ca trên DOM thực tế của `saucedemo.com`:** xem chi tiết tại [`docs/lab7/B-tham-dinh-testcase.md`](lab7/B-tham-dinh-testcase.md).

**Tóm tắt kết quả chọn lọc (15 ca):**
- **10 GIỮ (`TC-01`..`TC-06`, `TC-11`..`TC-14`):** Khớp 100% DOM, locator, phép tính thuế 8% và thông báo lỗi thật (`"Error: First Name is required"`, `"Error: Last Name is required"`, `"Error: Postal Code is required"`). Các ca này đã được hiện thực hóa thành test tự động trong `CartTests.cs` và `CheckoutTests.cs`.
- **1 SỬA (`TC-07`):** AI kỳ vọng giỏ rỗng bị chặn thanh toán; thực tế `saucedemo.com` vẫn cho bấm `#checkout` và chuyển sang `checkout-step-one.html` (đã ghi nhận hành vi thật).
- **4 BỎ (`TC-08`, `TC-09`, `TC-10`, `TC-15`):** Không tồn tại trên `saucedemo.com` hoặc kỳ vọng sai quy tắc kiểm tra dữ liệu.

---

## 3. Những chỗ đã bắt được AI làm sai (có bằng chứng thực tế)

Chi tiết bằng chứng xem tại [`docs/lab7/E-ai-lam-sai.md`](lab7/E-ai-lam-sai.md) và [`docs/lab7/C-thamdinh-checklist.md`](lab7/C-thamdinh-checklist.md):

1. **AI "ảo giác" tính năng không có trên hệ thống (`TC-08`, `TC-15`):**
   - AI đề xuất kiểm thử ô nhập số lượng (`input[type='number']`) và ô nhập mã giảm giá/thẻ thanh toán (`Promo/Coupon`).
   - **Bằng chứng:** Kiểm tra DOM thật trên `saucedemo.com` trả về `Count == 0` cho cả ô chỉnh số lượng (`[data-test='item-quantity']` là thẻ `<div>` tĩnh `"1"`) lẫn ô mã giảm giá/thẻ thanh toán.
2. **AI suy diễn sai quy tắc validation (`TC-07`, `TC-09`, `TC-10`):**
   - AI giả định hệ thống chặn giỏ rỗng, `trim()` khoảng trắng `"   "` và giới hạn 50 ký tự.
   - **Bằng chứng:** Chạy thật trên `saucedemo.com` cho thấy trang không báo lỗi khi bấm Checkout ở giỏ rỗng, không `trim()` chuỗi `"   "` (vẫn cho sang `checkout-step-two.html`), và nhận đủ 255 ký tự `'a'` mà không cắt.
3. **Code AI sinh gọi hàm chưa tồn tại và có mã thừa (Phần C Lab 7):**
   - Trong lần sinh `CartTests.cs` đầu tiên (khi prompt chỉ đính kèm `BasePage.cs` và `LoginPage.cs`, thiếu `InventoryPage.cs`), AI gọi `ThemSanPhamVaoGio`, `LaySoLuongBadgeGioHang`, `MoGioHang` chưa có trong `InventoryPage.cs` (gây lỗi biên dịch `CS1061` nếu không bổ sung), và tạo biến/hàm thừa trong `CartPage.cs` kèm `FindElements` không chờ.
   - **Cách xử lý:** Bổ sung đầy đủ các hàm còn thiếu vào `InventoryPage.cs`, bỏ mã thừa và chuẩn hóa hàm đếm qua `CoHienThi`/`TimTatCa` theo checklist 6 điểm.

---

## 4. Thẩm định README

*(Sẽ được cập nhật ở Bước 6 sau khi hoàn thành `README.md` và kiểm chứng toàn bộ lệnh chạy trên thư mục clone mới.)*
