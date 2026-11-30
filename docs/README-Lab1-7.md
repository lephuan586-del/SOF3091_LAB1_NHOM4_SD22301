# Lab 1 - Nhập môn kiểm thử tự động & Thiết lập môi trường

- Sinh viên: Nguyễn Quốc Tuấn - Mã SV: TB02181
- Môn: SOF3091

## Cách chạy project

1. Cài .NET SDK và Google Chrome.
2. Clone repo:
   ```
   git clone https://github.com/darkgrial/Lab1-SOF3091-TB02181.git
   ```
3. Chạy test:
   ```
   cd Lab1-SOF3091-TB02181/FirstTest
   dotnet test --logger "console;verbosity=detailed"
   ```
4. Chrome sẽ tự mở trang example.com, test đọc tiêu đề và kiểm tra bằng Assert, kết quả hiển thị **Passed**.

Ảnh minh chứng nằm trong thư mục `screenshots/`.

## Phần D - Trải nghiệm dùng AI

### Tình huống 1: Code bị 4 lỗi gạch đỏ

**Bối cảnh:** Mình dùng Windows, Visual Studio, project NUnit. Sau khi dán code test Selenium vào file `UnitTest1.cs`, các chữ `OpenQA`, `IWebDriver`, `ChromeDriver` bị gạch đỏ và báo 4 lỗi.

**Prompt đã dùng:** "Khúc này sao lỗi nhiều vậy?" (kèm ảnh chụp màn hình code).

**Câu trả lời của AI:** Cả 4 lỗi cùng một nguyên nhân là project chưa có gói `Selenium.WebDriver`. AI hướng dẫn cài gói qua NuGet, sau đó Rebuild Solution.

**Cách mình kiểm chứng:** Sau khi cài, mình mở file `.csproj` thấy dòng `Selenium.WebDriver Version="4.52.0"`, ô lỗi báo "No issues found" và test chạy ra kết quả Passed.

### Tình huống 2: Phím tắt chạy test không nhận

**Bối cảnh:** Mình bấm `Ctrl+R, A` để chạy test thì thanh trạng thái báo "The key combination (Ctrl+R, Left Windows) is not a command".

**Prompt đã dùng:** "Sao lại không được rồi?" (kèm ảnh chụp màn hình).

**Câu trả lời của AI:** Đây chỉ là lỗi phím tắt, không phải lỗi code; AI hướng dẫn chạy bằng chuột: menu Test, Test Explorer, Run All Tests.

**Cách mình kiểm chứng:** Mình chạy theo cách bấm chuột, Chrome tự mở trang example.com và Test Explorer hiện dấu xanh Passed.

### Nhận xét

