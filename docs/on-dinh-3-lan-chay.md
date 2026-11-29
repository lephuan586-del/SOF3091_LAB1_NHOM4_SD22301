# Kiểm chứng độ ổn định bộ kiểm thử (3 lần chạy liên tiếp)

- **Ngày kiểm chứng:** 2026-11-29
- **Môi trường:** Windows (PowerShell), .NET 10.0, Chrome Headless (`Headless = true`), chạy song song cấp Fixture (`ParallelScope.Fixtures`, `LevelOfParallelism(4)`).
- **Lệnh thực thi:** `dotnet test FirstTest.slnx --no-build --logger "console;verbosity=minimal"` (lần 3 kèm `--logger "trx;LogFileName=ketqua.trx"` và sinh `reports/ketqua.html`).

| Lần chạy | Tổng số ca | Đậu (Passed) | Rớt (Failed) | Bỏ qua (Skipped) | Thời lượng (NUnit) | Tổng thời gian lệnh | Kết quả |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| Lần 1 | 27 | 27 | 0 | 0 | 1 m 24 s | 88.08s | XANH |
| Lần 2 | 27 | 27 | 0 | 0 | 1 m 19 s | 83.73s | XANH |
| Lần 3 | 27 | 27 | 0 | 0 | 1 m 17 s | 81.94s | XANH |

**Kết luận:** 3/3 lần chạy đạt 27/27 ca Passed (0% rớt, 0 ca chập chờn).
