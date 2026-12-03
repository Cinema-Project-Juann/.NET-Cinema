# Kịch bản thuyết trình — Hệ thống đặt vé xem phim (ASP.NET Core 8)

Khoảng **12–15 phút** nói và demo, cộng 5 phút hỏi đáp.

Cách đọc:
- `[MÀN HÌNH]` là chỗ bạn chuyển màn hình hoặc thao tác.
- Phần chữ thường là lời nói.
- Không cần đọc thuộc: nắm ý chính của từng phần rồi nói bằng lời của mình.

---

## 0. Chuẩn bị trước khi lên (5 phút trước giờ)

- [ ] `docker compose up -d --build`, hoặc chạy backend `:5000` và frontend.
- [ ] Mở sẵn 4 tab trình duyệt:
  1. Trang khách hàng (React).
  2. Console quản trị `http://localhost:5000/admin`, đã đăng nhập `admin@cinema.local / admin123`.
  3. Swagger `http://localhost:5000/swagger`.
  4. Một cửa sổ ẩn danh, đăng nhập `customer@cinema.local / customer123`, để demo realtime.
- [ ] Mở VS Code ở thư mục gốc, có sẵn `Program.cs` và `Services/BookingService.cs`.
- [ ] Mở sẵn terminal, gõ sẵn `make test` (chưa Enter).

---

## 1. Mở đầu (1 phút)

> Xin chào mọi người, hôm nay em xin giới thiệu đồ án **hệ thống đặt vé xem phim trực tuyến**,
> viết bằng **ASP.NET Core 8** với **PostgreSQL**.
>
> Hệ thống giải quyết bài toán của một rạp chiếu phim thực tế:
> - **khách hàng** xem phim, chọn ghế, thanh toán online và nhận vé QR;
> - **nhân viên** bán vé tại quầy, soát vé;
> - **quản trị viên** quản lý phim, phòng chiếu, suất chiếu, giá vé, khuyến mãi và xem báo cáo
>   doanh thu.
>
> Em sẽ trình bày theo thứ tự: kiến trúc → demo phía khách hàng → demo phía quản trị → những điểm
> kỹ thuật em thấy đáng chú ý nhất → kiểm thử.

---

## 2. Kiến trúc tổng quan (2 phút)

`[MÀN HÌNH]` Mở `AGENTS.md`, cho mọi người xem bảng "three faces".

> Điểm đặc biệt đầu tiên: **một project ASP.NET Core duy nhất phục vụ ba "mặt"**, cùng dùng chung
> tầng nghiệp vụ.
>
> 1. **RESTful API** `/api/v1` trả JSON theo một định dạng thống nhất
>    `{ code, message, data, reason, details }`, xác thực bằng **JWT**.
> 2. **Console quản trị viết bằng ASP.NET Core MVC / Razor**, dùng **cookie** để xác thực. Phần
>    quản lý Phim và Người dùng là MVC đúng chuẩn: form strongly-typed, validate bằng data
>    annotations, `ModelState`, chống CSRF bằng antiforgery token, và mô hình
>    Post/Redirect/Get.
> 3. **Website khách hàng viết bằng React**, gọi chính API ở trên.
>
> Cả ba mặt **gọi chung các Service**, nên mọi quy tắc nghiệp vụ chỉ viết đúng một lần. Ví dụ, quy
> tắc "phim đã có suất chiếu thì không được sửa thời lượng" vẫn đúng dù người dùng sửa qua API hay
> qua form MVC.

`[MÀN HÌNH]` Mở `Program.cs`, lướt qua phần đăng ký service và authentication.

> Một chi tiết hay: em cấu hình một **scheme xác thực "Smart"**. Request có header
> `Authorization` thì dùng JWT, không có thì dùng cookie. Nhờ vậy cùng một API phục vụ được cả
> React lẫn console Razor.
>
> Cơ sở dữ liệu theo hướng **EF Core Code-First**: 28 bảng, 26 khóa ngoại, quản lý bằng migration.
> Khi khởi động, ứng dụng **tự migrate và nạp dữ liệu mẫu**. Nếu thiếu cấu hình bí mật (chuỗi kết
> nối, JWT secret) thì ứng dụng **từ chối khởi động**, chứ không chạy với cấu hình hỏng.

---

## 3. Demo phía khách hàng (3 phút)

`[MÀN HÌNH]` Tab React → trang chủ.

> Đây là trang chủ: banner, phim đang chiếu, phim sắp chiếu. Em chọn một phim → chọn ngày và suất.

`[MÀN HÌNH]` Vào màn chọn ghế. **Đặt tab ẩn danh cạnh bên**, cùng một suất chiếu.

> Đây là tính năng em tâm đắc nhất: **sơ đồ ghế realtime**. Khi em chọn ghế ở cửa sổ này…

`[MÀN HÌNH]` Chọn 2 ghế ở cửa sổ 1, để mọi người thấy cửa sổ 2 đổi màu ngay.

