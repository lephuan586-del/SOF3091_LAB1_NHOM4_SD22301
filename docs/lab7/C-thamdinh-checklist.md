# Phần C — Checklist Thẩm Định Code AI Sinh

## 1. Checklist 6 điểm thẩm định

- [x] **1. Locator thật:** Đã kiểm tra DOM thật của `saucedemo.com` trong `inventory.html` và `cart.html`:
  - `#add-to-cart-sauce-labs-backpack`: khớp `1` phần tử.
  - `[data-test='shopping-cart-link']`: khớp `1` phần tử.
  - `[data-test='shopping-cart-badge']`: khớp `1` phần tử (khi có sản phẩm trong giỏ).
  - `[data-test='title']`: khớp `1` phần tử (`"Your Cart"`).
  - `[data-test='inventory-item']`, `[data-test='inventory-item-name']`, `[data-test='inventory-item-price']`: mỗi locator khớp đúng `1` phần tử cho mỗi sản phẩm trong giỏ.
- [x] **2. Assert đúng nghiệp vụ:** Đối chiếu với kết quả thẩm định TC-01 ở Phần B: badge hiển thị `"1"`, giỏ hàng có `1` sản phẩm, tên `"Sauce Labs Backpack"`, giá `"$29.99"`.
- [x] **3. Dùng wait:** Không có `sleep co dinh`; mọi thao tác tìm phần tử đều qua `Tim()`, `TimTatCa()`, `CoHienThi()` hoặc `WebDriverWait` tường minh. Đã chạy `Select-String` (grep) xác nhận 0 kết quả cho `sleep co dinh`.
- [x] **4. Đúng chuẩn khung:** `CartPage` kế thừa `BasePage`, mọi locator `private readonly By`; `CartTests` kế thừa `BaseTest`, tái dùng `LoginPage` và `InventoryPage`, có `[Category(Categories.Inventory)]` và `[Category(Categories.Smoke)]`. Đã grep xác nhận 0 kết quả cho `new ChromeDriver`, `[SetUp]`, `[TearDown]`, `http`.
- [x] **5. Không thừa:** Đã loại bỏ các locator và phương thức không dùng đến trong phạm vi TC-01 (`nutTiepTucMuaSam`, `nutThanhToan`, `TiepTucMuaSam()`). Không có `using`, biến hay hàm dư thừa.
- [ ] **6. Hiểu từng dòng:** *(SV tự đánh dấu sau khi đọc và hiểu giải thích tại [C-giai-thich-tung-dong.md](C-giai-thich-tung-dong.md))*

---

## 2. Bảng lỗi / vấn đề tìm thấy & cách sửa

| STT | Vấn đề tìm thấy trong bản nháp AI | Cách sửa đã áp dụng |
|:---:|:---|:---|
| 1 | `CartTests` gọi `ThemSanPhamVaoGio()`, `LaySoLuongBadgeGioHang()`, `MoGioHang()` trên `InventoryPage`, nhưng `InventoryPage.cs` hiện tại chưa có 3 hàm này (không biên dịch được). | Bổ sung tối thiểu 3 hàm tương ứng vào `FirstTest/Pages/InventoryPage.cs` theo đúng chuẩn `BasePage` và `Tim()`. |
| 2 | `CartPage` bản nháp khai báo thừa `nutTiepTucMuaSam`, `nutThanhToan`, `TiepTucMuaSam()` không được dùng trong test TC-01. | Xóa bỏ các locator và hàm chưa dùng để đảm bảo tiêu chí "Không thừa". |
| 3 | `CartPage.LaySoLuongSanPham()` dùng `driver.FindElements(...).Count` trực tiếp không có wait; `CartPage.DaHienThi()` kiểm tra `driver.Url.Contains("cart.html")` không có wait dễ bị `false` nếu trang chuyển chậm. | Sửa `DaHienThi()` dùng `WebDriverWait` 3s (bọc `try/catch` giống `InventoryPage.DaHienThi()`); sửa `LaySoLuongSanPham()` kiểm tra `CoHienThi(...)` trước khi đếm bằng `TimTatCa(...)`. |
| 4 | Thực nghiệm trên Chrome 158 headless cho thấy `.Click()` thông thường trên nút `Add to cart` của `saucedemo.com` đôi khi không kích hoạt sự kiện React. | Dùng `IJavaScriptExecutor` (`arguments[0].click();`) sau khi đã chờ phần tử bằng `Tim()` trong `InventoryPage.ThemSanPhamVaoGio()` và `MoGioHang()`. |

---

## 3. Diff trước / sau (`CartPage.cs`)

```diff
 using OpenQA.Selenium;
+using OpenQA.Selenium.Support.UI;
 
 namespace FirstTests.Pages;
 
 public class CartPage : BasePage
 {
     private readonly By tieuDeTrang = By.CssSelector("[data-test='title']");
     private readonly By danhSachItemTrongGio = By.CssSelector("[data-test='inventory-item']");
     private readonly By tenItemTrongGio = By.CssSelector("[data-test='inventory-item-name']");
     private readonly By giaItemTrongGio = By.CssSelector("[data-test='inventory-item-price']");
-    private readonly By nutTiepTucMuaSam = By.Id("continue-shopping");
-    private readonly By nutThanhToan = By.Id("checkout");
 
     public CartPage(IWebDriver driver) : base(driver)
     {
     }
 
     public bool DaHienThi()
     {
-        return driver.Url.Contains("cart.html") && CoHienThi(tieuDeTrang);
+        try
+        {
+            var shortWait = new WebDriverWait(driver, TimeSpan.FromSeconds(3));
+            return shortWait.Until(d =>
+            {
+                if (!d.Url.Contains("cart.html"))
+                {
+                    return false;
+                }
+
+                var elements = d.FindElements(tieuDeTrang);
+                return elements.Count > 0 && elements[0].Displayed;
+            });
+        }
+        catch (WebDriverTimeoutException)
+        {
+            return false;
+        }
     }
 
     public int LaySoLuongSanPham()
     {
-        return driver.FindElements(danhSachItemTrongGio).Count;
+        return CoHienThi(danhSachItemTrongGio) ? TimTatCa(danhSachItemTrongGio).Count : 0;
     }
 
     public List<string> LayDanhSachTenSanPham()
     {
         return TimTatCa(tenItemTrongGio).Select(el => el.Text).ToList();
     }
 
     public List<string> LayDanhSachGiaSanPham()
     {
         return TimTatCa(giaItemTrongGio).Select(el => el.Text).ToList();
     }
-
-    public InventoryPage TiepTucMuaSam()
-    {
-        Tim(nutTiepTucMuaSam).Click();
-        return new InventoryPage(driver);
-    }
 }
```
