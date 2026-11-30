# Chứng minh GitHub Actions CI hoạt động (Đỏ → Xanh)

Tài liệu này ghi nhận quá trình kiểm chứng workflow `.github/workflows/tests.yml` phát hiện lỗi khi có test sai và phục hồi xanh sau khi sửa lỗi trên nhánh `ci/chung-minh-do-xanh`.

---

## 1. Giai đoạn 1 — Cố tình làm sai 1 ca kiểm thử (CI ĐỎ)

- **Nhánh:** `ci/chung-minh-do-xanh`
- **Commit cố tình sai:** `12ddc82` (`test: co tinh lam sai 1 ca de chung minh ci do`)
- **Thay đổi:** Trong `FirstTest/Tests/UnitTest1.cs`, sửa kỳ vọng của ca `OpenExampleSite_TitleIsCorrect` từ `"Example Domain"` thành `"Sai Co Tinh De Chung Minh CI Do"`.
- **Kết quả CI:** **ĐỎ (`failure`, 55s)** — Thời điểm: `2026-11-30 09:52:14 (+07:00)` (`2026-11-30T02:52:14Z`)
- **URL lần chạy ĐỎ:** https://github.com/lephuan586-del/SOF3091_LAB1_NHOM4_SD22301/actions/runs/46343510915
- **Ca kiểm thử thất bại:** `OpenExampleSite_TitleIsCorrect`
- **Thông báo lỗi trích xuất:**
  ```text
  Assert.That(title, Is.EqualTo("Sai Co Tinh De Chung Minh CI Do"))
  Expected: "Sai Co Tinh De Chung Minh CI Do"
  But was:  "Example Domain"
  ```

---

## 2. Giai đoạn 2 — Sửa lại ca kiểm thử (CI XANH)

- **Commit sửa:** `fix: sua lai ca test de ci xanh` (hoàn tác kỳ vọng trong `FirstTest/Tests/UnitTest1.cs` về `"Example Domain"` và bổ sung tài liệu này).
- **Cách sửa:** Khôi phục đúng tiêu đề trang `example.com` (`"Example Domain"`).
- **URL lần chạy XANH trên nhánh `ci/chung-minh-do-xanh`:**
  - Push: https://github.com/lephuan586-del/SOF3091_LAB1_NHOM4_SD22301/actions/runs/46344735410 (53s, XANH)
  - Pull Request #4: https://github.com/lephuan586-del/SOF3091_LAB1_NHOM4_SD22301/actions/runs/46344739504 (46s, XANH)

---

## 3. Trạng thái CI mới nhất trên nhánh `main`

- **Commit:** `e6e0b56` (`Merge pull request #3 from lephuan586-del/docs/readme-capstone`)
- **Kết quả CI:** **XANH (`success`, 54s)** — Thời điểm: `2026-11-30 09:50:11 (+07:00)` (`2026-11-30T02:50:11Z`)
- **URL lần chạy XANH trên `main`:** https://github.com/lephuan586-del/SOF3091_LAB1_NHOM4_SD22301/actions/runs/46343310545