> …thì ở cửa sổ của khách khác, ghế đó **lập tức chuyển sang "đang giữ"**, không cần tải lại
> trang. Em dùng **Server-Sent Events**: server đẩy sự kiện `held / sold / available` tới mọi người
> đang xem suất đó.
>
> Ghế được **giữ 10 phút**. Hết giờ mà chưa thanh toán thì một job nền chạy mỗi 30 giây sẽ trả ghế
> lại và báo cho mọi người.

`[MÀN HÌNH]` Chọn combo bắp nước → nhập mã giảm giá → sang bước thanh toán.

> Giá vé không cố định mà do **pricing engine** tính: giá gốc theo loại ghế (thường, VIP, đôi,
> giường nằm), cộng các quy tắc theo ngày trong tuần, khung giờ, ngày lễ, có độ ưu tiên.

`[MÀN HÌNH]` Bấm thanh toán → cổng thanh toán giả lập → bấm "Thanh toán thành công".

> Phần thanh toán em mô phỏng đúng luồng của cổng thật như VNPay/MoMo:
> - cổng gọi lại server qua **IPN có chữ ký HMAC-SHA256**, sai chữ ký là bị từ chối;
> - có đối soát khi khách quay về trang kết quả;
> - nếu đã trả tiền mà ghế không còn để xuất vé, hệ thống **tự hoàn tiền**.
>
> Cổng giả lập có 5 nút để test đủ tình huống: thành công, từ chối, hủy, sai số tiền, và không gửi
> IPN.

`[MÀN HÌNH]` Trang đặt vé thành công → vé có mã QR → trang "Tài khoản / Vé của tôi".

---

## 4. Demo phía quản trị — MVC Razor (3–4 phút)

`[MÀN HÌNH]` Tab console `/admin`, trang Tổng quan.

> Đây là console cho nhân viên và quản trị. Dashboard có doanh thu theo ngày, theo phương thức
> thanh toán, phân tích **Pareto** phim và phòng chiếu đóng góp doanh thu nhiều nhất, cảnh báo vận
> hành và tỉ lệ lấp đầy hôm nay.

`[MÀN HÌNH]` Danh mục → Phim → **Thêm mới** → bấm Lưu khi để trống.

> Màn Phim là **MVC thuần**: danh sách, tìm kiếm và phân trang đều làm phía server. Em cố tình bấm
> Lưu khi để trống: form được render lại kèm lỗi từng trường, nhờ **data annotations** và
> `ModelState`. Upload poster cũng đi qua form; file được kiểm tra dung lượng, định dạng và cả
> **magic bytes**, nên không thể đổi đuôi một file độc hại thành `.png` để vượt qua.

`[MÀN HÌNH]` Phòng chiếu → chọn phòng → sơ đồ ghế.

> Phần quản lý phòng có **trình sửa sơ đồ ghế**: đổi loại ghế hàng loạt, gộp hai ghế thành ghế đôi,
> tách ghế, thêm/xóa hàng và cột, nhân bản phòng từ mẫu. Phòng đang có vé bán thì hệ thống chặn các
> thao tác làm hỏng đơn đã bán.

`[MÀN HÌNH]` Quầy vé → bán vé tại quầy (nếu kịp thì demo nhanh).

> Nhân viên bán vé trực tiếp tại quầy, giao bắp nước, tra cứu đơn theo mã vé, và tra cứu khách
> hàng.

`[MÀN HÌNH]` Người dùng → đổi vai trò / khóa tài khoản. Giám sát hệ thống → Nhật ký.

> Mọi thao tác ghi đều được **lưu vào nhật ký kiểm toán (audit log)**. Tab "Công việc nền" cho xem
> và chạy tay các job: dọn ghế hết hạn, gửi email vé, chốt doanh thu cuối ngày, dọn dữ liệu.

---

## 5. Những điểm kỹ thuật nổi bật (2–3 phút)

`[MÀN HÌNH]` Mở `Services/BookingService.cs`, tìm `FOR UPDATE`.

