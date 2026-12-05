-- Chạy trước Phần 2 để phát hiện các chữ ký thủ tục hoặc hàm cũ trùng nghiệp vụ.
DO $install$
BEGIN
    IF to_regprocedure('cinema.sp_xoa_phim(text)') IS NOT NULL
       OR to_regprocedure('cinema.sp_thong_ke_khoan_thu(date,date,text)') IS NOT NULL THEN
        RAISE EXCEPTION 'Database đã cài bộ thủ tục mẫu v8.'
            USING HINT = 'Dùng database demo mới và chạy các tệp theo thứ tự trong database/README.md.';
    END IF;
    IF to_regprocedure('cinema.sp_thong_ke_doanh_thu_chi_nhanh(date,date,numeric,varchar,numeric)') IS NOT NULL THEN
        RAISE EXCEPTION 'Database đã cài thủ tục thống kê của Hậu v2 theo chữ ký riêng.'
            USING HINT = 'Cài bộ đã đồng bộ của nhóm trên database demo mới.';
    END IF;
    IF EXISTS (
        SELECT 1 FROM pg_proc
        WHERE pronamespace = to_regnamespace('cinema')
          AND ((proname = 'sp_cap_nhat_phim' AND pronargs = 12)
            OR (proname = 'sp_thong_ke_doanh_thu_chi_nhanh' AND pronargs = 4)
            OR (proname IN ('fn_tinh_tong_tien_don', 'fn_so_do_ghe_suat_chieu') AND pronargs = 1))
    ) THEN
        RAISE EXCEPTION 'Database đã cài routine từ các bản riêng của thành viên.'
            USING HINT = 'Dùng database demo mới và chạy các tệp theo thứ tự trong database/README.md.';
    END IF;
END;
$install$;