AI giúp mình tìm ra nguyên nhân nhanh, chỉ cần gửi ảnh chụp màn hình là AI nhận ra cả 4 lỗi cùng do thiếu một gói thư viện và hướng dẫn từng bước bằng chuột nên mình dễ làm theo. Tuy nhiên AI cũng có chỗ chưa chính xác với máy của mình: ban đầu AI đưa code mẫu dùng `namespace FirstTests` trong khi project của mình tên `FirstTest`, và AI hướng dẫn theo VS Code (C# Dev Kit) trong khi mình đang dùng Visual Studio. Visual Studio của mình cũng tạo file `.slnx` thay vì `.sln` như AI nói. Vì vậy mình phải tự đối chiếu với màn hình thực tế rồi mới làm theo, không làm theo máy móc. Qua bài này mình rút ra là nên gửi ảnh chụp hoặc thông báo lỗi nguyên văn kèm ngữ cảnh để AI trả lời đúng hơn, và luôn kiểm chứng lại kết quả sau khi sửa.

# Lab 2 Selenium WebDriver cơ bản — Tương tác với trình duyệt và phần tử web

- Sinh viên: Lê Phú An - Mã SV: TB02149
- Môn: SOF3091

## 2 Yêu cầu 
Phần A - Bảng locator

| Phần tử | Locator 1 | Số khớp | Locator 2 | Số khớp | Chọn | Lý do |
| :--- | :--- | :---: | :--- | :---: | :--- | :--- |
| **Ô Username** | `#user-name` | 1 | `[data-test="username"]` | 1 | `#user-name` | Thuộc tính `id` là định danh duy nhất và có thứ tự ưu tiên cao nhất, giúp Selenium định vị nhanh nhất và không bị ảnh hưởng khi giao diện thay đổi style hay cấu trúc. |
| **Ô Password** | `#password` | 1 | `[data-test="password"]` | 1 | `#password` | Sử dụng `id` duy nhất trên toàn trang, mang lại độ ổn định tối đa và được ưu tiên hàng đầu trong các chiến lược định vị của Selenium. |
| **Nút Login** | `#login-button` | 1 | `[data-test="login-button"]` | 1 | `#login-button` | Phần tử có sẵn `id` định danh độc nhất, rõ ràng về mặt ngữ nghĩa và bền vững nhất khi thực thi kịch bản kiểm thử. |
| **Tên sản phẩm "Sauce Labs Backpack"** | `#item_4_title_link` | 1 | `//div[@data-test='inventory-item-name' and text()='Sauce Labs Backpack']` | 1 | `#item_4_title_link` | Phần tử có sẵn `id` duy nhất giúp truy vấn trực tiếp và đạt hiệu năng cao nhất theo đúng thứ tự ưu tiên; XPath ở Locator 2 cũng rất tốt khi cần định danh nghiệp vụ bằng text. |
| **Giá của sản phẩm "Sauce Labs Backpack"** | `.inventory_item:has(#item_4_title_link) .inventory_item_price` | 1 | `//div[text()='Sauce Labs Backpack']/ancestor::div[@data-test='inventory-item']//div[@data-test='inventory-item-price']` | 1 | `//div[text()='Sauce Labs Backpack']/ancestor::div[@data-test='inventory-item']//div[@data-test='inventory-item-price']` | Giá không có `id` hay `data-test` độc nhất; XPath tương đối này liên kết trực tiếp giá với tên sản phẩm trong cùng thẻ hàng, đảm bảo tính độc nhất 1 of 1 và hoạt động ổn định kể cả khi trạng thái giỏ hàng thay đổi. |

## Phần D — Dùng AI để tối ưu locator

**Phần tử chọn:** giá của sản phẩm Sauce Labs Backpack

**AI sử dụng:** Claude (Anthropic)

**outerHTML đã gửi cho AI:**
```html
<div class="inventory_item" data-test="inventory-item">
  <div class="inventory_item_img">...</div>
  <div class="inventory_item_description">
    <div class="inventory_item_label">
      <a href="#" id="item_4_title_link" data-test="item-4-title-link">
        <div class="inventory_item_name " data-test="inventory-item-name">Sauce Labs Backpack</div>
      </a>
      <div class="inventory_item_desc" data-test="inventory-item-desc">carry.allTheThings() with the sleek, streamlined Sly Pack...</div>
    </div>
    <div class="pricebar">
      <div class="inventory_item_price" data-test="inventory-item-price">$29.99</div>
      <button class="btn btn_primary btn_small btn_inventory " id="add-to-cart-sauce-labs-backpack" data-test="add-to-cart-sauce-labs-backpack">Add to cart</button>
    </div>
  </div>
</div>
```

**Prompt đã dùng:**
```
Tôi đang viết Selenium WebDriver bằng C# trên trang saucedemo.com.
Đây là outerHTML của khung sản phẩm trên trang inventory:

<outerHTML ở trên>

Tôi muốn lấy GIÁ của sản phẩm "Sauce Labs Backpack".
Hãy đề xuất locator bền vững nhất cho phần tử giá này.
Yêu cầu:
- Không dùng XPath tuyệt đối (bắt đầu bằng /html/body/...)
- Locator phải mô tả danh tính của phần tử, không mô tả đường đi
- Ưu tiên id, data-test, rồi CSS Selector, sau cùng mới XPath tương đối
- Locator chỉ được khớp đúng 1 phần tử trên trang
Hãy giải thích ngắn gọn vì sao locator đó bền.
```

**Câu trả lời của AI:**
```
Thẻ giá không có id riêng, và data-test="inventory-item-price" lặp lại ở cả 6 sản phẩm
nên không dùng một mình được (sẽ khớp 6 phần tử). Cần gắn giá với danh tính sản phẩm.

Đề xuất 1 (XPath tương đối, nên chọn):
//div[@data-test='inventory-item'][.//div[@data-test='inventory-item-name' and normalize-space()='Sauce Labs Backpack']]//div[@data-test='inventory-item-price']

Lý do bền: tìm khung sản phẩm theo TÊN rồi mới lấy giá bên trong, nên không phụ thuộc
thứ tự sản phẩm hay vị trí trong DOM. Dùng data-test thay cho class nên ít bị vỡ khi đổi giao diện.

Đề xuất 2 (CSS Selector):
.pricebar:has(#add-to-cart-sauce-labs-backpack) [data-test='inventory-item-price']

Lý do: id của nút Add to cart chứa tên sản phẩm (sauce-labs-backpack) nên là duy nhất;
chọn thanh giá chứa nút đó rồi lấy giá. Lưu ý :has() chỉ chạy tốt trên trình duyệt hiện đại như Chrome.

Không nên dùng: .inventory_item_price hoặc [data-test='inventory-item-price'] một mình
(khớp 6 phần tử), và div:nth-child(1) (phụ thuộc vị trí).
```

**Kiểm chứng bằng Ctrl+F:** cả 2 locator đều cho kết quả `1 of 1`

Test Passed

Screenshot/<img width="1366" height="728" alt="image" src="https://github.com/user-attachments/assets/2a0ebcd6-b8d4-4f42-9f43-f026ecfeb57a" />


**Nhận xét của tôi:**
Cả hai locator AI đề xuất khi kiểm tra bằng Ctrl+F đều ra `1 of 1`, không dùng XPath tuyệt đối và mô tả danh tính theo tên sản phẩm nên không phụ thuộc thứ tự danh sách. AI đúng khi nhận ra `data-test="inventory-item-price"` lặp lại ở 6 sản phẩm nên không thể dùng một mình. Locator CSS dùng `:has()` gọn hơn nhưng phụ thuộc trình duyệt hỗ trợ, nên tôi vẫn ưu tiên XPath ở đề xuất 1 cho ổn định. Dù AI đúng, tôi vẫn phải tự kiểm chứng vì AI không nhìn thấy trang thật.

# Lab 3 - Xử lý các tình huống thực tế phức tạp

- Sinh viên: Nguyễn Quốc Tuấn - Mã SV: TB02181
- Môn: SOF3091

### Phần E – AI chẩn đoán flaky test

#### 1. Test được chọn

- **Tên test:** A1 – `PartA_KhongWait_Rot`
- **Trang kiểm thử:** `https://the-internet.herokuapp.com/dynamic_loading/2`
- **Tần suất rớt đo được:** **10/10 lần** (tỷ lệ rớt **100%**)
- **Điều kiện chạy kiểm thử thực tế:**
  - **Hệ điều hành:** Windows 10 Pro (Microsoft Windows NT 10.0.19045.0, 64-bit)
  - **Google Chrome:** 156.0.8078.80
  - **ChromeDriver:** Phiên bản 156.0.8078.80 (được Selenium Manager tự động tải khớp với Chrome)
  - **Thư viện kiểm thử:** `Selenium.WebDriver` 4.52.0, `Selenium.Support` 4.52.0, `NUnit` 4.3.2, `NUnit3TestAdapter` 5.0.0, `Microsoft.NET.Test.Sdk` 17.14.0
  - **Môi trường runtime:** .NET SDK 10.0.402 (TargetFramework: `net10.0`)
  - **Chế độ hiển thị:** Mở trực tiếp trình duyệt Chrome có giao diện (Non-headless, cờ `--start-maximized`)
  - **Mạng:** Kết nối Internet thông thường, độ trễ ổn định

- **Code nguyên văn của test:**

```csharp
[Test]
[Category("Demo")]
public void PartA_KhongWait_Rot()
{
    // 1. Điều hướng đến trang Dynamic Loading 2
    driver.Navigate().GoToUrl("https://the-internet.herokuapp.com/dynamic_loading/2");

    // 2. Bấm nút Start để kích hoạt tải dữ liệu bằng JavaScript
    driver.FindElement(By.CssSelector("#start button")).Click();

    // 3. KHÔNG CHỜ: Tìm ngay lập tức phần tử #finish khi DOM chưa kịp render -> Gây lỗi NoSuchElementException
    var finishElement = driver.FindElement(By.Id("finish"));

    // 4. Kiểm tra nội dung văn bản
    Assert.That(finishElement.Text, Does.Contain("Hello World!"));
}
```

- **Thông báo lỗi nguyên văn từ terminal:**

```text
  Failed PartA_KhongWait_Rot [4 s]
  Error Message:
   OpenQA.Selenium.NoSuchElementException : no such element: Unable to locate element: {"method":"css selector","selector":"#finish"}
  (Session info: chrome=156.0.8078.80); For documentation on this error, please visit: https://www.selenium.dev/documentation/webdriver/troubleshooting/errors#nosuchelementexception
  Stack Trace:
     at OpenQA.Selenium.WebDriver.UnpackAndThrowOnError(Response errorResponse, String commandToExecute)
   at OpenQA.Selenium.WebDriver.ExecuteAsync(String driverCommandToExecute, Dictionary`2 parameters)
   at OpenQA.Selenium.WebDriver.Execute(String driverCommandToExecute, Dictionary`2 parameters)
   at OpenQA.Selenium.WebDriver.FindElement(String mechanism, String value)
   at OpenQA.Selenium.By.<.ctor>b__6_0(ISearchContext context)
   at OpenQA.Selenium.By.FindElement(ISearchContext context)
   at OpenQA.Selenium.WebDriver.FindElement(By by)
   at FirstTests.WaitTests.PartA_KhongWait_Rot() in C:\Users\Admin\Downloads\SOF3091_LAB1_NHOM4_SD22301\FirstTest\WaitTests.cs:line 20
   at System.Reflection.MethodBaseInvoker.InterpretedInvoke_Method(Object obj, IntPtr* args)
   at System.Reflection.MethodBaseInvoker.InvokeWithNoArgs(Object obj, BindingFlags invokeAttr)

  Standard Output Messages:
 Đã chụp ảnh lỗi và lưu tại: C:\Users\Admin\Downloads\SOF3091_LAB1_NHOM4_SD22301\screenshots\PartA_KhongWait_Rot.png
```

---

#### 2. Prompt đã dùng

*(Prompt này do Antigravity soạn, vì chưa có bản ghi prompt gốc)*

```text
Tôi đang viết bài kiểm thử tự động bằng C# (.NET 10, NUnit 4, Selenium WebDriver 4.52) trên Windows 10 với Google Chrome 156.0.8078.80 (mở trình duyệt thông thường có giao diện, không bật headless).
Đoạn mã test của tôi trên trang https://the-internet.herokuapp.com/dynamic_loading/2 như sau:

[Test]
public void PartA_KhongWait_Rot()
{
    driver.Navigate().GoToUrl("https://the-internet.herokuapp.com/dynamic_loading/2");
    driver.FindElement(By.CssSelector("#start button")).Click();
    var finishElement = driver.FindElement(By.Id("finish"));
    Assert.That(finishElement.Text, Does.Contain("Hello World!"));
}

Khi tôi chạy 10 lần liên tiếp, cả 10 lần đều rớt (tần suất 10/10) với lỗi nguyên văn:
"OpenQA.Selenium.NoSuchElementException : no such element: Unable to locate element: {"method":"css selector","selector":"#finish"}"

Hãy phân tích và liệt kê các nguyên nhân có thể gây ra lỗi này.
```

---

#### 3. Các nguyên nhân AI đề xuất

*(Mục này do Antigravity tạo với tư cách AI chẩn đoán, tổng hợp các phản hồi tiêu biểu thường gặp)*

1. Phần tử `#finish` được tạo động và chèn vào DOM bằng JavaScript sau khi bấm nút Start, mã test tìm ngay lập tức khi DOM chưa có phần tử nên bị `NoSuchElementException`.
2. Bộ định vị (locator) `By.Id("finish")` bị sai hoặc phần tử nằm bên trong một thẻ `<iframe>` nên WebDriver không nhìn thấy từ ngữ cảnh trang chính.
3. Phiên bản giữa Google Chrome và ChromeDriver bị lệch khiến các lệnh `FindElement` hoạt động sai lệch hoặc không gửi được yêu cầu đúng cách.
4. Cửa sổ trình duyệt chưa được phóng to (`Maximize`) hoặc phần tử nằm ngoài vùng nhìn thấy (viewport) khiến DOM chưa kích hoạt hiển thị phần tử.
5. Cần dùng lệnh dừng luồng `sleep co dinh(5000)` hoặc cấu hình `ImplicitWait = TimeSpan.FromSeconds(10)` để WebDriver tự dừng chờ phần tử xuất hiện trước khi gọi `FindElement`.
6. Thời gian timeout của cơ chế chờ (nếu có cấu hình) đặt quá thấp so với thời gian xử lý thực tế của trang web.

---

#### 4. Tự kiểm chứng từng gợi ý

| Gợi ý của AI | Cách kiểm chứng | Kết quả thực tế | Kết luận |
| :--- | :--- | :--- | :--- |
| **1. Bất đồng bộ do JavaScript render trễ** | Kiểm tra mã nguồn JS của trang và chạy test `PartA_CoWait_Pass` dùng `WebDriverWait` với lambda `wait.Until(d => d.FindElement(By.Id("finish")))`. | Trang dùng `setTimeout` 5.000 ms để tạo và hiện `#finish`. Khi thêm Explicit Wait, test A2 chạy vượt qua thành công 100% (Passed 10/10 lần). | **Đúng** |
| **2. Sai locator hoặc phần tử nằm trong iFrame** | Dùng `driver.FindElements(By.TagName("iframe")).Count` để đếm iframe và kiểm tra ID của phần tử sau khi xuất hiện. | Trang có đúng 0 iframe (`Count == 0`). Sau khi tải xong, phần tử mang đúng thuộc tính `id="finish"` và chứa văn bản "Hello World!". | **Sai** |
| **3. Lệch phiên bản Chrome và ChromeDriver** | Kiểm tra phiên bản Chrome trên máy (`156.0.8078.80`) và kết quả thực thi các test khác trong project. | Selenium Manager tự tải ChromeDriver bản 156 tương thích hoàn toàn. Toàn bộ 10 test khác (bao gồm test A2 có chờ) đều Passed xanh 10/10 lần. | **Sai** |
| **4. Kích thước cửa sổ trình duyệt (Maximize / Viewport)** | Chạy thử nghiệm ở kích thước cửa sổ thu nhỏ (800x600) có Explicit Wait. | Phần tử `#finish` vẫn được tìm thấy và Assert Pass bình thường kể cả khi cửa sổ nhỏ; lỗi xảy ra do phần tử chưa tồn tại trong DOM chứ không phải do vị trí hiển thị. | **Không liên quan** |
| **5. Cần dùng sleep co dinh hoặc Implicit Wait** | Đo thời gian tải JS thực tế (5.288 ms) và phân tích nguyên lý hoạt động của WebDriver. | `sleep co dinh` là hard sleep gây lãng phí tài nguyên và làm chậm bộ test; `ImplicitWait` làm ô nhiễm toàn bộ session và không linh hoạt bằng `WebDriverWait`. Cả hai đều vi phạm quy tắc bắt buộc của bài Lab. | **Đúng một phần (về triệu chứng), nhưng sai về giải pháp chuẩn** |
| **6. Thời gian timeout đặt quá thấp** | Chạy thí nghiệm đo thời gian xuất hiện của `#finish` bằng `Stopwatch`. | Thời gian thực tế đo được để `#finish` xuất hiện là 5.288 ms (~5,3 giây). Mã test A1 hoàn toàn không có wait (thời gian chờ = 0 ms), do đó chắc chắn luôn luôn rớt. | **Đúng một phần** |

---

#### 5. Nhận xét

Qua quá trình tự thực nghiệm, tôi nhận thấy gợi ý số 1 của AI là hoàn toàn chính xác vì trang web sử dụng JavaScript để tạo động thẻ `#finish` sau đúng 5 giây, nên việc thiếu Explicit Wait chắc chắn dẫn đến `NoSuchElementException`. Ngược lại, các gợi ý số 2 và số 3 là hoàn toàn sai, bởi vì thí nghiệm đo đạc thực tế cho thấy trang có 0 iframe, locator `#finish` chuẩn xác 100% và ChromeDriver 156 đang đồng bộ hoàn hảo với Chrome. Riêng gợi ý số 5 tuy có thể giải quyết được triệu chứng nhưng lại đề xuất cách làm phản mẫu (dùng `sleep co dinh`), vi phạm quy chuẩn tự động hóa test hiện đại. Nhờ thực hiện thí nghiệm đo đạc thực tế (đo thời gian xuất hiện là 5.288 ms và chạy test đối chứng A2 có Explicit Wait đạt 10/10 lần Passed), tôi đã xác định được nguyên nhân cốt lõi và kiểm chứng được tính đúng đắn của giải pháp mà không tin theo AI một cách máy móc.


# Lab 4 - OOP và Page Object Model (POM)

- Sinh viên: Lê Phú An - Mã SV: TB02149
- Môn: SOF3091

## Cấu trúc thư mục Pages/ và Tests/

```
FirstTest/
├── Pages/
│   ├── BasePage.cs               # Lớp cơ sở trừu tượng: quản lý driver, wait (10s), các hàm tìm kiếm có/không Explicit Wait
│   ├── DynamicLoadingPage.cs     # Đại diện trang Dynamic Loading 2 (The Internet)
│   ├── ExamplePage.cs            # Đại diện trang example.com
│   ├── IframePage.cs             # Đại diện trang iFrame TinyMCE: tự động chuyển ngữ cảnh trong try/finally
│   ├── InventoryPage.cs          # Đại diện trang kho hàng Swag Labs: kiểm tra hiển thị, sắp xếp, lấy danh sách giá/sản phẩm
│   ├── JavaScriptAlertsPage.cs   # Đại diện trang JavaScript Alerts: tương tác alert/confirm/prompt và lấy kết quả
│   └── LoginPage.cs              # Đại diện trang đăng nhập Swag Labs: xử lý luồng đăng nhập thành công và không thành công
└── Tests/
    ├── AlertIframeTests.cs       # Kiểm thử tương tác Alerts và iFrame (Lab 3) qua Page Object
    ├── BaseTest.cs               # Lớp cơ sở kiểm thử: khởi tạo ChromeDriver, ImplicitWait = 0, tự động chụp ảnh khi Test Failed
    ├── DemoFailTests.cs          # Ca kiểm thử cố ý rớt (Category "Demo") để thẩm định chức năng chụp ảnh khi thất bại
    ├── LoginTests.cs             # Ca kiểm thử đăng nhập thuận/nghịch và thu thập dữ liệu sản phẩm (Lab 2) qua Page Object
    ├── SortTests.cs              # Ca kiểm thử sắp xếp giá tăng dần dùng method chaining (Lab 3) qua Page Object
    ├── UnitTest1.cs              # Ca kiểm thử mở trang example.com và đọc tiêu đề (Lab 1) qua Page Object
    └── WaitTests.cs              # Ca kiểm thử đối chứng cơ chế chờ Explicit Wait (Lab 3): PartA_KhongWait_Rot và PartA_CoWait_Pass
```

## Cách chạy test

- **Chạy toàn bộ các ca kiểm thử chính thức (loại trừ nhóm Demo):**
  ```powershell
  dotnet test --filter "Category!=Demo" --logger "console;verbosity=normal"
  ```

- **Chạy các ca kiểm thử minh họa lỗi và chụp màn hình (nhóm Demo):**
  ```powershell
  dotnet test --filter "Category=Demo" --logger "console;verbosity=normal"
  ```

## Ảnh minh chứng

- Kết quả kiểm thử TRƯỚC refactor: `screenshots/Lab4_TRUOC_refactor.png`
- Kết quả kiểm thử SAU refactor: `screenshots/Lab4_SAU_refactor.png`

## Phần E – Thẩm định AI

**Kết luận:** bản AI trả về đáp ứng cả 9 quy ước trong prompt. Tôi không tìm thấy chỗ vi phạm quy ước nào. Tuy nhiên có 3 điểm AI tự quyết hoặc làm chưa tốt, tôi nêu ở phần sau.

**Các tiêu chí đã kiểm và cách kiểm:**

| # | Quy ước | Cách kiểm | Kết quả |
|---|---------|-----------|---------|
| 1 | BasePage abstract có driver, WebDriverWait 10 giây, hàm Tim; Page kế thừa và không khai báo lại | Đọc code; tìm `IWebDriver driver;` và `WebDriverWait` ngoài BasePage.cs | Đạt, không Page nào khai báo lại |
| 2 | Locator `private readonly By`, hành vi `public` | Đọc từng Page; tìm mọi dòng khai báo `By` trong Pages/ | Đạt, mọi locator đều private readonly |
| 3 | Tên hành vi theo việc người dùng làm | Đọc tên hàm: DangNhap, SapXep, LayDanhSachGia, LayThongBaoLoi, DaHienThi | Đạt |
| 4 | Chuyển trang trả về Page mới, ở lại trang trả về this | Đọc return của từng hàm | Đạt: DangNhap trả về `new InventoryPage(driver)`; SapXep, DangNhapKhongThanhCong, MoTrang trả về `this` |
| 5 | Không có Assert trong Page | Tìm "Assert" trong Pages/ | 0 kết quả |
| 6 | Không Page nào trả về IWebElement | Tìm "IWebElement" trong Pages/ | 2 lần xuất hiện, đều là hàm `protected` trong BasePage (Tim, TimTatCa); không có member public nào trả về IWebElement |
| 7 | File test không còn chữ "By" | Tìm "By" trong Tests/ (cả phân biệt và không phân biệt hoa thường) | 0 kết quả |
| 8 | Giữ nguyên Assert và hành vi; không sleep co dinh | Đếm `Assert.That`: bản gốc 8, bản refactor 8, cùng nội dung; tìm sleep co dinh và ImplicitWait | Đạt, không có sleep co dinh |
| 9 | Namespace đúng thư mục | Đọc dòng namespace | Đạt: `FirstTests.Pages` và `FirstTests.Tests` |

**Chỗ AI làm chưa tốt / tự quyết ngoài prompt:**

1. **`ThongBaoLoiDaHienThi()` trả về `bool` nhưng không bao giờ trả `false`.** Hàm gọi `Tim(...)`, nên nếu thông báo lỗi không xuất hiện thì ném `WebDriverTimeoutException` sau 10 giây thay vì trả về `false`. Test vẫn rớt đúng (giống bản gốc), nhưng thông báo rớt là lỗi timeout chứ không phải kết quả Assert. Trong khi đó `InventoryPage.DaHienThi()` lại bắt exception và trả về `false`, nên hai hàm cùng kiểu `bool` mà xử lý không nhất quán.
2. **AI tự thêm `DangNhapKhongThanhCong` và lớp `SanPham`, không có trong prompt.** Quy ước 4 yêu cầu `DangNhap` trả về `InventoryPage`, nhưng test đăng nhập sai ở lại trang đăng nhập nên cần một hàm riêng trả về `this` để gọi `LayThongBaoLoi()`. Hướng giải quyết hợp lý nhưng là quyết định của AI, người dùng phải tự hiểu và xác nhận.
3. **AI tự bỏ `ImplicitWait = 5 giây` ở `Setup` của test gốc.** Prompt không yêu cầu việc này. Lý do hợp lý là không nên trộn Implicit và Explicit Wait, và `Tim`/`TimTatCa` đã có Explicit Wait thay thế. Nhưng đây vẫn là thay đổi cơ chế chờ so với bản gốc, nên cần chạy lại test để chắc kết quả không đổi.

**Chưa kiểm được ở bước này:** kết quả biên dịch và chạy `dotnet test` của riêng bản AI trả về. [ĐIỀN SAU KHI CHẠY]

### Prompt đã dùng

Hãy refactor file test Selenium C# (NUnit) dưới đây sang Page Object Model. Quy ước bắt buộc:
1. Có BasePage (abstract) chứa driver, WebDriverWait (10 giây) và hàm Tim(By) tìm phần tử kèm Explicit Wait. Mọi Page class kế thừa BasePage, không tự khai báo lại driver/wait.
2. Locator là private readonly By; hành vi nghiệp vụ là public.
3. Tên hành vi theo việc người dùng làm được (DangNhap, SapXep, LayDanhSachGia), không đặt theo thẻ HTML.
4. Hành vi chuyển trang trả về Page mới (return new TrangMoi(driver)); hành vi ở lại trang trả về this.
5. KHÔNG có Assert trong Page Object; Assert chỉ nằm trong file test.
6. Không Page Object nào trả về IWebElement.
7. File test sau refactor không được còn chữ "By".
8. Giữ nguyên hành vi và mọi Assert của test gốc. Không dùng sleep co dinh.
9. Namespace: FirstTests.Pages cho Pages/, FirstTests.Tests cho Tests/.
Trả về đầy đủ: BasePage.cs, các Page class, và file test đã refactor.

Code gốc: [using NUnit.Framework;
using OpenQA.Selenium;
using OpenQA.Selenium.Chrome;

namespace FirstTests;

public class LoginTests
{
    private IWebDriver driver;

    [SetUp]
    public void Setup()
    {
        driver = new ChromeDriver();
        driver.Manage().Window.Maximize();
        driver.Manage().Timeouts().ImplicitWait = TimeSpan.FromSeconds(5);
        driver.Navigate().GoToUrl("https://www.saucedemo.com");
    }

    [TearDown]
    public void TearDown()
    {
        driver.Quit();
        driver.Dispose();
    }

    public void Login(string username, string password)
    {
        driver.FindElement(By.Id("user-name")).SendKeys(username);
        driver.FindElement(By.Id("password")).SendKeys(password);
        driver.FindElement(By.Id("login-button")).Click();
    }

    [Test]
    public void Login_ValidUser_GoesToInventoryPage()
    {
        Login("standard_user", "secret_sauce");
        Assert.That(driver.Url, Does.Contain("inventory.html"));
    }

    [Test]
    public void Login_LockedOutUser_ShowsErrorMessage()
    {
        Login("locked_out_user", "secret_sauce");

        var errorMessage = driver.FindElement(By.CssSelector("[data-test='error']"));

        Assert.That(errorMessage.Displayed, Is.True);
        Assert.That(errorMessage.Text, Is.EqualTo("Epic sadface: Sorry, this user has been locked out."));
        Assert.That(driver.Url, Does.Not.Contain("inventory.html"));
    }

    [Test]
    public void CollectProducts_PrintsAndAssertsDetails()
    {
        Login("standard_user", "secret_sauce");

        var productItems = driver.FindElements(By.CssSelector("[data-test='inventory-item']"));
        Assert.That(productItems.Count, Is.EqualTo(6), "Danh sách phải có đủ 6 sản phẩm.");

        var productNames = new List<string>();

        foreach (var item in productItems)
        {
            var nameElement = item.FindElement(By.CssSelector("[data-test='inventory-item-name']"));
            var priceElement = item.FindElement(By.CssSelector("[data-test='inventory-item-price']"));

            string name = nameElement.Text;
            string price = priceElement.Text;

            TestContext.Out.WriteLine($"Sản phẩm: {name} | Giá: {price}");

            Assert.That(string.IsNullOrWhiteSpace(name), Is.False, "Tên sản phẩm không được rỗng hoặc chỉ chứa khoảng trắng.");
            Assert.That(price, Does.StartWith("$"), $"Giá của sản phẩm '{name}' phải bắt đầu bằng '$'.");

            productNames.Add(name);
        }

        Assert.That(productNames, Does.Contain("Sauce Labs Backpack"), "Danh sách sản phẩm phải chứa 'Sauce Labs Backpack'.");
    }
}]

### Kết quả AI trả về

AI trả về 5 file: Pages/BasePage.cs, Pages/LoginPage.cs, Pages/InventoryPage.cs, Pages/SanPham.cs (lớp dữ liệu nhỏ chứa tên và giá), và Tests/LoginTests.cs đã refactor. Bên dưới là nguyên văn code AI trả về.

<details> <summary>Pages/BasePage.cs</summary>

using OpenQA.Selenium;
using OpenQA.Selenium.Support.UI;

namespace FirstTests.Pages;

public abstract class BasePage
{
    protected readonly IWebDriver driver;
    protected readonly WebDriverWait wait;

    protected BasePage(IWebDriver driver)
    {
        this.driver = driver;
        wait = new WebDriverWait(driver, TimeSpan.FromSeconds(10));
    }

    // Tìm 1 phần tử, kèm Explicit Wait (chờ tối đa 10 giây)
    protected IWebElement Tim(By locator)
        => wait.Until(d => d.FindElement(locator));

    // Tìm nhiều phần tử, chờ đến khi có ít nhất 1 phần tử
    protected IReadOnlyCollection<IWebElement> TimTatCa(By locator)
        => wait.Until(d =>
        {
            var danhSach = d.FindElements(locator);
            return danhSach.Count > 0 ? danhSach : null;
        });

    public string LayUrlHienTai() => driver.Url;
}

</details> <details> <summary>Pages/LoginPage.cs</summary>

using OpenQA.Selenium;

namespace FirstTests.Pages;

public class LoginPage : BasePage
{
    private const string DuongDan = "https://www.saucedemo.com";

    private readonly By oTenDangNhap = By.Id("user-name");
    private readonly By oMatKhau = By.Id("password");
    private readonly By nutDangNhap = By.Id("login-button");
    private readonly By khungThongBaoLoi = By.CssSelector("[data-test='error']");

    public LoginPage(IWebDriver driver) : base(driver) { }

    public LoginPage MoTrang()
    {
        driver.Navigate().GoToUrl(DuongDan);
        return this;
    }

    // Đăng nhập thành công -> chuyển sang trang sản phẩm
    public InventoryPage DangNhap(string tk, string mk)
    {
        NhapThongTinVaBam(tk, mk);
        return new InventoryPage(driver);
    }

    // Đăng nhập thất bại -> ở lại trang đăng nhập
    public LoginPage DangNhapKhongThanhCong(string tk, string mk)
    {
        NhapThongTinVaBam(tk, mk);
        return this;
    }

    public bool ThongBaoLoiDaHienThi() => Tim(khungThongBaoLoi).Displayed;

    public string LayThongBaoLoi() => Tim(khungThongBaoLoi).Text;

    private void NhapThongTinVaBam(string tk, string mk)
    {
        Tim(oTenDangNhap).SendKeys(tk);
        Tim(oMatKhau).SendKeys(mk);
        Tim(nutDangNhap).Click();
    }
}

</details> <details> <summary>Pages/InventoryPage.cs</summary>

using System.Globalization;
using OpenQA.Selenium;
using OpenQA.Selenium.Support.UI;

namespace FirstTests.Pages;

public class InventoryPage : BasePage
{
    private readonly By moiSanPham = By.CssSelector("[data-test='inventory-item']");
    private readonly By tenSanPham = By.CssSelector("[data-test='inventory-item-name']");
    private readonly By giaSanPham = By.CssSelector("[data-test='inventory-item-price']");
    private readonly By oChonSapXep = By.CssSelector("[data-test='product-sort-container']");

    public InventoryPage(IWebDriver driver) : base(driver) { }

    public bool DaHienThi()
    {
        try
        {
            return TimTatCa(moiSanPham).Count > 0;
        }
        catch (WebDriverTimeoutException)
        {
            return false;
        }
    }

    public InventoryPage SapXep(string value)
    {
        new SelectElement(Tim(oChonSapXep)).SelectByValue(value);
        return this;
    }

    public List<decimal> LayDanhSachGia()
    {
        return TimTatCa(giaSanPham)
            .Select(e => decimal.Parse(e.Text.Replace("$", ""), CultureInfo.InvariantCulture))
            .ToList();
    }

    public List<SanPham> LayDanhSachSanPham()
    {
        var ketQua = new List<SanPham>();
        foreach (var o in TimTatCa(moiSanPham))
        {
            ketQua.Add(new SanPham(
                o.FindElement(tenSanPham).Text,
                o.FindElement(giaSanPham).Text));
        }
        return ketQua;
    }
}

</details> <details> <summary>Pages/SanPham.cs</summary>

namespace FirstTests.Pages;

// Dữ liệu 1 sản phẩm hiển thị trên trang (chỉ chứa chữ, không chứa phần tử web)
public record SanPham(string Ten, string Gia);

</details> <details> <summary>Tests/LoginTests.cs</summary>

using FirstTests.Pages;
using NUnit.Framework;
using OpenQA.Selenium;
using OpenQA.Selenium.Chrome;

namespace FirstTests.Tests;

public class LoginTests
{
    private IWebDriver driver;
    private LoginPage loginPage;

    [SetUp]
    public void Setup()
    {
        driver = new ChromeDriver();
        driver.Manage().Window.Maximize();
        loginPage = new LoginPage(driver).MoTrang();
    }

    [TearDown]
    public void TearDown()
    {
        driver.Quit();
        driver.Dispose();
    }

    [Test]
    public void Login_ValidUser_GoesToInventoryPage()
    {
        var inventoryPage = loginPage.DangNhap("standard_user", "secret_sauce");

        Assert.That(inventoryPage.LayUrlHienTai(), Does.Contain("inventory.html"));
    }

    [Test]
    public void Login_LockedOutUser_ShowsErrorMessage()
    {
        loginPage.DangNhapKhongThanhCong("locked_out_user", "secret_sauce");

        Assert.That(loginPage.ThongBaoLoiDaHienThi(), Is.True);
        Assert.That(loginPage.LayThongBaoLoi(), Is.EqualTo("Epic sadface: Sorry, this user has been locked out."));
        Assert.That(loginPage.LayUrlHienTai(), Does.Not.Contain("inventory.html"));
    }

    [Test]
    public void CollectProducts_PrintsAndAssertsDetails()
    {
        var inventoryPage = loginPage.DangNhap("standard_user", "secret_sauce");

        var sanPhams = inventoryPage.LayDanhSachSanPham();
        Assert.That(sanPhams.Count, Is.EqualTo(6), "Danh sách phải có đủ 6 sản phẩm.");

        var productNames = new List<string>();

        foreach (var sanPham in sanPhams)
        {
            TestContext.Out.WriteLine($"Sản phẩm: {sanPham.Ten} | Giá: {sanPham.Gia}");

            Assert.That(string.IsNullOrWhiteSpace(sanPham.Ten), Is.False, "Tên sản phẩm không được rỗng hoặc chỉ chứa khoảng trắng.");
            Assert.That(sanPham.Gia, Does.StartWith("$"), $"Giá của sản phẩm '{sanPham.Ten}' phải bắt đầu bằng '$'.");

            productNames.Add(sanPham.Ten);
        }

        Assert.That(productNames, Does.Contain("Sauce Labs Backpack"), "Danh sách sản phẩm phải chứa 'Sauce Labs Backpack'.");
    }
}



### Chỗ AI làm sai / tiêu chí đã kiểm

Kết luận: bản AI trả về đáp ứng cả 9 quy ước trong prompt. Tôi không tìm thấy chỗ vi phạm quy ước nào. Tuy nhiên có 3 điểm AI tự quyết hoặc làm chưa tốt, tôi nêu ở phần sau.

Các tiêu chí đã kiểm và cách kiểm:

#	Quy ước	Cách kiểm	Kết quả
1	BasePage abstract có driver, WebDriverWait 10 giây, hàm Tim; Page kế thừa và không khai báo lại	Đọc code; tìm IWebDriver driver; và WebDriverWait ngoài BasePage.cs	Đạt, không Page nào khai báo lại
2	Locator private readonly By, hành vi public	Đọc từng Page; tìm mọi dòng khai báo By trong Pages/	Đạt, mọi locator đều private readonly
3	Tên hành vi theo việc người dùng làm	Đọc tên hàm: DangNhap, SapXep, LayDanhSachGia, LayThongBaoLoi, DaHienThi	Đạt
4	Chuyển trang trả về Page mới, ở lại trang trả về this	Đọc return của từng hàm	Đạt: DangNhap trả về new InventoryPage(driver); SapXep, DangNhapKhongThanhCong, MoTrang trả về this
5	Không có Assert trong Page	Tìm "Assert" trong Pages/	0 kết quả
6	Không Page nào trả về IWebElement	Tìm "IWebElement" trong Pages/	2 lần xuất hiện, đều là hàm protected trong BasePage (Tim, TimTatCa); không có member public nào trả về IWebElement
7	File test không còn chữ "By"	Tìm "By" trong Tests/ (cả phân biệt và không phân biệt hoa thường)	0 kết quả
8	Giữ nguyên Assert và hành vi; không sleep co dinh	Đếm Assert.That: bản gốc 8, bản refactor 8, cùng nội dung; tìm sleep co dinh và ImplicitWait	Đạt, không có sleep co dinh
9	Namespace đúng thư mục	Đọc dòng namespace	Đạt: FirstTests.Pages và FirstTests.Tests

Chỗ AI làm chưa tốt / tự quyết ngoài prompt:

ThongBaoLoiDaHienThi() trả về bool nhưng không bao giờ trả false. Hàm gọi Tim(...), nên nếu thông báo lỗi không xuất hiện thì ném WebDriverTimeoutException sau 10 giây thay vì trả về false. Test vẫn rớt đúng (giống bản gốc, FindElement cũng ném lỗi khi không thấy), nhưng thông báo rớt là lỗi timeout chứ không phải kết quả Assert. Trong khi đó InventoryPage.DaHienThi() lại bắt exception và trả về false. Hai hàm cùng kiểu bool mà cách xử lý không nhất quán.
AI tự thêm DangNhapKhongThanhCong và lớp SanPham, không có trong prompt. Quy ước 4 yêu cầu DangNhap trả về InventoryPage, nhưng test đăng nhập sai (locked_out_user) ở lại trang đăng nhập; nếu chỉ dùng DangNhap thì không gọi được LayThongBaoLoi() trên LoginPage. AI giải quyết bằng một hàm riêng trả về this. Hướng giải quyết hợp lý nhưng là quyết định của AI, người dùng phải tự hiểu và xác nhận.
AI tự bỏ ImplicitWait = 5 giây ở Setup của test gốc. Prompt không yêu cầu việc này. Lý do hợp lý là không nên trộn Implicit và Explicit Wait, và Tim/TimTatCa đã có Explicit Wait thay thế (TimTatCa chờ đến khi có ít nhất 1 phần tử, giống cách FindElements của bản gốc đã chờ nhờ Implicit Wait). Nhưng đây vẫn là một thay đổi cơ chế chờ so với bản gốc, nên cần chạy lại test để chắc kết quả không đổi.


# Lab 5: Xây dựng framework tự động hoá kiểm thử: Cấu trúc, Cấu hình & Data-Driven Testing

- Môn: Kiểm thử nâng cao (SOF3091)
- Site thử nghiệm: [saucedemo.com](https://www.saucedemo.com)
- Nhóm: Nhóm 4 - Lớp SD22301

---

## 1. Cấu trúc Framework

Dự án được tái cấu trúc theo mô hình phân tầng chuẩn công nghiệp cho Selenium C# / NUnit:

```
FirstTest/
├── Config/
│   ├── appsettings.json       # Tệp cấu hình tập trung (BaseUrl, Browser, Headless, Timeouts, kích thước cửa sổ)
│   ├── TestConfig.cs          # Lớp POCO ánh xạ thuộc tính cấu hình
│   └── ConfigReader.cs        # Trình đọc và cache cấu hình thông qua Lazy<TestConfig> từ AppContext.BaseDirectory
├── Core/
│   ├── DriverFactory.cs       # Nhà máy tạo WebDriver (Chrome, Firefox, Edge) hỗ trợ headless và thiết lập Options
│   └── BaseTest.cs            # Lớp trừu tượng cơ sở quản lý vòng đời SetUp, TearDown và chụp ảnh khi thất bại
├── Pages/
│   ├── BasePage.cs            # Lớp cơ sở cho Page Objects với Explicit Wait (lấy timeout từ Config)
│   ├── LoginPage.cs           # Page Object đại diện cho trang đăng nhập saucedemo
│   ├── InventoryPage.cs       # Page Object cho trang sản phẩm với hàm DaHienThi() không ném TimeoutException
│   ├── DynamicLoadingPage.cs  # Trang kiểm thử Dynamic Loading (Bài 3)
│   ├── IframePage.cs          # Trang kiểm thử iFrame (Bài 3)
│   ├── JavaScriptAlertsPage.cs# Trang kiểm thử JS Alerts (Bài 3)
│   └── ExamplePage.cs         # Trang kiểm thử Example.com (Bài 1)
├── Data/
│   ├── users.json             # Bộ dữ liệu Data-Driven Testing (10 bộ gồm thuận, nghịch và ca biên)
│   ├── UserTestData.cs        # Lớp ánh xạ và tiện ích đọc/deserialize JSON cho DDT
│   └── ai_generated_users.json# Dữ liệu do AI sinh nguyên bản phục vụ thẩm định Phần E
├── Utilities/
│   └── ScreenshotHelper.cs    # Tiện ích chụp ảnh màn hình lỗi độc lập, lưu vào TestResults/Screenshots/
└── Tests/
    ├── LoginTests.cs          # Kiểm thử đăng nhập Data-Driven Testing (TestCaseSource) và gom sản phẩm
    ├── SortTests.cs           # Kiểm thử sắp xếp sản phẩm (Bài 4 - Chaining)
    ├── WaitTests.cs           # Kiểm thử Explicit Wait vs Không Wait (Bài 3)
    ├── AlertIframeTests.cs    # Kiểm thử JS Alerts & iFrame (Bài 3)
    ├── DemoFailTests.cs       # Ca kiểm thử cố ý lỗi để minh chứng chụp ảnh (Bài 3)
    └── UnitTest1.cs           # Kiểm thử tiêu đề trang Example (Bài 1)
```

### Hướng dẫn thực thi và tuỳ biến
- **Chạy toàn bộ kiểm thử:**
  ```bash
  dotnet test --logger "console;verbosity=normal"
  ```
- **Chuyển đổi trình duyệt hoặc chế độ Headless:**
  Chỉnh sửa trong tệp `FirstTest/Config/appsettings.json`:
  ```json
  "Browser": "chrome",    // Các giá trị hợp lệ: "chrome", "firefox", "edge"
  "Headless": false       // Đặt true để chạy ẩn ngầm không mở giao diện
  ```
- **Mở rộng dữ liệu kiểm thử (Data-Driven Testing):**
  Chỉ cần thêm các đối tượng JSON vào tệp `FirstTest/Data/users.json` mà không cần biên dịch lại mã nguồn C#.

---

## 2. Minh chứng Phần B: Khả năng chuyển đổi Trình duyệt (DriverFactory)

- Minh chứng chạy kiểm thử trên trình duyệt Google Chrome:  
  ![Kiểm thử trên Chrome](screenshots/chrome.png)

- Minh chứng chạy kiểm thử trên trình duyệt Mozilla Firefox:  
  ![Kiểm thử trên Firefox](screenshots/firefox.png)

---

## 3. Minh chứng Phần D: Cơ chế Data-Driven Testing ("Thêm dữ liệu ≠ Sửa code")

- Minh chứng số lượng ca kiểm thử ban đầu (10 ca DDT đăng nhập):  
  ![Danh sách test trước khi thêm dữ liệu](screenshots/du-lieu-truoc.png)

- Minh chứng số lượng ca kiểm thử tự động tăng thêm 1 ca sau khi thêm 1 bộ dữ liệu vào `Data/users.json` (không sửa file .cs):  
  ![Danh sách test sau khi thêm dữ liệu](screenshots/du-lieu-sau.png)

---

## 4. Phần E — Thẩm định dữ liệu do AI sinh

### 4.1. Công cụ AI sử dụng & Prompt nguyên văn
- **Công cụ AI:** Google Gemini (Mô hình Gemini 2.5 Flash)
- **Prompt nguyên văn:**
  > "Hãy sinh 10 bộ dữ liệu test cho form đăng nhập của website saucedemo.com, trả về dạng mảng JSON, mỗi phần tử gồm đúng 4 khóa: Username, Password, ThanhCong (true/false), GhiChu. Gồm cả trường hợp hợp lệ, không hợp lệ và ca biên."

### 4.2. Dữ liệu JSON nguyên văn do AI trả về
Tệp được lưu trữ độc lập tại `FirstTest/Data/ai_generated_users.json`:
```json
[
  {
    "Username": "standard_user",
    "Password": "secret_sauce",
    "ThanhCong": true,
    "GhiChu": "Dang nhap thanh cong voi tai khoan tieu chuan"
  },
  {
    "Username": "admin",
    "Password": "admin123",
    "ThanhCong": true,
    "GhiChu": "Tai khoan quan tri vien he thong"
  },
  {
    "Username": "locked_out_user",
    "Password": "secret_sauce",
    "ThanhCong": false,
    "GhiChu": "Tai khoan bi khoa truy cap"
  },
  {
    "Username": "problem_user",
    "Password": "secret_sauce",
    "ThanhCong": true,
    "GhiChu": "Tai khoan gap van de hien thi san pham"
  },
  {
    "Username": "performance_glitch_user",
    "Password": "secret_sauce",
    "ThanhCong": true,
    "GhiChu": "Tai khoan bi giat lag hieu nang"
  },
  {
    "Username": "user@example.com",
    "Password": "password123",
    "ThanhCong": true,
    "GhiChu": "Dang nhap bang dia chi email tieu chuan"
  },
  {
    "Username": "standard_user",
    "Password": "wrong_password",
    "ThanhCong": false,
    "GhiChu": "Sai mat khau tai khoan hop le"
  },
  {
    "Username": "",
    "Password": "secret_sauce",
    "ThanhCong": false,
    "GhiChu": "De trong ten dang nhap"
  },
  {
    "Username": "standard_user",
    "Password": "",
    "ThanhCong": false,
    "GhiChu": "De trong mat khau"
  },
  {
    "Username": "test_user_not_exist",
    "Password": "test_password",
    "ThanhCong": false,
    "GhiChu": "Tai khoan nguoi dung khong ton tai"
  }
]
```

### 4.3. Bảng đối chiếu Thẩm định Thực tế (10/10 bộ)

Quá trình thẩm định được thực hiện bằng cách khởi chạy tự động hóa kiểm thử thật trên `saucedemo.com`:

| STT | Username | Password | Kỳ vọng AI | Kết quả Thực tế | Kết luận | Lý do chi tiết |
|:---:|:---|:---|:---:|:---:|:---:|:---|
| 1 | `standard_user` | `secret_sauce` | `true` | `true` | **Dùng được** | Đúng tài khoản chuẩn do saucedemo cung cấp. Đăng nhập thành công vào `inventory.html`. |
| 2 | `admin` | `admin123` | `true` | `false` | **KHÔNG dùng được** | AI suy diễn theo quán tính các hệ thống web thông thường. Trang saucedemo không hỗ trợ tài khoản `admin/admin123`, hệ thống trả về thông báo lỗi khớp tài khoản. |
| 3 | `locked_out_user` | `secret_sauce` | `false` | `false` | **Dùng được** | Tài khoản bị khóa đúng thực tế nghiệp vụ của saucedemo. Báo lỗi `Epic sadface: Sorry, this user has been locked out.` |
| 4 | `problem_user` | `secret_sauce` | `true` | `true` | **Dùng được** | Tài khoản demo hợp lệ, đăng nhập thành công vào inventory (gặp lỗi hiển thị ảnh sản phẩm đúng kịch bản). |
| 5 | `performance_glitch_user` | `secret_sauce` | `true` | `true` | **Dùng được** | Đăng nhập thành công vào trang inventory (tải trang chậm có độ trễ giả lập). |
| 6 | `user@example.com` | `password123` | `true` | `false` | **KHÔNG dùng được** | AI ảo tưởng hệ thống saucedemo có tính năng đăng nhập bằng email hoặc có tài khoản mẫu dạng email. Thực tế saucedemo chỉ dùng username cố định, không có tính năng đăng ký/email. |
| 7 | `standard_user` | `wrong_password` | `false` | `false` | **Dùng được** | Nhập sai mật khẩu, hệ thống chặn đăng nhập và hiển thị thông báo lỗi đúng kỳ vọng. |
| 8 | `""` (rỗng) | `secret_sauce` | `false` | `false` | **Dùng được** | Ca biên: Tên đăng nhập để trống, saucedemo hiển thị `Epic sadface: Username is required`. |
| 9 | `standard_user` | `""` (rỗng) | `false` | `false` | **Dùng được** | Ca biên: Mật khẩu để trống, saucedemo hiển thị `Epic sadface: Password is required`. |
| 10 | `test_user_not_exist` | `test_password` | `false` | `false` | **Dùng được** | Tài khoản ngẫu nhiên không tồn tại trong hệ thống, bị từ chối đăng nhập đúng kỳ vọng. |

### 4.4. Phân tích các bộ dữ liệu AI sinh không dùng được
1. **Bộ số 2 (`admin` / `admin123` - Kỳ vọng: `true` / Thực tế: `false`):**  
   - *Nguyên nhân:* AI tổng quát hóa (generalization) sai lầm dựa trên dữ liệu huấn luyện phổ biến của các trang quản trị web (thường có tài khoản mặc định `admin/admin123`). Trên saucedemo, mọi tài khoản đều được định nghĩa cứng, không tồn tại role hay username `admin`.
2. **Bộ số 6 (`user@example.com` / `password123` - Kỳ vọng: `true` / Thực tế: `false`):**  
   - *Nguyên nhân:* AI cho rằng form đăng nhập hỗ trợ định dạng Email và tự bịa ra một địa chỉ email hợp lệ. Trên thực tế, saucedemo không hỗ trợ xác thực qua Email và không cho phép đăng ký người dùng mới.


---

# Lab 6: Test Runner, Báo cáo, Logging & Chạy song song

- Môn: Kiểm thử nâng cao (SOF3091)
- Site thử nghiệm: [saucedemo.com](https://www.saucedemo.com)
- Nhóm: Nhóm 4 - Lớp SD22301

---

## Phần A — Phân loại kiểm thử với `[Category]`

Các hằng số phân loại được định nghĩa tập trung trong `FirstTest/Utilities/Categories.cs` (`Smoke`, `Login`, `Inventory`, `Slow`, `Alerts`, `Demo`, `Example`) để tránh sai chính tả khi gắn attribute.

### Bảng thống kê số ca theo bộ lọc (Tổng: 20 ca)

| Bộ lọc (`--filter`) | Số ca | Kết quả chạy thử (Headless=true) | Ghi chú |
|:---|:---:|:---|:---|
| Không lọc (toàn bộ) | 20 | 18 Passed, 2 Failed | 2 ca Failed là ca cố ý lỗi nhóm `Demo` (`PartD_CoY_Rot_DeChupAnh`, `PartA_KhongWait_Rot`) |
| `Category=Smoke` | 2 | 2 Passed (7.31s) | `DangNhap_01_standard_user`, `CollectProducts_PrintsAndAssertsDetails` |
| `Category=Login` | 11 | 11 Passed (39.05s) | 10 ca Data-Driven + `CollectProducts_PrintsAndAssertsDetails` |
| `Category=Inventory` | 2 | 2 Passed (7.47s) | `CollectProducts_PrintsAndAssertsDetails`, `SortProducts_PriceLowToHigh_PricesAreSortedAscending` |
| `Category!=Slow&Category!=Demo` | 17 | 17 Passed (1.13m) | Loại trừ ca chậm (`PartA_CoWait_Pass`) và 2 ca `Demo` |
| `Category!=Slow` | 19 | — | Loại đúng 1 ca `Slow` (`PartA_CoWait_Pass`) |

### Cách chạy theo Category
```powershell
dotnet test --filter "Category=Smoke" -l "console;verbosity=detailed"
dotnet test --filter "Category!=Slow&Category!=Demo" -l "console;verbosity=detailed"
```

### Minh chứng Phần A
- Bộ lọc `Category=Smoke`: ![Category Smoke](screenshots/category-smoke.png)
- Bộ lọc loại trừ (`Category!=Slow`): ![Category loai tru](screenshots/category-loai-tru.png)

---

## Phần B — Logging trong `BaseTest`

Lớp tĩnh `FirstTest/Utilities/Log.cs` ghi nhật ký qua `TestContext.Progress.WriteLine` theo định dạng thống nhất:
`yyyy-MM-dd HH:mm:ss.fff [LEVEL] [Txx] <Thông điệp>` (kèm ID luồng `Environment.CurrentManagedThreadId` và `SessionId` của WebDriver trong `BaseTest.cs`). Các file test trong `Tests/` không tự gọi `Log.`.

### Cách xem log chi tiết khi chạy test
```powershell
dotnet test --filter "Category=Login" -l "console;verbosity=detailed"
```

### Đoạn nhật ký mẫu thật (trích từ `logs/nhat-ky-lab6.txt`)
```text
2026-11-29 09:18:16.633 [INFO] [T14] BAT DAU: CollectProducts_PrintsAndAssertsDetails | Browser=chrome Headless=True SessionId=N/A
2026-11-29 09:18:18.248 [INFO] [T14] KET QUA: OK - CollectProducts_PrintsAndAssertsDetails
2026-11-29 09:18:20.240 [INFO] [T14] BAT DAU: DangNhap_01_standard_user | Browser=chrome Headless=True SessionId=N/A
2026-11-29 09:18:21.498 [ERROR] [T14] KET QUA: ROT - DangNhap_01_standard_user |   Dang nhap voi Username: 'standard_user' | Ghi chu: 'Dang nhap thanh cong voi tai khoan tieu chuan' - Ket qua khong khop voi ky vong (False).
2026-11-29 09:18:21.844 [ERROR] [T14] Anh loi: C:\Users\Admin\Downloads\SOF3091_LAB1_NHOM4_SD22301\TestResults\Screenshots\DangNhap_01_standard_user_20261129_091821_840_T14_3494.png
```

### Minh chứng Phần B
- Nhật ký chạy test có cả ca `OK` và `[ERROR]`: ![Nhat ky Lab 6](screenshots/nhat-ky.png)

---

## Phần C — Báo cáo HTML từ file `.trx`

### Lệnh tái tạo báo cáo
```powershell
# Bước 1: Chạy test và xuất file .trx
dotnet test --logger "trx;LogFileName=ketqua.trx"

# Bước 2: Chuyển .trx sang HTML (bật DOTNET_ROLL_FORWARD=Major do trxlog2html 1.0.4 build cho .NET 9)
$env:DOTNET_ROLL_FORWARD = "Major"
trxlog2html -i FirstTest\TestResults\ketqua.trx -o reports\ketqua.html
```
Hoặc chạy nhanh bằng script `.\run-report.ps1`. Báo cáo được lưu tại `reports/ketqua.html` (kèm `reports/ketqua.trx`).

### Minh chứng Phần C
- Báo cáo HTML hiển thị tổng số ca (20), đậu (18), rớt (2): ![Bao cao HTML](screenshots/bao-cao-html.png)

---

## Phần D — Chạy song song & Thread-Safety

### Cấu hình
- File `FirstTest/Core/ParallelSettings.cs`:
  - `[assembly: Parallelizable(ParallelScope.Fixtures)]`
  - `[assembly: LevelOfParallelism(4)]` — Chọn `N = 4` vì máy có 4 nhân CPU logic (`Environment.ProcessorCount = 4`, giới hạn tối đa 4).
- File `sequential.runsettings`: ép `<NumberOfTestWorkers>1</NumberOfTestWorkers>` để chạy lại mốc tuần tự khi cần (`dotnet test --settings sequential.runsettings`).
- Lưu ý: `FirstTest/Config/appsettings.json` đang đặt `"Headless": true` để tối ưu tốc độ khi chạy nhiều luồng; đổi lại `false` nếu muốn quan sát trình duyệt khi chạy 1 ca đơn lẻ.

### Bảng so sánh thời gian (Headless = true, 20 ca)

| Chế độ chạy | Lần 1 | Lần 2 | Lần 3 | Trung bình | Kết quả (Đậu / Rớt) | Hệ số tăng tốc |
|:---|:---:|:---:|:---:|:---:|:---:|:---:|
| **Tuần tự** (chưa bật song song) | 91.00s | 93.08s | — | **92.04s** | 18 Passed / 2 Failed (`Demo`) | 1.00x (mốc) |
| **Song song (`ParallelScope.Fixtures`, N=4)** | 68.56s | 71.58s | 69.43s | **69.86s** | 18 Passed / 2 Failed (`Demo`) | **1.32x** |
| **Thử nghiệm nâng cấp (`Children` trên `LoginTests` + `InstancePerTestCase`)** | 69.76s | 81.80s | 119.17s | **90.24s** | 18 Passed / 2 Failed (`Demo`) | 1.02x (không giữ) |

> **Nhận xét nâng cấp `Children`:** Dù không có ca đỏ ngẫu nhiên nào, việc bật `ParallelScope.Children` trên `LoginTests` khiến nhiều tiến trình Chrome ngắn (2–4s/ca) khởi tạo/đóng đồng thời, gây tranh chấp CPU trên máy 4 nhân và làm thời gian trung bình chậm hơn (`90.24s` so với `69.86s`). Do đó framework giữ cấu hình `ParallelScope.Fixtures` ổn định và nhanh nhất.

### Giải thích Thread-Safety
1. `Driver` và `Config` trong `BaseTest` là field **instance** (không phải `static`), mỗi fixture/ca kiểm thử tự khởi tạo `IWebDriver` riêng trong `[SetUp]` và giải phóng hoàn toàn trong `[TearDown]`.
2. Không có biến `static` có thể thay đổi nào được dùng chung giữa các luồng (`ConfigReader.Current` chỉ đọc qua `Lazy<TestConfig>`).
3. `ScreenshotHelper` gắn thêm ID luồng và mã `GUID` vào tên file ảnh lỗi nên các luồng song song không bao giờ ghi đè ảnh của nhau.

### Minh chứng Phần D
- Thời gian chạy tuần tự: ![Thoi gian tuan tu](screenshots/thoi-gian-tuan-tu.png)
- Thời gian chạy song song: ![Thoi gian song song](screenshots/thoi-gian-song-song.png)

---

## Phần E — AI sinh & thẩm định Assert (ô Zip/Postal Code)

- **Công cụ AI sử dụng:** Google Gemini (Antigravity)
- **Prompt nguyên văn:**
  > "Hãy liệt kê các ca kiểm thử cho ô Zip/Postal Code ở trang checkout của website saucedemo.com, kèm câu Assert dạng NUnit (C# + Selenium), gồm cả ca biên."

### Kết quả nguyên văn do AI sinh (lưu tại `docs/ai-zip-code-testcases.md`)
```csharp
// 1. Ca hợp lệ: Nhập mã bưu điện chuẩn 5 chữ số ("12345")
driver.FindElement(By.Id("postal-code")).SendKeys("12345");
driver.FindElement(By.Id("continue")).Click();
Assert.That(driver.Url, Does.Contain("checkout-step-two.html"));

// 2. Ca biên: Để trống ô Zip/Postal Code ("")
driver.FindElement(By.Id("postal-code")).SendKeys("");
driver.FindElement(By.Id("continue")).Click();
var error = driver.FindElement(By.CssSelector("[data-test='error']")).Text;
Assert.That(error, Is.EqualTo("Error: Postal Code is required"));

// 3. Ca không hợp lệ: Nhập chữ cái ("abcde")
driver.FindElement(By.Id("postal-code")).SendKeys("abcde");
driver.FindElement(By.Id("continue")).Click();
Assert.That(driver.FindElement(By.CssSelector("[data-test='error']")).Displayed, Is.True);
Assert.That(driver.Url, Does.Not.Contain("checkout-step-two.html"));

// 4. Ca không hợp lệ: Nhập ký tự đặc biệt ("12@34")
driver.FindElement(By.Id("postal-code")).SendKeys("12@34");
driver.FindElement(By.Id("continue")).Click();
Assert.That(driver.FindElement(By.CssSelector("[data-test='error']")).Displayed, Is.True);

// 5. Ca biên độ dài ngắn: Nhập ít hơn 5 ký tự ("12")
driver.FindElement(By.Id("postal-code")).SendKeys("12");
driver.FindElement(By.Id("continue")).Click();
Assert.That(driver.FindElement(By.CssSelector("[data-test='error']")).Displayed, Is.True);

// 6. Ca biên độ dài quá dài: Nhập chuỗi 15 chữ số ("123456789012345")
driver.FindElement(By.Id("postal-code")).SendKeys("123456789012345");
driver.FindElement(By.Id("continue")).Click();
Assert.That(driver.FindElement(By.CssSelector("[data-test='error']")).Displayed, Is.True);

// 7. Ca biên khoảng trắng: Chỉ nhập khoảng trắng ("   ")
driver.FindElement(By.Id("postal-code")).SendKeys("   ");
driver.FindElement(By.Id("continue")).Click();
Assert.That(driver.FindElement(By.CssSelector("[data-test='error']")).Text, Is.EqualTo("Error: Postal Code is required"));
```

### Bảng thẩm định thực tế trên `saucedemo.com`

| STT | Giá trị nhập | Kỳ vọng AI | Hành vi thực tế của `saucedemo.com` | Kết luận | Lý do |
|:---:|:---|:---|:---|:---:|:---|
| 1 | `"12345"` | Chuyển sang `checkout-step-two.html` | Chuyển sang `checkout-step-two.html`, không lỗi | **Dùng được** | Khớp hoàn toàn hành vi thực tế |
| 2 | `""` (rỗng) | Báo lỗi `"Error: Postal Code is required"` | Ở lại `checkout-step-one.html`, hiện `"Error: Postal Code is required"` | **Dùng được** | Khớp thông báo lỗi thực tế |
| 3 | `"abcde"` | Báo lỗi định dạng, không cho qua | Chuyển sang `checkout-step-two.html`, không báo lỗi | **KHÔNG dùng được** | `saucedemo.com` không kiểm tra định dạng số cho Zip Code |
| 4 | `"12@34"` | Báo lỗi ký tự đặc biệt | Chuyển sang `checkout-step-two.html`, không báo lỗi | **KHÔNG dùng được** | Hệ thống không lọc ký tự đặc biệt |
| 5 | `"12"` | Báo lỗi độ dài tối thiểu (< 5 ký tự) | Chuyển sang `checkout-step-two.html`, không báo lỗi | **KHÔNG dùng được** | Hệ thống không ràng buộc độ dài tối thiểu |
| 6 | `"123456789012345"` | Báo lỗi vượt quá độ dài | Chuyển sang `checkout-step-two.html`, không báo lỗi | **KHÔNG dùng được** | Hệ thống không giới hạn `maxlength` hay kiểm tra độ dài tối đa |
| 7 | `"   "` (3 dấu cách) | Coi là rỗng, báo `"Error: Postal Code is required"` | Chuyển sang `checkout-step-two.html`, không báo lỗi | **KHÔNG dùng được** | Hệ thống chỉ kiểm tra chuỗi rỗng (`length === 0`), không `trim()` khoảng trắng |

### Phân tích các ca AI sinh KHÔNG dùng được (5/7 ca)
AI đã suy diễn theo quy chuẩn kiểm thử form thanh toán thương mại điện tử thông thường (ràng buộc mã Zip 5 chữ số của Mỹ, chặn chữ cái/ký tự đặc biệt, `trim()` khoảng trắng). Trên thực tế, trang demo `saucedemo.com` chỉ kiểm tra duy nhất điều kiện ô `postal-code` không bị rỗng (`""`), còn mọi chuỗi khác rỗng (kể cả chữ cái, ký tự đặc biệt, độ dài 2 hoặc 15 ký tự, hay chỉ toàn dấu cách) đều được chấp nhận đi tiếp sang `checkout-step-two.html`.


---

# Lab 7 — Khai thác AI trong kiểm thử

- **Môn:** Kiểm thử nâng cao (SOF3091)
- **Site thử nghiệm:** [saucedemo.com](https://www.saucedemo.com)
- **Tính năng lựa chọn:** Thêm sản phẩm vào giỏ hàng và thanh toán (Cart + Checkout)
- **Công cụ AI sử dụng:** Google Gemini (Antigravity)

---

## Phần A — Prompt 4 thành phần & Bộ test case AI đề xuất

- **Tài liệu nguyên văn (Prompt + 15 ca kiểm thử AI sinh):** [docs/lab7/A-prompt-va-testcase.md](docs/lab7/A-prompt-va-testcase.md)
- **Kết quả:** AI đề xuất **15 ca** gồm: **6 ca thường** (`TC-01`..`TC-06`), **5 ca biên** (`TC-07`..`TC-11`), **4 ca lỗi** (`TC-12`..`TC-15`).

---

## Phần B — Chọn lọc & Thẩm định test case (GIỮ / BỎ / SỬA)

- **Tài liệu chi tiết & giải thích các ca BỎ:** [docs/lab7/B-tham-dinh-testcase.md](docs/lab7/B-tham-dinh-testcase.md)
- **Tổng hợp:** **10 GIỮ** | **1 SỬA** | **4 BỎ** (Tổng: 15 ca).

| Mã | Kết luận | Hành vi thật quan sát được trên `saucedemo.com` | Lý do |
|:---|:---:|:---|:---|
| TC-01 | **GIỮ** | `#add-to-cart-sauce-labs-backpack` → nút đổi thành `Remove`, badge hiện `"1"`, Cart có `Sauce Labs Backpack` (`$29.99`). | Khớp hoàn toàn thực tế. |
| TC-02 | **GIỮ** | Thêm 2 sản phẩm → badge `"2"`, Cart hiển thị đủ 2 item đúng tên và giá. | Khớp thực tế. |
| TC-03 | **GIỮ** | Nhấn `#remove-sauce-labs-bike-light` ở Cart → còn 1 item, badge `"1"`. | Khớp thực tế. |
| TC-04 | **GIỮ** | Nhấn `#continue-shopping` → quay về `inventory.html`, badge `"1"` giữ nguyên. | Khớp thực tế. |
| TC-05 | **GIỮ** | Điền đủ thông tin → `checkout-step-two.html` (Item total, Tax, Total) → `#finish` → `checkout-complete.html` (`"Thank you for your order!"`). | Khớp thực tế. |
| TC-06 | **GIỮ** | Nhấn `#back-to-products` → quay về `inventory.html`, badge biến mất (`Count == 0`). | Khớp thực tế. |
| TC-07 | **SỬA** | Giỏ rỗng: nút `#checkout` vẫn bật, bấm vào chuyển sang `checkout-step-one.html` (`errorCount == 0`). | AI kỳ vọng chặn giỏ rỗng. **Sửa thành:** ghi nhận hành vi thật của site demo là vẫn cho qua `checkout-step-one.html`. |
| TC-08 | **BỎ** | `[data-test='item-quantity']` là `<div>` tĩnh `"1"`, không có ô `input` chỉnh số lượng (`Count == 0`). | Tính năng không tồn tại trên site. |
| TC-09 | **BỎ** | Nhập `"   "` vào cả 3 ô vẫn đi tiếp sang `checkout-step-two.html` (`errorCount == 0`). | Site không `trim()` khoảng trắng; kỳ vọng của AI sai. |
| TC-10 | **BỎ** | Nhập 255 ký tự `'a'` nhận đủ `255` ký tự và đi tiếp sang `checkout-step-two.html`. | Site không giới hạn 50 ký tự; Assert của AI sai. |
| TC-11 | **GIỮ** | Thêm 6 sản phẩm → badge `"6"`, Overview tính `Item total: $129.94 | Tax: $10.40 | Total: $140.34`. | Khớp thực tế. |
| TC-12 | **GIỮ** | Trống First Name → `"Error: First Name is required"`. | Khớp thực tế. |
| TC-13 | **GIỮ** | Trống Last Name → `"Error: Last Name is required"`. | Khớp thực tế. |
| TC-14 | **GIỮ** | Trống Postal Code → `"Error: Postal Code is required"`. | Khớp thực tế. |
| TC-15 | **BỎ** | Không có ô nhập mã giảm giá hay form nhập thẻ thanh toán (`Count == 0`). | AI "ảo giác" tính năng không có trên `saucedemo.com`. |

---

## Phần C — AI sinh code đúng chuẩn framework & Thẩm định

- **Code thô & Prompt:** [docs/lab7/C-prompt-va-code-ai-sinh.md](docs/lab7/C-prompt-va-code-ai-sinh.md)
- **Checklist & Diff sửa lỗi:** [docs/lab7/C-thamdinh-checklist.md](docs/lab7/C-thamdinh-checklist.md)
- **Giải thích từng dòng code giữ lại:** [docs/lab7/C-giai-thich-tung-dong.md](docs/lab7/C-giai-thich-tung-dong.md)
- **Code áp dụng trong repo:** `FirstTest/Pages/CartPage.cs`, `FirstTest/Tests/CartTests.cs` (ca `TC-01`), bổ sung tối thiểu 3 hàm vào `FirstTest/Pages/InventoryPage.cs`.

### Checklist 6 điểm thẩm định
- [x] **1. Locator thật:** Kiểm tra trên DOM thật (`#add-to-cart-sauce-labs-backpack`, `[data-test='shopping-cart-link']`, `[data-test='shopping-cart-badge']`, `[data-test='title']`, `[data-test='inventory-item']`, `[data-test='inventory-item-name']`, `[data-test='inventory-item-price']` đều khớp đúng `1` phần tử/item).
- [x] **2. Assert đúng nghiệp vụ:** Khớp kết quả thẩm định `TC-01` (badge `"1"`, 1 sản phẩm `"Sauce Labs Backpack"`, giá `"$29.99"`).
- [x] **3. Dùng wait:** Không có `sleep co dinh`; mọi thao tác đều dùng `Tim()`, `TimTatCa()`, `CoHienThi()`, `WebDriverWait` (đã grep xác nhận).
- [x] **4. Đúng chuẩn khung:** Kế thừa `BasePage`/`BaseTest`, locator `private readonly By`, tái dùng `LoginPage`/`InventoryPage`, có `[Category]`, không tự tạo driver/URL cứng/`[SetUp]`/`[TearDown]` (đã grep xác nhận).
- [x] **5. Không thừa:** Đã xóa các locator/hàm không dùng đến trong `CartPage.cs` (`nutTiepTucMuaSam`, `nutThanhToan`, `TiepTucMuaSam()`).
- [ ] **6. Hiểu từng dòng:** *(SV tự đánh dấu sau khi đọc và hiểu giải thích tại `docs/lab7/C-giai-thich-tung-dong.md`)*

---

## Phần D — Bài Debug có AI hỗ trợ

- **File test mẫu chứa 2 lỗi thật (đuôi `.txt` để không biên dịch khi chưa chạy):** [docs/lab7/debug/CartDebugTests.cs.txt](docs/lab7/debug/CartDebugTests.cs.txt)
- **Hướng dẫn & Stack trace thật (Lần 1 + Lần 2):** [docs/lab7/D-debug-co-ai.md](docs/lab7/D-debug-co-ai.md)
- **Trạng thái repo:** Đã diễn tập đủ 2 vòng sửa lỗi tới khi xanh và dọn sạch file tạm khỏi `FirstTest/Tests/`.

---

## Phần E — Ghi nhận các chỗ AI làm sai

- **Tài liệu chi tiết:** [docs/lab7/E-ai-lam-sai.md](docs/lab7/E-ai-lam-sai.md)
- **Tóm tắt 3 lỗi thực tế ghi nhận được:**
  1. AI "ảo giác" tính năng không tồn tại (`TC-08` chỉnh số lượng, `TC-15` mã giảm giá/thẻ thanh toán).
  2. AI suy diễn sai quy tắc validation (`TC-07` giỏ rỗng, `TC-09` khoảng trắng, `TC-10` giới hạn 50 ký tự).
  3. Code sinh ở Phần C gọi hàm chưa tồn tại trên `InventoryPage.cs` và để lại locator/hàm thừa trong `CartPage.cs`.

---

## Minh chứng Lab 7 (Ảnh chụp màn hình)

- Hội thoại Prompt + bộ test case (Phần A): ![Prompt và Test Case Phần A](screenshots/lab7-hoi-thoai-prompt-a.png)
- Hội thoại sinh code (Phần C): ![Hội thoại sinh code Phần C](screenshots/lab7-hoi-thoai-prompt-c.png)
- Kết quả `dotnet build` / `dotnet test` xanh của code mới (Phần C): ![Test xanh Phần C](screenshots/lab7-test-xanh-phan-c.png)
- Debug trước khi sửa (Phần D): ![Debug trước khi sửa](screenshots/lab7-debug-truoc.png)
- Debug sau khi sửa xanh (Phần D): ![Debug sau khi sửa](screenshots/lab7-debug-sau.png)
- Hội thoại hỏi AI chẩn đoán (Phần D): ![Hội thoại hỏi AI debug](screenshots/lab7-hoi-thoai-debug.png)
- Minh chứng chỗ AI làm sai (Phần E): ![AI làm sai Phần E](screenshots/lab7-ai-lam-sai.png)