> Đây là những phần em thấy có chiều sâu nhất.
>
> **1. Chống bán trùng ghế khi nhiều người bấm cùng lúc.**
> - Lúc giữ ghế, em khóa dòng trong PostgreSQL bằng `SELECT … FOR UPDATE`, và có ràng buộc unique
>   trong DB làm lớp chặn cuối.
> - Hai người tranh cùng một ghế thì chỉ một người thắng; người kia nhận lỗi rõ ràng chứ không bị
>   trừ tiền oan.
> - Mỗi lần giữ ghế có **số phiên bản (fencing version)**, để một yêu cầu cũ đến muộn không ghi đè
>   được trạng thái mới.
>
> **2. Idempotency.** Mạng chập chờn khiến khách bấm "giữ ghế" hai lần thì cùng một
> `idempotency_key` sẽ trả lại đúng kết quả cũ, không tạo đơn thứ hai. Khách mở hai tab cùng
> suất chiếu thì hai tab được **gộp vào một đơn**.
>
> **3. Bảo mật.**
> - JWT dùng **hai secret riêng** cho access token và refresh token.
> - Refresh token được **xoay vòng**; dùng lại một refresh token cũ thì cả họ token bị thu hồi
>   (phát hiện token bị đánh cắp).
> - **Khóa đăng nhập** 5 phút sau 5 lần sai, tính theo email + IP.
> - **Rate limit** cho đăng nhập, giữ ghế và API công khai.
> - **Chống CSRF** cho console dùng cookie.
> - Tài khoản bị khóa thì **mất quyền ngay lập tức**, không phải chờ token hết hạn.
> - Không có secret nào nằm trong source code.
>
> **4. Log có che dữ liệu cá nhân.** Log ghi các sự kiện nghiệp vụ (đăng nhập, đặt vé, thanh toán,
> hoàn tiền) nhưng email bị che thành `n***@gmail.com`.

---

## 6. Kiểm thử (1 phút)

`[MÀN HÌNH]` Terminal → Enter `make test`.

> Về kiểm thử, em có ba lớp:
> - **51 unit test** cho validation, kiểm tra file upload, khóa đăng nhập, JWT, cấu hình khởi động.
> - **21 integration test** chạy **toàn bộ ứng dụng thật** trên một database test riêng, kiểm tra
>   cả API lẫn luồng MVC: validate form, CSRF, open redirect, phân quyền.
> - **Playwright end-to-end**: mở trình duyệt thật, đi qua từng màn hình.
>
> Toàn bộ test case có bảng mục tiêu, đầu vào, kết quả mong đợi, kết quả thực tế trong
> `docs/TEST_CASES.md`.

`[MÀN HÌNH]` Kết quả: 72/72 passed.

---

## 7. Kết luận (30 giây)

> Tóm lại, hệ thống có:
> - đủ luồng nghiệp vụ của một rạp phim: từ bán vé online, realtime, thanh toán, hoàn tiền tới bán
>   tại quầy, soát vé và báo cáo;
> - kết hợp MVC, REST API và SPA trong cùng một project, dùng chung tầng nghiệp vụ;
> - các vấn đề thực tế như tranh chấp ghế, thanh toán, bảo mật và kiểm thử đều được xử lý.
>
> Hướng phát triển tiếp: tích hợp cổng thanh toán thật, gửi email qua SMTP thật (hiện đang ghi ra
> file), xuất báo cáo PDF.
>
> Em xin cảm ơn mọi người đã lắng nghe, mời mọi người đặt câu hỏi.

---

## 8. Chuẩn bị hỏi đáp

**Vì sao vừa dùng MVC vừa dùng React?**
> Console quản trị là các form nhập liệu và bảng dữ liệu, phù hợp với MVC render phía server.
> Website khách cần tương tác realtime (sơ đồ ghế), phù hợp với SPA. Cả hai dùng chung Service nên
> không lặp code nghiệp vụ.

**Sao không dùng SignalR/WebSocket cho realtime?**
> Sơ đồ ghế chỉ cần server đẩy xuống một chiều. SSE nhẹ hơn, chạy trên HTTP thường, trình duyệt tự
> kết nối lại khi rớt mạng.

**Hai người bấm cùng một ghế cùng lúc thì sao?**
> Khóa dòng `FOR UPDATE` trong transaction cộng ràng buộc unique trong DB: chỉ một người giữ được
> ghế, người còn lại nhận lỗi ngay.

**Khách trả tiền rồi nhưng mất kết nối thì sao?**
> Cổng gọi IPN thẳng về server, không phụ thuộc trình duyệt của khách. Job nền còn đối soát các
> thanh toán treo.

**Làm sao chắc IPN không bị giả mạo?**
> IPN được ký HMAC-SHA256 bằng secret riêng, và server kiểm tra cả số tiền. Sai chữ ký hoặc sai số
> tiền thì bị từ chối.

**Code-First hay Database-First?**
> Code-First: entity C# → migration → database. Khi khởi động, app tự áp dụng migration.
> Repo có kèm file dump `backend/database/cinema.sql`.

**Thanh toán và email có phải thật không?**
> Hiện là giả lập, nhưng đúng giao thức của cổng thật (chữ ký, IPN, return URL); email vé được ghi
> ra file. Thay bằng cổng và SMTP thật chỉ cần đổi lớp provider.

---

## Mẹo khi trình bày

- Nếu demo realtime lỗi mạng, chuyển ngay sang giải thích bằng code ở phần 5, đừng dừng lại sửa.
- Chạy `make test` trong lúc nói phần 6 (mất khoảng 30–60 giây), đừng để màn hình đứng chờ.
- Thời gian ít thì cắt phần 4 còn Phim (MVC) + Dashboard, nhưng **giữ phần realtime và phần 5**:
  đó là hai chỗ gây ấn tượng nhất.
