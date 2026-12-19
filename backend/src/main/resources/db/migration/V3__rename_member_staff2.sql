-- ============================================================================
-- V3: Cập nhật họ tên thành viên số 3 của Nhóm 1 (Change Request — SCM_PLAN.md)
-- Lý do: Đính chính họ tên "Vũ Tuấn Anh" -> "Vũ Anh Tuấn" (MSSV 202416635).
-- Không sửa trực tiếp V2__seed_data.sql để giữ nguyên checksum Flyway của Baseline.
-- ============================================================================
UPDATE users SET full_name = 'Vũ Anh Tuấn' WHERE username = 'staff2';
