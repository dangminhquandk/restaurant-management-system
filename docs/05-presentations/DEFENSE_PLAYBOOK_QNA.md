# CẨM NANG VẤN ĐÁP BẢO VỆ ĐỒ ÁN CUỐI KỲ (DEFENSE PLAYBOOK & VIVA Q&A)

> **Học phần:** IT3180 — Nhập môn Công nghệ Phần mềm (Trường CNTT&TT — ĐH Bách khoa Hà Nội)  
> **Đề tài:** Hệ thống Quản lý Nhà hàng Thực tế (*Restaurant Management System — RMS*)  
> **Giảng viên hướng dẫn & chấm phản biện:** TS. Nguyễn Nhất Hải  
> **Phiên bản phát hành:** `BL-05 (v1.1.1 — Pre-Demo Hardening)` — Nhóm 1 (5 thành viên)

---

## 1. Bản đồ Phân công Trách nhiệm Chi tiết tới Mức `File : Symbol : Line`

Bảng dưới đây đối chiếu rành mạch vai trò quy trình CNPM và phạm vi mã nguồn mà từng thành viên chịu trách nhiệm giải trình trực tiếp khi giảng viên mở IDE hỏi vấn đáp (`20%`/thành viên):

### 1.1 Đặng Minh Quân (`202416323`) — Nhóm trưởng, Kế hoạch, CSDL & Backend Realtime
- **Hồ sơ CNPM phụ trách:** [PROJECT_MANAGEMENT_PLAN.md](../01-project-management/PROJECT_MANAGEMENT_PLAN.md) (4P, WBS 4 Sprint, Gantt, RMMM), [PRODUCT_BACKLOG.md](../01-project-management/PRODUCT_BACKLOG.md), [schema.sql](../03-design/schema.sql) (3NF DDL).
- **Mã nguồn chịu trách nhiệm chính (`file:symbol:line`):**
  - [DiningTable.java](../../backend/src/main/java/com/hust/rms/domain/entity/DiningTable.java#L41-L43) — `@Version private Long version`: Khóa lạc quan chống mở trùng bàn đồng thời (`NFR-02`).
  - [TableService.java](../../backend/src/main/java/com/hust/rms/service/TableService.java#L138-L174) — `TableService#openTable`: Kiểm tra `expectedVersion`, chuyển trạng thái `AVAILABLE -> OCCUPIED`, phát sự kiện bàn.
  - [TableService.java](../../backend/src/main/java/com/hust/rms/service/TableService.java#L186-L409) — `transferTable` & `mergeTables`: Sắp xếp tăng dần ID bàn (`orderedIds`) trước khi nạp nhằm triệt tiêu Deadlock khi gộp đơn ACID.
  - [OrderCodeGenerator.java](../../backend/src/main/java/com/hust/rms/service/OrderCodeGenerator.java#L39-L48) — `nextUniqueCode`: Thành phần sinh mã đơn `ORD-yyyyMMdd-XXXX` tách riêng theo Chương 8 (`PR #8`).
  - [TableStateMachine.java](../../backend/src/main/java/com/hust/rms/domain/state/TableStateMachine.java#L19-L51) & [OrderItemStateMachine.java](../../backend/src/main/java/com/hust/rms/domain/state/OrderItemStateMachine.java#L16-L61) — Máy trạng thái hữu hạn (State Pattern).
  - [WebSocketConfig.java](../../backend/src/main/java/com/hust/rms/config/WebSocketConfig.java#L64-L129) & [StompBroadcastListener.java](../../backend/src/main/java/com/hust/rms/event/StompBroadcastListener.java#L21-L58) — Kênh STOMP `/ws` (heartbeat `10s/10s`), xác thực JWT trên frame `CONNECT`, kiểm tra xác thực trên `SUBSCRIBE`, chặn client `SEND /topic/**` và phát tin `@TransactionalEventListener(AFTER_COMMIT)`.

### 1.2 Đào Trần Hoàng Hải (`202416190`) — Thiết kế Giao diện & Frontend POS / KDS
- **Hồ sơ CNPM phụ trách:** [UI_UX_EVALUATION.md](../03-design/UI_UX_EVALUATION.md) (Phân tích tác vụ chuẩn Chương 7.2, quy tắc $\le 3$ chạm, khảo sát 5 tiêu chí sử dụng).
- **Mã nguồn chịu trách nhiệm chính (`file:symbol:line`):**
  - [FloorMapPage.tsx](../../frontend/src/features/pos/FloorMapPage.tsx#L1-L493) — Sơ đồ bàn 4 màu + hình thái kép (nhãn chữ + icon chống mù màu), xử lý `409 Conflict` tự làm mới tức thì.
  - [OrderPadPage.tsx](../../frontend/src/features/pos/OrderPadPage.tsx#L140-L300) — Màn hình gọi món 3 chạm, tìm kiếm tiếng Việt không dấu, nhận sự kiện khóa món `/topic/menu/availability` mà không làm mất giỏ đang nhập.
  - [usePosCart.ts](../../frontend/src/features/pos/usePosCart.ts#L18-L97) — Custom Hook giỏ gọi thêm bất biến tách từ `OrderPadPage` theo Chương 8 (`PR #9`).
  - [KdsBoardPage.tsx](../../frontend/src/features/kds/KdsBoardPage.tsx#L1-L663) — Màn hình Bếp nền tối độ tương phản cao, sắp xếp FIFO, đồng hồ đếm thời gian chờ SLA, chuông Web Audio API và ngăn kéo **Báo Hết Món** nhanh.
  - [useStompClient.ts](../../frontend/src/hooks/useStompClient.ts#L53-L211) — Quản lý kết nối STOMP tự động reconnect sau 3 giây và kích hoạt callback đồng bộ bù dữ liệu (`NFR-04`).

### 1.3 Vũ Anh Tuấn (`202416635`) — Quản lý Cấu hình (SCM, CI/CD, Docker) & Bảo mật / Quản trị Admin
- **Hồ sơ CNPM phụ trách:** [SCM_PLAN.md](../01-project-management/SCM_PLAN.md), [ci.yml](../../.github/workflows/ci.yml), [CHANGELOG.md](../../CHANGELOG.md).
- **Mã nguồn chịu trách nhiệm chính (`file:symbol:line`):**
  - [SecurityConfig.java](../../backend/src/main/java/com/hust/rms/config/SecurityConfig.java#L50-L90) & [AuthService.java](../../backend/src/main/java/com/hust/rms/service/AuthService.java#L37-L80) — Stateless JWT HS256, BCrypt (`strength=10`), phân quyền RBAC (`ADMIN`, `STAFF`, `KITCHEN`).
  - [UserService.java](../../backend/src/main/java/com/hust/rms/service/UserService.java#L144-L157) — `ensureNotRemovingLastActiveAdmin`: Chốt chặn không cho khóa hoặc hạ quyền tài khoản `ADMIN` hoạt động cuối cùng.
  - [MenuService.java](../../backend/src/main/java/com/hust/rms/service/MenuService.java#L56-L157), [AdminMenuPage.tsx](../../frontend/src/features/admin/AdminMenuPage.tsx), [AdminTablesPage.tsx](../../frontend/src/features/admin/AdminTablesPage.tsx), [AdminUsersPage.tsx](../../frontend/src/features/admin/AdminUsersPage.tsx) — Phân hệ quản trị danh mục, xóa mềm món ăn (`deleted_at`) bảo toàn khóa ngoại lịch sử hóa đơn.
  - [docker-compose.yml](../../docker-compose.yml), [backend/Dockerfile](../../backend/Dockerfile), [frontend/Dockerfile](../../frontend/Dockerfile) & [nginx.conf](../../frontend/nginx.conf) — Multi-stage Alpine containers, non-root user `rms:rms`, WebSocket Upgrade proxy và healthcheck chuỗi phụ thuộc.

### 1.4 Bùi Đại Nghĩa (`202416302`) — Kiểm thử Chất lượng (V&V), Độ phủ JaCoCo & Tổng hợp Hồ sơ
- **Hồ sơ CNPM phụ trách:** [SRS_v1.0.md](../02-requirements/SRS_v1.0.md) (kèm ma trận RTM), [STP_v1.0.md](../04-testing-qa/STP_v1.0.md), [MAINTENANCE_LOG.md](../04-testing-qa/MAINTENANCE_LOG.md) & tổng hợp [Bao_cao_BTL_IT3180_Nhom1_Final.docx](Bao_cao_BTL_IT3180_Nhom1_Final.docx).
- **Mã nguồn kiểm thử chịu trách nhiệm chính (`file:symbol:line` — Kiểm thử chéo độc lập theo `Bai 09` P11):**
  - [pom.xml](../../backend/pom.xml#L126-L181) — Cấu hình `jacoco:check` (`LINE >= 80%`, `BRANCH >= 75%`).
  - [StateMachineWhiteBoxTest.java](../../backend/src/test/java/com/hust/rms/StateMachineWhiteBoxTest.java) & [Crc16AndVietQrUnitTest.java](../../backend/src/test/java/com/hust/rms/Crc16AndVietQrUnitTest.java) — Kiểm thử hộp trắng máy trạng thái và vector chuẩn CRC16 (`"123456789" -> 29B1`).
  - [TableConcurrencyIntegrationTest.java](../../backend/src/test/java/com/hust/rms/TableConcurrencyIntegrationTest.java) & [WebSocketStompLatencyIntegrationTest.java](../../backend/src/test/java/com/hust/rms/WebSocketStompLatencyIntegrationTest.java) — Kiểm thử đồng thời 5 luồng `@Version` và độ trễ STOMP `< 1s`.
  - [RealtimeOperationsPaymentReportIntegrationTest.java](../../backend/src/test/java/com/hust/rms/RealtimeOperationsPaymentReportIntegrationTest.java) & 4 bộ `*BranchUnitTest.java` trong `backend/src/test/java/com/hust/rms/service/` — Kiểm thử độc lập toàn bộ luồng thanh toán/báo cáo của Khôi và bàn/đơn của Quân (`97.7% Line / 87.4% Branch`).

### 1.5 Nguyễn Đăng Khôi (`202416535`) — Phân tích Nghiệp vụ, Thanh toán VietQR Động & Báo cáo Doanh thu
- **Hồ sơ CNPM phụ trách:** Phối hợp khảo sát nghiệp vụ & đặc tả Use Case trong [SRS_v1.0.md](../02-requirements/SRS_v1.0.md), tham gia đề xuất [ADR-0004-vietqr-emvco-dynamic-payload.md](../03-design/adr/ADR-0004-vietqr-emvco-dynamic-payload.md).
- **Mã nguồn chịu trách nhiệm chính (`file:symbol:line`):**
  - [Crc16Util.java](../../backend/src/main/java/com/hust/rms/common/util/Crc16Util.java#L17-L34) — `computeHex`: Thuật toán CRC-16/CCITT-FALSE (`poly=0x1021`, `init=0xFFFF`).
  - [EmvCoVietQrBuilder.java](../../backend/src/main/java/com/hust/rms/common/util/EmvCoVietQrBuilder.java#L22-L56) — `buildDynamicVietQr`: Đóng gói cấu trúc cây TLV chuẩn NAPAS 247 (`AID A000000727`, `QRIBFTTA`, Tag `54` số tiền động, Tag `62.08` mã hóa đơn, Tag `63` CRC).
  - [PaymentService.java](../../backend/src/main/java/com/hust/rms/service/PaymentService.java#L46-L154), [CashPaymentStrategy.java](../../backend/src/main/java/com/hust/rms/domain/payment/CashPaymentStrategy.java#L22-L32), [VietQRPaymentStrategy.java](../../backend/src/main/java/com/hust/rms/domain/payment/VietQRPaymentStrategy.java#L30-L58) — Strategy Pattern chốt thanh toán ACID.
  - [ReportService.java](../../backend/src/main/java/com/hust/rms/service/ReportService.java#L49-L152), [SettingService.java](../../backend/src/main/java/com/hust/rms/service/SettingService.java#L50-L118) & [AuditLogService.java](../../backend/src/main/java/com/hust/rms/service/AuditLogService.java#L27-L50) — Thống kê doanh thu theo múi giờ `Asia/Ho_Chi_Minh`, Top 10 món, cấu hình BIN/STK VietQR và Nhật ký kiểm toán.
  - [PaymentModal.tsx](../../frontend/src/features/pos/PaymentModal.tsx#L1-L406), [PrintableReceipt.tsx](../../frontend/src/features/pos/PrintableReceipt.tsx#L1-L123), [OrderHistoryPage.tsx](../../frontend/src/features/pos/OrderHistoryPage.tsx#L1-L337) & [AdminDashboardPage.tsx](../../frontend/src/features/admin/AdminDashboardPage.tsx#L1-L752) — Giao diện VietQR SVG, in hóa đơn nhiệt `@media print`, tra cứu lịch sử đơn và biểu đồ quản trị.

---

## 2. Kịch bản Demo Live 5 Phút Không Chết Sân Khấu

1. **Phút 0:00 – 0:45 (Hạ tầng & SCM):** Mở `docker compose -p rms ps` chứng minh 3 container (`rms-postgres`, `rms-backend`, `rms-frontend`) đều `healthy`, mở nhanh GitHub Releases `v0.1.0-srs -> v0.2.0-design -> v0.3.0-alpha -> v0.9.0-rc -> v1.0.0 -> v1.1.1`.
2. **Phút 0:45 – 2:00 (Song hành POS & KDS Realtime):** Chia đôi màn hình: bên trái đăng nhập `staff1/staff123` (`/pos/tables`), bên phải đăng nhập `kitchen1/kitchen123` (`/kds`). Mở bàn `T1-01`, chọn 3 món kèm ghi chú `"Ít cay, không hành"`, bấm **Gửi bếp ngay** → bên KDS nổ thẻ vàng tức thì (`< 1s`) kèm tiếng chuông.
3. **Phút 2:00 – 3:00 (Khóa Hết Món 2 chiều & Quy tắc Hủy món RBAC):** Trên KDS chuyển 1 món sang `COOKING`, 1 món sang `READY`, sau đó mở **Báo Hết Món** gạt tắt 1 món → bên POS hiện toast cảnh báo và khóa thẻ món `"Tạm hết"` ngay mà không mất giỏ đang chọn. Thử dùng `staff1` hủy món đang `COOKING` để chứng minh hệ thống chặn `403 Forbidden`.
4. **Phút 3:00 – 4:15 (VietQR Động EMVCo & Dọn bàn):** Tại POS bấm **Thanh toán** → chọn tab **VietQR NAPAS**, mời giảng viên dùng ứng dụng ngân hàng trên điện thoại quét trực tiếp màn hình để kiểm chứng tự điền đúng số tiền và nội dung `THANHTOAN ORD-...`. Bấm **Xác nhận đã nhận tiền** → bàn chuyển sang `CLEANING` → bấm **Xác nhận dọn xong** về `AVAILABLE`.
5. **Phút 4:15 – 5:00 (Báo cáo Quản trị & Audit Log):** Đăng nhập `admin/admin123` vào `/admin/dashboard` xem doanh thu tăng tức thì, Top 10 món bán chạy, Cấu hình BIN/STK VietQR động và vết `PAYMENT_CONFIRMED` / `MENU_AVAILABILITY_CHANGED` trong Nhật ký kiểm toán.

---

## 3. Bộ 15 Câu Hỏi Vấn Đáp Sâu & Đáp Án Trọng Tâm (Phong cách TS. Nguyễn Nhất Hải)

### Câu 1 (Chương 2 & 3 — Quy trình): *Vì sao nhóm chọn Scrum kết hợp 5 mốc Baseline cứng thay vì Waterfall hay Scrum thuần túy không tài liệu?*
- **Trả lời:** Đặc thù học phần IT3180 đòi hỏi vừa kiểm chứng sớm rủi ro kỹ thuật (đồng bộ WebSocket KDS, khóa lạc quan `@Version`), vừa có hồ sơ chuẩn hóa để kiểm soát chất lượng. Nhóm chia 4 Sprint ngắn 2 tuần theo Scrum để bàn giao phần mềm chạy được sớm từ `v0.3.0-alpha`, nhưng khóa chặt **5 Đường cơ sở (Baselines `BL-01` đến `BL-05`)** theo Quản lý Cấu hình Chương 5: hợp đồng `SRS_v1.0.md` và `SDD_v1.0.md` + `schema.sql` được đóng băng ở đầu dự án để Backend và Frontend phát triển song song không lệch chuẩn (*Contract-First*).

### Câu 2 (Chương 4 — Thương lượng yêu cầu): *Tại sao nhóm loại bỏ tích điểm thành viên (Loyalty) và webhook ngân hàng tự động khỏi phạm vi `Must-have`?*
- **Trả lời:** Dựa trên kỹ thuật phân loại **MoSCoW** (`Bai 06_1`), giá trị cốt lõi của quán ăn Dine-in 20–50 bàn là tốc độ quay vòng bàn, truyền tin POS–KDS không rớt đơn và tính tiền chính xác. Webhook đối soát ngân hàng thật phụ thuộc hợp đồng pháp nhân bên thứ ba và hạ tầng public HTTPS vượt ngoài môi trường LAN nội bộ; thay vào đó, nhóm tự cài đặt bộ sinh **VietQR động chuẩn EMVCo TLV + CRC16** để khách quét đúng số tiền 100%, còn thu ngân đối chiếu biên lai và bấm xác nhận ACID. Cách cắt phạm vi này giữ hệ thống gọn, tự chủ 100% offline/LAN và không nợ kỹ thuật.

### Câu 3 (Chương 5 — SCM): *Nếu ở Sprint 3 phát hiện cần sửa cột trong CSDL đã đóng băng ở `BL-02`, nhóm xử lý thế nào theo quy trình Kiểm soát Thay đổi?*
- **Trả lời:** Tuyệt đối không sửa trực tiếp vào tệp migration cũ `V1__init_schema.sql` vì sẽ làm gãy checksum của Flyway và vi phạm tính bất biến của Baseline `BL-02`. Theo `SCM_PLAN.md`, thành viên phải mở Issue loại *Change Request*, đánh giá tác động lên ERD, Entity, DTO và Test (`RTM`), tạo migration tăng tiến mới (`V3__...sql`) trên nhánh riêng, chạy pass toàn bộ CI và được thành viên phụ trách quản lý cấu hình (SCM) duyệt PR trước khi hợp nhất vào `develop`.

### Câu 4 (Chương 6 — Mô hình hóa): *Làm sao đảm bảo Sơ đồ Luồng Dữ liệu (DFD), Máy trạng thái (FSM) trong SRS và mã nguồn Java không mâu thuẫn nhau?*
- **Trả lời:** Nhóm ánh xạ 1–1 các mô hình phân tích sang cấu trúc mã nguồn:
  1. Hai máy trạng thái trong `SRS Mục 5.2` được hiện thực trực tiếp thành hai lớp miền độc lập `TableStateMachine` và `OrderItemStateMachine` — mọi Service bắt buộc gọi `validateTransition()` trước khi ghi DB.
  2. Kho dữ liệu DFD ánh xạ đúng 10 bảng 3NF trong `V1__init_schema.sql` được Hibernate kiểm tra tự động lúc khởi động bằng cấu hình `spring.jpa.hibernate.ddl-auto: validate` (lệch một kiểu cột là ứng dụng từ chối khởi chạy ngay).

### Câu 5 (Chương 7.1 — Kiến trúc & SOLID): *Chỉ ra cụ thể nơi áp dụng nguyên lý Open-Closed (OCP) và Dependency Inversion (DIP) trong mã nguồn?*
- **Trả lời:** Tại `com.hust.rms.domain.payment`, giao diện `PaymentStrategy` định nghĩa hợp đồng trừu tượng `process(Order, ConfirmPaymentRequest)`. Lớp bậc cao `PaymentService` (dòng 45–60) không phụ thuộc vào lớp cụ thể mà nhận `List<PaymentStrategy>` qua Constructor Injection và nạp vào `EnumMap<PaymentMethod, PaymentStrategy>` (**DIP**). Khi cần bổ sung thanh toán thẻ POS hoặc ví điện tử ở giai đoạn bảo trì hoàn thiện, lập trình viên chỉ cần thêm một `@Component` mới cài đặt `PaymentStrategy` mà không phải sửa dòng lệnh `if-else` nào trong `PaymentService#confirmPayment` (**OCP**).

### Câu 6 (Chương 7.1 — Concurrency): *Khi 2 phục vụ cùng bấm "Mở bàn T1-01" tại cùng một mili-giây, điều gì diễn ra dưới mức SQL và giao dịch?*
- **Trả lời:** Thực thể `DiningTable` có trường `@Version private Long version`. Khi hai request cùng đọc `T1-01` ở `version = 0`, cả hai đều vượt qua bước kiểm tra sơ bộ, nhưng khi Hibernate flush câu lệnh `UPDATE dining_tables SET status = 'OCCUPIED', version = 1 WHERE id = ? AND version = 0`, PostgreSQL khóa dòng mức bản ghi cho giao dịch tới trước, cập nhật `version` lên `1` (`1 row affected`). Giao dịch thứ hai thực thi ngay sau đó thấy `0 rows updated`, Hibernate ném `ObjectOptimisticLockingFailureException`, được `GlobalExceptionHandler` dịch thành HTTP `409 Conflict` kèm mã `TABLE_VERSION_CONFLICT`. Nhóm đã kiểm chứng tự động kịch bản này với 5 luồng `CountDownLatch` đồng thời trong `TableConcurrencyIntegrationTest` (`1` luồng `200 OK`, `4` luồng `409 Conflict`, đúng `1` đơn `OPEN` duy nhất được tạo).

### Câu 7 (Chương 7.1 — Deadlock khi Gộp bàn): *Hàm `mergeTables` khóa nhiều bàn cùng lúc; nếu A gộp `(Bàn 1, Bàn 2) -> Bàn 3` cùng lúc B chuyển `Bàn 3 -> Bàn 1` thì có bị Deadlock không?*
- **Trả lời:** Không bị chu trình chờ (Circular Wait) nhờ kỹ thuật **Lock Ordering** tại `TableService.java` dòng 192 (`transferTable`) và dòng 262 (`mergeTables`): mọi danh sách ID bàn nguồn và bàn đích đều được hợp nhất, loại trùng và sắp xếp tăng dần tuyệt đối (`.sorted().toList()`) trước khi nạp và cập nhật theo đúng thứ tự ID từ nhỏ đến lớn.

### Câu 8 (Chương 7.1 — Event-Driven): *Tại sao không gọi thẳng `SimpMessagingTemplate.convertAndSend()` ngay bên trong `OrderService.addItemsToOrder()`?*
- **Trả lời:** Nếu gọi `convertAndSend()` ngay trong thân hàm `@Transactional`, khung tin WebSocket có thể bay tới màn hình KDS **trước khi** giao dịch PostgreSQL thực sự `COMMIT` (hoặc tệ hơn: bước cuối giao dịch gặp ngoại lệ bị `ROLLBACK` nhưng bếp đã nhận chuông báo nấu "đơn ma"). Nhóm giải quyết bằng cách phát sự kiện miền nội bộ (`ApplicationEventPublisher`) và lắng nghe tại `StompBroadcastListener` với `@TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)` — đảm bảo 100% tin nhắn STOMP chỉ phát đi khi dữ liệu đã bền vững trên đĩa.

### Câu 9 (Chương 7.2 — Thiết kế Giao diện): *Giao diện POS và KDS đã áp dụng những nguyên lý Vàng nào của Theo Mandel / Nielsen trong bài giảng Chương 7.2?*
- **Trả lời:**
  1. **Giảm tải nhận thức & thao tác ($\le 3$ chạm):** Chọn bàn → Chạm thẻ món (`+1`) → Bấm **Gửi bếp ngay**; nút cảm ứng cao tối thiểu `48px` chống bấm nhầm.
  2. **Đặt người dùng vào vị trí kiểm soát & Phòng ngừa lỗi:** Món hết hàng bị vô hiệu hóa ngay trên lưới kèm nhãn `"Tạm hết"`; nút **Thanh toán** tự khóa nếu còn món nằm trong giỏ tạm chưa gửi bếp để tránh tính thiếu tiền.
  3. **Khả năng tiếp cận & Môi trường thực tế:** POS dùng nền sáng ấm chống mỏi mắt quầy thu ngân; KDS dùng nền tối (`slate-950`) chữ lớn nhìn rõ từ khoảng cách 2–3 mét trong bếp nóng ẩm; mọi trạng thái bàn đều kết hợp **Màu sắc + Nhãn chữ + Biểu tượng** cho người khiếm sắc giác.

### Câu 10 (Chương 8 — VietQR & CRC16): *Giải thích cấu trúc chuỗi VietQR động mà hệ thống sinh ra. Nếu sửa 1 chữ số tiền trong chuỗi mà không tính lại 4 ký tự cuối thì chuyện gì xảy ra?*
- **Trả lời:** Chuỗi tuân thủ chuẩn **EMVCo Merchant-Presented QR** và **NAPAS 247**: mỗi trường đóng gói dạng `Tag (2 ký tự) + Length (2 chữ số) + Value`. Cụ thể Tag `01="12"` chỉ định mã QR động một lần; Tag `38` lồng định danh `A000000727` của NAPAS, mã BIN 6 số, số tài khoản và mã dịch vụ chuyển nhanh `QRIBFTTA`; Tag `54` chứa số tiền hóa đơn; Tag `62.08` chứa mã đơn `THANHTOAN ORD-...`; và `6304` mở đầu 4 ký tự thập lục phân của mã kiểm tra dư vòng **CRC-16/CCITT-FALSE** (`poly = 0x1021`, `init = 0xFFFF`). Nếu sửa bất kỳ ký tự nào mà không tính lại CRC-16 ở cuối, ứng dụng ngân hàng khi quét sẽ thấy sai lệch checksum và từ chối đọc mã ngay lập tức, chống giả mạo số tiền.

### Câu 11 (Chương 8 — Tái cấu trúc mã nguồn): *Phân biệt "Tái cấu trúc (Refactoring)" với "Tối ưu hóa / Thêm tính năng". Nhóm đã chứng minh điều đó như thế nào trên Git?*
- **Trả lời:** Theo `Bai 08` trang 33–38, *Refactoring* là thay đổi cấu trúc bên trong của phần mềm để dễ hiểu và dễ bảo trì hơn **mà không làm thay đổi hành vi quan sát được từ bên ngoài**. Nhóm chứng minh bằng 2 PR riêng biệt không trộn lẫn code tính năng: **PR `#8`** tách `OrderCodeGenerator` khỏi `TableService` để đạt *Functional Cohesion*, và **PR `#9`** tách custom hook `usePosCart` khỏi `OrderPadPage.tsx`. Cả hai PR giữ nguyên 100% chữ ký REST API/UI và vượt qua toàn bộ bộ kiểm thử tự động hiện hữu.

### Câu 12 (Chương 9 — Kiểm thử Hộp trắng): *Vì sao đạt 80% Line Coverage chưa đủ an toàn mà nhóm phải cấu hình `jacoco:check` ép buộc cả `Branch Coverage >= 75%`?*
- **Trả lời:** *Statement/Line Coverage* chỉ cho biết một dòng lệnh đã từng chạy qua, nhưng không phát hiện được các điều kiện phức hợp thiếu nhánh `false` hoặc các khối `if` không có `else` (ví dụ `if (isCurrentlyActiveAdmin && !willRemainActiveAdmin)` trong `UserService`, hoặc `if (previousStatus == OrderItemStatus.COOKING)` ghi Audit Log trong `OrderService`). Ép buộc **Branch Coverage** buộc bộ kiểm thử phải duyệt cả nhánh đúng lẫn nhánh sai của mọi quyết định điều khiển; thực tế tầng `com.hust.rms.service` của nhóm đạt **97.7% Line** và **87.4% Branch Coverage** (`domain.state`, `domain.payment` và `service.mapper` đạt tuyệt đối **100% Branch**).

### Câu 13 (Chương 9 — Đồ thị CFG & Độ phức tạp Cyclomatic): *Cách tính $V(G)$ cho hàm `TableService.openTable()` và ý nghĩa của con số này đối với số ca kiểm thử?*
- **Trả lời:** Hàm `openTable()` có 5 nút điều kiện kiểm tra tuần tự (không tìm thấy bàn, trạng thái khác `AVAILABLE`, lệch `expectedVersion`, đã tồn tại đơn `OPEN`, không tìm thấy nhân viên). Theo công thức McCabe $V(G) = P + 1 = 5 + 1 = 6$ (tương đương $E - N + 2P$). Con số $V(G) = 6$ xác định biên dưới tối thiểu phải có **6 đường đi cơ sở độc lập tuyến tính (Basis Paths)** để phủ 100% mọi cạnh nhánh của hàm — đúng 6 ca kiểm thử hộp trắng đã cài đặt trong `TableAndOrderBranchUnitTest` và `MenuAndOrderCoreIntegrationTest`.

### Câu 14 (Chương 9 — Kiểm thử Hộp đen): *Kỹ thuật Bảng quyết định (Decision Table) đã giúp nhóm bắt được lỗ hổng nghiệp vụ nào mà kiểm thử phân vùng đơn lẻ dễ bỏ sót?*
- **Trả lời:** Quy tắc hủy món (`FR-11`) phụ thuộc vào **tổ hợp 3 biến đầu vào**: `Trạng thái món (PENDING / COOKING / READY-SERVED)` $\times$ `Vai trò (STAFF / ADMIN)` $\times$ `Lý do hủy (Trống / Có nhập)`. Nếu chỉ kiểm thử từng biến rời rạc sẽ bỏ sót ca giao thoa nguy hiểm: `ADMIN` được quyền hủy món đang `COOKING`, nhưng nếu quên nhập `reason` thì vẫn phải chặn `400 Bad Request` để bảo đảm tính toàn vẹn cho bảng `AUDIT_LOGS`. Bảng quyết định trong `STP_v1.0.md` và `StateMachineWhiteBoxTest` quét vét cạn mọi tổ hợp này.

### Câu 15 (Chương 9 — Bảo trì): *Làm thế nào nhóm ngăn ngừa việc xóa một món ăn cũ trên trang Admin làm hỏng báo cáo doanh thu của các tháng trước?*
- **Trả lời:** Kết hợp 2 lớp bảo vệ: (1) Trên bảng `menu_items`, thao tác xóa trong `MenuService#softDeleteMenuItem` chỉ thực hiện **Xóa mềm (Soft Delete)** bằng cách gán dấu thời gian `deleted_at = Instant.now()` và `is_available = false`, kết hợp ràng buộc khóa ngoại `ON DELETE RESTRICT` từ `order_items.menu_item_id`; (2) Khi khách gọi món tại `OrderService#addItemsToOrder`, đơn giá tại thời điểm bán được chụp cứng sang cột `order_items.unit_price` (*Price Snapshot*). Nhờ vậy, dù quản lý đổi giá hay ngừng kinh doanh món đó về sau, tổng tiền và báo cáo doanh thu lịch sử vẫn bất biến tuyệt đối 100%.
