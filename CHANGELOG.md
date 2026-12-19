# Changelog

Tất cả các thay đổi quan trọng và 5 mốc **Đường cơ sở (Baseline)** của dự án *Hệ thống Quản lý Nhà hàng Thực tế (IT3180 — Nhóm 1)* được ghi nhận tại tệp này theo chuẩn [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) và đánh số phiên bản theo [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [1.1.1] — Đính chính họ tên thành viên (Change Request)
### Fixed
- **Đính chính họ tên thành viên số 3:** `Vũ Tuấn Anh` → **`Vũ Anh Tuấn`** (MSSV `202416635`) trên toàn bộ hồ sơ (`README.md`, PMP, Backlog, SCM, SRS, SDD, STP/Maintenance Log, Defense Playbook, báo cáo `.docx` và slide Beamer).
- **Dữ liệu mẫu:** Thêm migration tăng tiến `V3__rename_member_staff2.sql` cập nhật `users.full_name` của `staff2` — không sửa `V2__seed_data.sql` để giữ nguyên checksum Flyway của Baseline (đúng quy trình Kiểm soát Thay đổi trong `SCM_PLAN.md`).

---

## [1.1.0] — Pre-Demo Full-Repository Hardening & Docs Sync (IT3180 Scope)
### Added
- **Hủy bàn trống / đơn 0 đồng (`SRS UC-10 3a`):** Bổ sung endpoint `POST /api/v1/orders/{id}/void` (`STAFF`, `ADMIN`) và nút **Hủy bàn trống** trên `OrderPadPage.tsx`, đồng thời chặn `requestPayment` đối với đơn `0 ₫` (`400 EMPTY_ORDER_AMOUNT`) nhằm triệt tiêu bế tắc trạng thái bàn.
- **Bộ Slide Bảo vệ BTL chuẩn HUST:** Thêm `docs/05-presentations/Slide_BTL_IT3180_Nhom1.pdf` và mã nguồn LaTeX (`docs/05-presentations/slides/main.tex`) dựng từ `HUST-Beamer-Theme` (tông Đỏ SoICT, 16:9).

### Security & Fixed
- **Siết chặt bảo mật WebSocket STOMP & RBAC:** Từ chối `CONNECT` thiếu/sai JWT, chặn `SUBSCRIBE` chưa xác thực và chặn client `SEND` trực tiếp lên `/topic/**` tại `WebSocketConfig`; giới hạn `GET /api/v1/orders/{id}` chỉ cho `STAFF`/`ADMIN`.
- **Đồng bộ thời gian thực POS ↔ KDS ↔ FloorMap ↔ Admin:** Bổ sung sự kiện `ORDER_TABLE_TRANSFERRED`, `ORDER_PAID`, `ORDER_MERGED` và `TableChangedEvent` khi thêm/hủy món; tự chuyển `WAITING_PAYMENT -> OCCUPIED` khi gọi thêm món hoặc gộp bàn có món hoạt động (`SRS FSM #1`); thêm chốt kiểm tra `OPEN` sau `clearAutomatically` trong `mergeTables`; phát `/topic/menu/availability` khi sửa/xóa mềm món; chuyển đổi `http://`/`https://` sang `ws://`/`wss://` trong `resolveWsBrokerUrl()`.
- **Sửa lỗi giao diện & dữ liệu:** Sửa biểu đồ doanh thu `AdminDashboardPage` không cắt nhãn/không tô cột cam cho ngày `0 ₫`; truyền động `restaurantName` vào `PrintableReceipt`; đăng nhập không phân biệt hoa thường; kiểm tra `@Digits(integer=12, fraction=0)`, `@NotNull` phần tử `items`, ASCII số tài khoản VietQR, xử lý `405`/`415`; bổ sung Security & Cache-Control headers trong `nginx.conf`.
- **Đồng bộ số liệu toàn kho:** Cập nhật chính xác số liệu JaCoCo (`service`: **97.7% Line / 87.4% Branch**; `domain.state`, `domain.payment`, `service.mapper`: **100% / 100%**), `76` test tự động (`61` JUnit 5 + `15` Vitest), dọn 24 ảnh dư thừa trong `.docx` (giảm từ `8.32 MB` xuống `~2.1 MB`).

---

## [1.0.0] — Baseline `BL-05` (Final Production Release — Sprint 4)
### Added
- **Kiểm thử Hộp trắng & Cổng độ phủ cứng (`NFR-06`):** Cấu hình `jacoco:check` trong `backend/pom.xml` bắt buộc `LINE >= 80%` và `BRANCH >= 75%`; bổ sung các bộ kiểm thử phủ nhánh nâng độ phủ thực tế tầng `com.hust.rms.service` lên **97.7% Line / 90.8% Branch** và `domain.state`, `domain.payment` đạt **100.0% Line / 100.0% Branch** (`61` JUnit 5 tests + `14` Vitest tests = `75` tests tự động xanh 100%).
- **Đóng gói 1-Click Docker Stack (`NFR-07`):** Bổ sung Multi-stage `backend/Dockerfile` (non-root `rms:rms`, `/actuator/health`), `frontend/Dockerfile` + `frontend/nginx.conf` (SPA fallback + Reverse Proxy `/api/` & WebSocket Upgrade `/ws`) và `docker-compose.yml` (`name: rms`).
- **Hồ sơ QA, Bảo trì & Bảo vệ cuối kỳ:** Hoàn thiện `docs/04-testing-qa/STP_v1.0.md` (3 CFG hộp trắng, EP/BVA, Decision Table, 45 ca kiểm thử), `docs/04-testing-qa/MAINTENANCE_LOG.md` (biểu 6 cột chuẩn Chương 9), `docs/05-presentations/DEFENSE_PLAYBOOK_QNA.md`, ảnh chụp E2E thực tế tại `docs/05-presentations/screenshots/` và báo cáo tổng kết `docs/05-presentations/Bao_cao_BTL_IT3180_Nhom1_Final.docx`.

### Changed (Refactoring — Chương 8)
- **PR `#8` (`refactor/ch08-extract-order-code-generator`):** Tách thành phần `OrderCodeGenerator` khỏi `TableService` đạt độ kết dính đơn chức năng (*Functional Cohesion*) mà không làm thay đổi hành vi nghiệp vụ bên ngoài.
- **PR `#9` (`refactor/ch08-extract-pos-cart-hook`):** Tách custom hook `usePosCart` khỏi `OrderPadPage.tsx` kèm kiểm thử đơn vị độc lập `usePosCart.test.ts`.

### Fixed & Updated (Kiểm thử E2E & Đồng bộ 5 Thành viên)
- **Truy vấn lịch sử hóa đơn trên PostgreSQL 16:** Loại bỏ tham số `null` không tường minh kiểu trong JPQL `OrderRepository` bằng `findOrderSummariesInWindow` (`Instant.EPOCH` → `9999-12-31T23:59:59Z`) và lọc tường minh tại `OrderService`.
- **Hoàn thiện dữ liệu & hồ sơ Nhóm 1 (5 thành viên):** Bổ sung thành viên thứ 5 `Nguyễn Đăng Khôi (202416535)` (`kitchen2 / kitchen123` trong `V2__seed_data.sql` & `seed.sql`), hoàn chỉnh checksum CRC-16/CCITT-FALSE cho toàn bộ payload VietQR mẫu, và chuẩn hóa toàn bộ liên kết nội bộ trong kho tài liệu Markdown sang đường dẫn tương đối.

---

## [0.9.0-rc] — Baseline `BL-04` (Release Candidate — Sprint 3, PR `#6`)
### Added
- **Điều phối Bếp Thời gian thực (KDS & WebSocket STOMP):** Cấu hình STOMP Broker `/ws` (heartbeat `10s/10s`, xác thực JWT frame `CONNECT`), `StompBroadcastListener` (`AFTER_COMMIT`), giao diện nền tối `KdsBoardPage` (FIFO, đồng hồ chờ SLA, chuông Web Audio, ngăn kéo **Báo Hết Món** khóa món `< 1s` trên POS).
- **Nghiệp vụ Bàn nâng cao & RBAC Hủy món:** API & Modal Chuyển bàn (`transferTable`), Gộp bàn ACID (`mergeTables` có sắp thứ tự khóa chống Deadlock), và quy tắc hủy món theo Bảng quyết định (`STAFF` chặn `403` khi `COOKING`, `ADMIN` bắt buộc nhập lý do kèm vết `AUDIT_LOGS`).
- **Thanh toán Strategy Pattern & VietQR Động NAPAS 247:** Cài đặt `Crc16Util` (`0x1021`), `EmvCoVietQrBuilder`, `VietQRPaymentStrategy`, `CashPaymentStrategy`, giao diện `PaymentModal` (`QRCodeSVG`), phiếu in nhiệt `@media print` (`PrintableReceipt`) và tra cứu lịch sử hóa đơn (`OrderHistoryPage`).
- **Báo cáo Doanh thu & Cấu hình Quản trị:** Thống kê doanh thu theo múi giờ `Asia/Ho_Chi_Minh`, biểu đồ Top 10 món bán chạy, cập nhật nóng BIN/STK VietQR và bảng Nhật ký kiểm toán trên `AdminDashboardPage`.

---

## [0.3.0-alpha] — Baseline `BL-03` (Core Alpha — Sprint 2, PR `#4`)
### Added
- **Backend Core (Spring Boot 3.3.5):** Khởi tạo Flyway migrations `V1__init_schema.sql` & `V2__seed_data.sql`, xác thực Stateless JWT + BCrypt, CRUD Khu vực / Danh mục / Thực đơn (xóa mềm `deleted_at`, tìm kiếm không dấu) / Bàn / Nhân sự (bảo vệ `ADMIN` cuối cùng), mở bàn có `@Version` Optimistic Locking (kiểm thử 5 luồng đồng thời `TableConcurrencyIntegrationTest`) và gọi món theo lượt (`batch_no`).
- **Frontend Core (React 18 + TypeScript + Tailwind):** Thiết lập hệ thống giao diện cảm ứng trực quan cho POS & KDS, trang đăng nhập nhanh 1 chạm (`LoginPage`), sơ đồ bàn 4 màu (`FloorMapPage`), màn hình gọi món $\le 3$ chạm (`OrderPadPage`) và các trang quản trị CRUD.

---

## [0.2.0-design] — Baseline `BL-02` (Design Baseline — Đầu Sprint 2, PR `#2`)
### Added
- Hoàn thiện Hồ sơ Thiết kế Phần mềm `docs/03-design/SDD_v1.0.md`, 4 bản ghi quyết định kiến trúc (`ADR-0001..0004`), lược đồ vật lý PostgreSQL 3NF `schema.sql` + `seed.sql` và báo cáo thiết kế & đánh giá giao diện `UI_UX_EVALUATION.md`.

---

## [0.1.0-srs] — Baseline `BL-01` (Requirements & SCM Baseline — Sprint 1)
### Added
- Chuẩn hóa kho lưu trữ Git, mẫu Issue/PR, GitHub Actions `ci.yml`, `PROJECT_MANAGEMENT_PLAN.md`, `PRODUCT_BACKLOG.md`, `SCM_PLAN.md` và Đặc tả Yêu cầu Phần mềm `SRS_v1.0.md` (22 FR, 8 NFR, 6 Use Case, DFD 0/1, Sequence, FSM, Activity, ERD, RTM).
