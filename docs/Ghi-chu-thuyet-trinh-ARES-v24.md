# ARES Toys v24 • Ghi chú bảo vệ đồ án

## Mở đầu và chọn xe (trang 1–4)
Kính thưa hội đồng, nhóm em xin trình bày ARES Toys qua một câu hỏi. Nếu khách muốn đặt một chiếc coupe đỏ vào ô tủ dài 20 cm thì nên mua phiên bản nào? Với xe thật dài 450 cm, chia cho 18 ta được 25 cm. Chia cho 43 ta được khoảng 10,5 cm. Nếu chỉ xét chiều dài, bản 1:43 vừa ô tủ. Khi trình diễn bản 1:18, hãy nói rõ đây là lượt mua thử riêng.

Nhóm khảo sát tài liệu trực tuyến về đấu giá tự động của eBay, quản lý kho theo địa điểm của Shopify và thanh toán VNPAY Sandbox. Đây là khảo sát tài liệu. Nhóm không dùng số liệu phỏng vấn khách hàng.

## Đặt đơn và xác nhận thanh toán (trang 5–6)
Khi khách xác nhận, giao diện Vue 3 gửi yêu cầu qua Axios. Spring Security kiểm tra quyền truy cập. Controller nhận yêu cầu, lớp xử lý nghiệp vụ kiểm tra dữ liệu và dùng JPA để ghi đơn. Giao diện đọc kết quả JSON để hiển thị mã đơn.

Lược đồ database/05_schema_mssql.sql có 74 bảng và 33 khóa ngoại. Từ orders.id tra order_item.order_id để xem từng dòng hàng. Từ orders.user_id tra users.id để tìm tài khoản liên quan. payment_transactions.order_code dùng để đối chiếu theo mã đơn. Đây là liên kết logic, SQL Server không áp đặt khóa ngoại ở cột này.

Nếu cổng thanh toán gửi lại kết quả, máy chủ kiểm tra giao dịch trùng và khóa đơn theo mã khi cập nhật. Tác vụ nền hỗ trợ đối soát đơn chờ. Việc khách quay về trình duyệt chưa đủ để kết luận đã thu tiền.

## Vận hành cửa hàng (trang 7–8)
Khi bán tại quầy, nhân viên mở ca, tạo đơn và đối chiếu tiền khi đóng ca. warehouse_stock cho biết số lượng tại kho. stock_movement giúp truy vết một lần tăng hoặc giảm. Dữ liệu chấm công và bảng lương phục vụ quản lý nhân sự.

Khi đấu giá, phân biệt mức tối đa người mua cho phép với giá đang hiển thị. auction lưu phiên, bid lưu lượt trả giá và auction_proxy_bid lưu giới hạn trả giá tự động.

## Cộng đồng và CRUD (trang 9–10)
Quản trị viên có thể tạo, xem, sửa và xóa bài báo. Với sản phẩm, có thể ngừng hiển thị khi dừng bán. Với đơn hàng, thao tác hủy đổi trạng thái để giữ lịch sử. Vì vậy không nên minh họa thao tác xóa bằng cách xóa bản ghi đơn.

## Demo và phản biện (trang 11–12)
Chuẩn bị một biến thể còn hàng trong dữ liệu thử. Ghi lại mã đơn, mở trang quản trị và đối chiếu trạng thái. Nếu cổng thử nghiệm chưa phản hồi, giữ trạng thái chờ và giải thích cơ chế đối soát. Bot Hub hỗ trợ Zalo, Telegram và Discord theo quyền người dùng.

Trong lần kiểm thử v24, 8/8 ca tích hợp đã chọn cho Bot Hub và nhân sự đạt trên H2. Vitest đạt 5/5 sau khi tăng thời gian chờ lên 20 giây. Các ca này chưa chứng minh khả năng xử lý đồng thời trên SQL Server. Một thử nghiệm tiếp theo là cho hai khách cùng mua chiếc cuối cùng rồi kiểm tra số đơn thành công và tồn kho còn lại.

Nhóm em xin cảm ơn hội đồng đã lắng nghe. Chúng em xin tiếp nhận câu hỏi và góp ý.
