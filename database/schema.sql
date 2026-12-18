/*
    WEBSITE BÁN XE HONDA
    Hệ quản trị: SQL Server 2016 trở lên / SSMS.
    Cấu trúc: 8 bảng, 74 thuộc tính, 10 khóa ngoại.
    Chạy toàn bộ file trong SSMS bằng tài khoản đủ quyền.
    Không DROP database, không DROP bảng, không xóa dữ liệu.

    Quy ước:
      - TrangThai kiểu tinyint: 0 = không hoạt động, 1 = hoạt động.
      - VaiTro: Admin, NhanVien, KhachHang (đổi nếu backend có quy ước khác).
      - Tiền tệ: VNĐ. ThoiHanBaoHanh không âm; đơn vị do ứng dụng thống nhất.
      - Mã tự sinh theo tiền tố, ví dụ DM001, XE001, DH0001.
      - Khi INSERT bản ghi mới, bỏ qua cột mã chính để dùng DEFAULT.
      - Sau khi cài đặt, không trộn mã nhập tay và mã tự sinh; SEQUENCE
        có thể bỏ qua số do rollback hoặc khởi động lại, không đảm bảo liên tục.
      - MatKhau chỉ lưu giá trị băm mật khẩu do backend tạo, không lưu mật khẩu thô.

    Nếu đang nâng cấp database cũ, sao lưu trước và tạm ngừng ghi dữ liệu.
    Các CHECK mới kiểm tra cả dữ liệu hiện có. Nếu dữ liệu vi phạm,
    phần nâng cấp sẽ rollback; cần sửa dữ liệu hợp lệ rồi chạy lại.
    Script nâng cấp từ cấu trúc V7 gốc, không tự sửa các bảng khác cấu trúc.
*/

USE [master];
GO

IF DB_ID(N'WebBanXeHonda') IS NULL
BEGIN
    CREATE DATABASE [WebBanXeHonda];
END;
GO

USE [WebBanXeHonda];
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    /* 1. Tạo 8 bảng theo ERD, nếu chưa tồn tại. */

    /* DanhMuc */
    IF OBJECT_ID(N'dbo.DanhMuc', N'U') IS NULL
    BEGIN
        CREATE TABLE dbo.DanhMuc
        (
            MaDanhMuc                varchar(20) NOT NULL,
            TenDanhMuc               nvarchar(100) NOT NULL,
            LoaiPhuongTien           nvarchar(20) NOT NULL,
            MoTa                     nvarchar(max) NULL,
            TrangThai                tinyint NOT NULL CONSTRAINT DF_DanhMuc_TrangThai DEFAULT (1),
            CONSTRAINT PK_DanhMuc PRIMARY KEY (MaDanhMuc)
        );
    END;

    /* NhaCungCap */
    IF OBJECT_ID(N'dbo.NhaCungCap', N'U') IS NULL
    BEGIN
        CREATE TABLE dbo.NhaCungCap
        (
            MaNhaCungCap             varchar(20) NOT NULL,
            TenNhaCungCap            nvarchar(150) NOT NULL,
            SoDienThoai              varchar(15) NULL,
            Email                    varchar(100) NULL,
            DiaChi                   nvarchar(255) NULL,
            TrangThai                tinyint NOT NULL CONSTRAINT DF_NhaCungCap_TrangThai DEFAULT (1),
            CONSTRAINT PK_NhaCungCap PRIMARY KEY (MaNhaCungCap)
        );
    END;

    /* NguoiDung */
    IF OBJECT_ID(N'dbo.NguoiDung', N'U') IS NULL
    BEGIN
        CREATE TABLE dbo.NguoiDung
        (
            MaNguoiDung              varchar(20) NOT NULL,
            HoTen                    nvarchar(100) NOT NULL,
            Email                    varchar(100) NOT NULL,
            MatKhau                  varchar(255) NOT NULL,
            SoDienThoai              varchar(15) NULL,
            DiaChi                   nvarchar(255) NULL,
            HinhAnh                  varchar(255) NULL,
            VaiTro                   varchar(20) NOT NULL,
            TrangThai                tinyint NOT NULL CONSTRAINT DF_NguoiDung_TrangThai DEFAULT (1),
            NgayTao                  datetime NOT NULL CONSTRAINT DF_NguoiDung_NgayTao DEFAULT (GETDATE()),
            CONSTRAINT PK_NguoiDung PRIMARY KEY (MaNguoiDung),
            CONSTRAINT UQ_NguoiDung_Email UNIQUE (Email)
        );
    END;

    /* Xe */
    IF OBJECT_ID(N'dbo.Xe', N'U') IS NULL
    BEGIN
        CREATE TABLE dbo.Xe
        (
            MaXe                     varchar(20) NOT NULL,
            MaDanhMuc                varchar(20) NOT NULL,
            MaNhaCungCap             varchar(20) NOT NULL,
            TenXe                    nvarchar(100) NOT NULL,
            NhanHieu                 nvarchar(50) NOT NULL,
            PhienBan                 nvarchar(50) NULL,
            MauSacCoSan              nvarchar(255) NULL,
            NamSanXuat               smallint NULL,
            GiaBan                   decimal(15,0) NOT NULL,
            SoLuongTon               int NOT NULL CONSTRAINT DF_Xe_SoLuongTon DEFAULT (0),
            ThoiHanBaoHanh           smallint NULL,
            HinhAnh                  varchar(255) NULL,
            HinhAnhPhu               nvarchar(max) NULL,
            MoTa                     nvarchar(max) NULL,
            TrangThai                tinyint NOT NULL CONSTRAINT DF_Xe_TrangThai DEFAULT (1),
            NgayTao                  datetime NOT NULL CONSTRAINT DF_Xe_NgayTao DEFAULT (GETDATE()),
            CONSTRAINT PK_Xe PRIMARY KEY (MaXe),
            CONSTRAINT FK_Xe_DanhMuc FOREIGN KEY (MaDanhMuc) REFERENCES dbo.DanhMuc (MaDanhMuc),
            CONSTRAINT FK_Xe_NhaCungCap FOREIGN KEY (MaNhaCungCap) REFERENCES dbo.NhaCungCap (MaNhaCungCap)
        );
    END;

    /* DanhGia */
    IF OBJECT_ID(N'dbo.DanhGia', N'U') IS NULL
    BEGIN
        CREATE TABLE dbo.DanhGia
        (
            MaDanhGia                varchar(20) NOT NULL,
            MaNguoiDung              varchar(20) NOT NULL,
            MaXe                     varchar(20) NOT NULL,
            SoSao                    tinyint NOT NULL,
            NoiDung                  nvarchar(500) NULL,
            TrangThai                tinyint NOT NULL CONSTRAINT DF_DanhGia_TrangThai DEFAULT (1),
            NgayDanhGia              datetime NOT NULL CONSTRAINT DF_DanhGia_NgayDanhGia DEFAULT (GETDATE()),
            CONSTRAINT PK_DanhGia PRIMARY KEY (MaDanhGia),
            CONSTRAINT FK_DanhGia_NguoiDung FOREIGN KEY (MaNguoiDung) REFERENCES dbo.NguoiDung (MaNguoiDung),
            CONSTRAINT FK_DanhGia_Xe FOREIGN KEY (MaXe) REFERENCES dbo.Xe (MaXe)
        );
    END;

    /* DonHang */
    IF OBJECT_ID(N'dbo.DonHang', N'U') IS NULL
    BEGIN
        CREATE TABLE dbo.DonHang
        (
            MaDonHang                varchar(20) NOT NULL,
            MaNguoiDung              varchar(20) NOT NULL,
            MaNguoiDungXuLy          varchar(20) NULL,
            TenNguoiNhan             nvarchar(100) NOT NULL,
            SoDienThoai              varchar(15) NOT NULL,
            DiaChiNhanHang           nvarchar(255) NOT NULL,
            PhuongThucThanhToan      nvarchar(30) NOT NULL,
            TongTien                 decimal(15,0) NOT NULL,
            TienDatCoc               decimal(15,0) NOT NULL CONSTRAINT DF_DonHang_TienDatCoc DEFAULT (0),
            TrangThaiThanhToan       nvarchar(30) NOT NULL,
            TrangThaiDonHang         nvarchar(30) NOT NULL,
            GhiChu                   nvarchar(255) NULL,
            NgayDat                  datetime NOT NULL CONSTRAINT DF_DonHang_NgayDat DEFAULT (GETDATE()),
            NgayCapNhat              datetime NULL,
            CONSTRAINT PK_DonHang PRIMARY KEY (MaDonHang),
            CONSTRAINT FK_DonHang_NguoiDung FOREIGN KEY (MaNguoiDung) REFERENCES dbo.NguoiDung (MaNguoiDung),
            CONSTRAINT FK_DonHang_NguoiDungXuLy FOREIGN KEY (MaNguoiDungXuLy) REFERENCES dbo.NguoiDung (MaNguoiDung)
        );
    END;

    /* ChiTietDonHang */
    IF OBJECT_ID(N'dbo.ChiTietDonHang', N'U') IS NULL
    BEGIN
        CREATE TABLE dbo.ChiTietDonHang
        (
            MaChiTiet                varchar(20) NOT NULL,
            MaDonHang                varchar(20) NOT NULL,
            MaXe                     varchar(20) NOT NULL,
            TenXeLucMua              nvarchar(100) NOT NULL,
            MauSacLucMua             nvarchar(50) NULL,
            SoLuong                  int NOT NULL,
            DonGia                   decimal(15,0) NOT NULL,
            CONSTRAINT PK_ChiTietDonHang PRIMARY KEY (MaChiTiet),
            CONSTRAINT FK_ChiTietDonHang_DonHang FOREIGN KEY (MaDonHang) REFERENCES dbo.DonHang (MaDonHang),
            CONSTRAINT FK_ChiTietDonHang_Xe FOREIGN KEY (MaXe) REFERENCES dbo.Xe (MaXe)
        );
    END;

    /* ChamSocKhachHang */
    IF OBJECT_ID(N'dbo.ChamSocKhachHang', N'U') IS NULL
    BEGIN
        CREATE TABLE dbo.ChamSocKhachHang
        (
            MaChamSoc                varchar(20) NOT NULL,
            MaNguoiDung              varchar(20) NOT NULL,
            MaDonHang                varchar(20) NULL,
            LoaiYeuCau               nvarchar(30) NOT NULL,
            TieuDe                   nvarchar(150) NOT NULL,
            NoiDung                  nvarchar(max) NOT NULL,
            TrangThai                nvarchar(30) NOT NULL,
            NgayNhanPhanHoi          datetime NULL,
            NgayTraPhanHoi           datetime NULL,
            CONSTRAINT PK_ChamSocKhachHang PRIMARY KEY (MaChamSoc),
            CONSTRAINT FK_ChamSocKhachHang_NguoiDung FOREIGN KEY (MaNguoiDung) REFERENCES dbo.NguoiDung (MaNguoiDung),
            CONSTRAINT FK_ChamSocKhachHang_DonHang FOREIGN KEY (MaDonHang) REFERENCES dbo.DonHang (MaDonHang)
        );
    END;

    /* 2. Ràng buộc kiểm tra; áp dụng cả khi đã chạy script V7 gốc. */

    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
                   WHERE name = N'CK_DanhMuc_TrangThai' AND parent_object_id = OBJECT_ID(N'dbo.DanhMuc'))
        ALTER TABLE dbo.DanhMuc WITH CHECK ADD CONSTRAINT CK_DanhMuc_TrangThai
            CHECK (TrangThai IN (0, 1));

    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
                   WHERE name = N'CK_NhaCungCap_TrangThai' AND parent_object_id = OBJECT_ID(N'dbo.NhaCungCap'))
        ALTER TABLE dbo.NhaCungCap WITH CHECK ADD CONSTRAINT CK_NhaCungCap_TrangThai
            CHECK (TrangThai IN (0, 1));

    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
                   WHERE name = N'CK_NguoiDung_TrangThai' AND parent_object_id = OBJECT_ID(N'dbo.NguoiDung'))
        ALTER TABLE dbo.NguoiDung WITH CHECK ADD CONSTRAINT CK_NguoiDung_TrangThai
            CHECK (TrangThai IN (0, 1));

    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
                   WHERE name = N'CK_NguoiDung_VaiTro' AND parent_object_id = OBJECT_ID(N'dbo.NguoiDung'))
        ALTER TABLE dbo.NguoiDung WITH CHECK ADD CONSTRAINT CK_NguoiDung_VaiTro
            CHECK (VaiTro IN ('Admin', 'NhanVien', 'KhachHang'));

    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
                   WHERE name = N'CK_Xe_GiaBan' AND parent_object_id = OBJECT_ID(N'dbo.Xe'))
        ALTER TABLE dbo.Xe WITH CHECK ADD CONSTRAINT CK_Xe_GiaBan
            CHECK (GiaBan >= 0);

    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
                   WHERE name = N'CK_Xe_SoLuongTon' AND parent_object_id = OBJECT_ID(N'dbo.Xe'))
        ALTER TABLE dbo.Xe WITH CHECK ADD CONSTRAINT CK_Xe_SoLuongTon
            CHECK (SoLuongTon >= 0);

    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
                   WHERE name = N'CK_Xe_TrangThai' AND parent_object_id = OBJECT_ID(N'dbo.Xe'))
        ALTER TABLE dbo.Xe WITH CHECK ADD CONSTRAINT CK_Xe_TrangThai
            CHECK (TrangThai IN (0, 1));

    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
                   WHERE name = N'CK_Xe_ThoiHanBaoHanh' AND parent_object_id = OBJECT_ID(N'dbo.Xe'))
        ALTER TABLE dbo.Xe WITH CHECK ADD CONSTRAINT CK_Xe_ThoiHanBaoHanh
            CHECK (ThoiHanBaoHanh >= 0);

    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
                   WHERE name = N'CK_DanhGia_SoSao' AND parent_object_id = OBJECT_ID(N'dbo.DanhGia'))
        ALTER TABLE dbo.DanhGia WITH CHECK ADD CONSTRAINT CK_DanhGia_SoSao
            CHECK (SoSao BETWEEN 1 AND 5);

    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
                   WHERE name = N'CK_DanhGia_TrangThai' AND parent_object_id = OBJECT_ID(N'dbo.DanhGia'))
        ALTER TABLE dbo.DanhGia WITH CHECK ADD CONSTRAINT CK_DanhGia_TrangThai
            CHECK (TrangThai IN (0, 1));

    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
                   WHERE name = N'CK_DonHang_TongTien' AND parent_object_id = OBJECT_ID(N'dbo.DonHang'))
        ALTER TABLE dbo.DonHang WITH CHECK ADD CONSTRAINT CK_DonHang_TongTien
            CHECK (TongTien >= 0);

    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
                   WHERE name = N'CK_DonHang_TienDatCoc' AND parent_object_id = OBJECT_ID(N'dbo.DonHang'))
        ALTER TABLE dbo.DonHang WITH CHECK ADD CONSTRAINT CK_DonHang_TienDatCoc
            CHECK (TienDatCoc >= 0);

    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
                   WHERE name = N'CK_DonHang_TienDatCoc_TongTien' AND parent_object_id = OBJECT_ID(N'dbo.DonHang'))
        ALTER TABLE dbo.DonHang WITH CHECK ADD CONSTRAINT CK_DonHang_TienDatCoc_TongTien
            CHECK (TienDatCoc <= TongTien);

    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
                   WHERE name = N'CK_ChiTietDonHang_SoLuong' AND parent_object_id = OBJECT_ID(N'dbo.ChiTietDonHang'))
        ALTER TABLE dbo.ChiTietDonHang WITH CHECK ADD CONSTRAINT CK_ChiTietDonHang_SoLuong
            CHECK (SoLuong > 0);

    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
                   WHERE name = N'CK_ChiTietDonHang_DonGia' AND parent_object_id = OBJECT_ID(N'dbo.ChiTietDonHang'))
        ALTER TABLE dbo.ChiTietDonHang WITH CHECK ADD CONSTRAINT CK_ChiTietDonHang_DonGia
            CHECK (DonGia >= 0);

    /* 3. Tự sinh mã bằng SEQUENCE + DEFAULT.
       Lần đầu tạo sequence, lấy số lớn nhất từ mã hiện có rồi cộng 1.
       Không reset sequence khi chạy lại; số 0 ở đầu chỉ là định dạng tối thiểu. */
    DECLARE @BatDau bigint;
    DECLARE @Lenh nvarchar(max);

    IF OBJECT_ID(N'dbo.Seq_DanhMuc', N'SO') IS NULL
    BEGIN
        SELECT @BatDau = ISNULL(MAX(TRY_CONVERT(bigint, SUBSTRING(MaDanhMuc, 3, 20))), 0)
        FROM dbo.DanhMuc WITH (TABLOCKX, HOLDLOCK)
        WHERE MaDanhMuc LIKE 'DM%';
        IF @BatDau >= 99999999999999999
            THROW 50001, N'Mã hiện có của DanhMuc vượt giới hạn sequence.', 1;
        SET @BatDau = CASE WHEN @BatDau < 0 THEN 1 ELSE @BatDau + 1 END;
        SET @Lenh = N'CREATE SEQUENCE dbo.Seq_DanhMuc AS bigint START WITH '
            + CONVERT(nvarchar(20), @BatDau)
            + N' INCREMENT BY 1 MINVALUE 1 MAXVALUE 99999999999999999 NO CYCLE CACHE 20;';
        EXEC sys.sp_executesql @Lenh;
    END;

    IF NOT EXISTS (SELECT 1 FROM sys.default_constraints
                   WHERE parent_object_id = OBJECT_ID(N'dbo.DanhMuc')
                     AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'dbo.DanhMuc'), N'MaDanhMuc', 'ColumnId'))
        EXEC sys.sp_executesql N'ALTER TABLE dbo.DanhMuc
            ADD CONSTRAINT DF_DanhMuc_MaDanhMuc DEFAULT
            (''DM'' + FORMAT(NEXT VALUE FOR dbo.Seq_DanhMuc, ''000'', ''en-US'')) FOR MaDanhMuc;';

    IF OBJECT_ID(N'dbo.Seq_NhaCungCap', N'SO') IS NULL
    BEGIN
        SELECT @BatDau = ISNULL(MAX(TRY_CONVERT(bigint, SUBSTRING(MaNhaCungCap, 4, 20))), 0)
        FROM dbo.NhaCungCap WITH (TABLOCKX, HOLDLOCK)
        WHERE MaNhaCungCap LIKE 'NCC%';
        IF @BatDau >= 99999999999999999
            THROW 50001, N'Mã hiện có của NhaCungCap vượt giới hạn sequence.', 1;
        SET @BatDau = CASE WHEN @BatDau < 0 THEN 1 ELSE @BatDau + 1 END;
        SET @Lenh = N'CREATE SEQUENCE dbo.Seq_NhaCungCap AS bigint START WITH '
            + CONVERT(nvarchar(20), @BatDau)
            + N' INCREMENT BY 1 MINVALUE 1 MAXVALUE 99999999999999999 NO CYCLE CACHE 20;';
        EXEC sys.sp_executesql @Lenh;
    END;

    IF NOT EXISTS (SELECT 1 FROM sys.default_constraints
                   WHERE parent_object_id = OBJECT_ID(N'dbo.NhaCungCap')
                     AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'dbo.NhaCungCap'), N'MaNhaCungCap', 'ColumnId'))
        EXEC sys.sp_executesql N'ALTER TABLE dbo.NhaCungCap
            ADD CONSTRAINT DF_NhaCungCap_MaNhaCungCap DEFAULT
            (''NCC'' + FORMAT(NEXT VALUE FOR dbo.Seq_NhaCungCap, ''000'', ''en-US'')) FOR MaNhaCungCap;';

    IF OBJECT_ID(N'dbo.Seq_NguoiDung', N'SO') IS NULL
    BEGIN
        SELECT @BatDau = ISNULL(MAX(TRY_CONVERT(bigint, SUBSTRING(MaNguoiDung, 3, 20))), 0)
        FROM dbo.NguoiDung WITH (TABLOCKX, HOLDLOCK)
        WHERE MaNguoiDung LIKE 'ND%';
        IF @BatDau >= 99999999999999999
            THROW 50001, N'Mã hiện có của NguoiDung vượt giới hạn sequence.', 1;
        SET @BatDau = CASE WHEN @BatDau < 0 THEN 1 ELSE @BatDau + 1 END;
        SET @Lenh = N'CREATE SEQUENCE dbo.Seq_NguoiDung AS bigint START WITH '
            + CONVERT(nvarchar(20), @BatDau)
            + N' INCREMENT BY 1 MINVALUE 1 MAXVALUE 99999999999999999 NO CYCLE CACHE 20;';
        EXEC sys.sp_executesql @Lenh;
    END;

    IF NOT EXISTS (SELECT 1 FROM sys.default_constraints
                   WHERE parent_object_id = OBJECT_ID(N'dbo.NguoiDung')
                     AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'dbo.NguoiDung'), N'MaNguoiDung', 'ColumnId'))
        EXEC sys.sp_executesql N'ALTER TABLE dbo.NguoiDung
            ADD CONSTRAINT DF_NguoiDung_MaNguoiDung DEFAULT
            (''ND'' + FORMAT(NEXT VALUE FOR dbo.Seq_NguoiDung, ''000'', ''en-US'')) FOR MaNguoiDung;';

    IF OBJECT_ID(N'dbo.Seq_Xe', N'SO') IS NULL
    BEGIN
        SELECT @BatDau = ISNULL(MAX(TRY_CONVERT(bigint, SUBSTRING(MaXe, 3, 20))), 0)
        FROM dbo.Xe WITH (TABLOCKX, HOLDLOCK)
        WHERE MaXe LIKE 'XE%';
        IF @BatDau >= 99999999999999999
            THROW 50001, N'Mã hiện có của Xe vượt giới hạn sequence.', 1;
        SET @BatDau = CASE WHEN @BatDau < 0 THEN 1 ELSE @BatDau + 1 END;
        SET @Lenh = N'CREATE SEQUENCE dbo.Seq_Xe AS bigint START WITH '
            + CONVERT(nvarchar(20), @BatDau)
            + N' INCREMENT BY 1 MINVALUE 1 MAXVALUE 99999999999999999 NO CYCLE CACHE 20;';
        EXEC sys.sp_executesql @Lenh;
    END;

    IF NOT EXISTS (SELECT 1 FROM sys.default_constraints
                   WHERE parent_object_id = OBJECT_ID(N'dbo.Xe')
                     AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'dbo.Xe'), N'MaXe', 'ColumnId'))
        EXEC sys.sp_executesql N'ALTER TABLE dbo.Xe
            ADD CONSTRAINT DF_Xe_MaXe DEFAULT
            (''XE'' + FORMAT(NEXT VALUE FOR dbo.Seq_Xe, ''000'', ''en-US'')) FOR MaXe;';

    IF OBJECT_ID(N'dbo.Seq_DanhGia', N'SO') IS NULL
    BEGIN
        SELECT @BatDau = ISNULL(MAX(TRY_CONVERT(bigint, SUBSTRING(MaDanhGia, 3, 20))), 0)
        FROM dbo.DanhGia WITH (TABLOCKX, HOLDLOCK)
        WHERE MaDanhGia LIKE 'DG%';
        IF @BatDau >= 99999999999999999
            THROW 50001, N'Mã hiện có của DanhGia vượt giới hạn sequence.', 1;
        SET @BatDau = CASE WHEN @BatDau < 0 THEN 1 ELSE @BatDau + 1 END;
        SET @Lenh = N'CREATE SEQUENCE dbo.Seq_DanhGia AS bigint START WITH '
            + CONVERT(nvarchar(20), @BatDau)
            + N' INCREMENT BY 1 MINVALUE 1 MAXVALUE 99999999999999999 NO CYCLE CACHE 20;';
        EXEC sys.sp_executesql @Lenh;
    END;

    IF NOT EXISTS (SELECT 1 FROM sys.default_constraints
                   WHERE parent_object_id = OBJECT_ID(N'dbo.DanhGia')
                     AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'dbo.DanhGia'), N'MaDanhGia', 'ColumnId'))
        EXEC sys.sp_executesql N'ALTER TABLE dbo.DanhGia
            ADD CONSTRAINT DF_DanhGia_MaDanhGia DEFAULT
            (''DG'' + FORMAT(NEXT VALUE FOR dbo.Seq_DanhGia, ''0000'', ''en-US'')) FOR MaDanhGia;';

    IF OBJECT_ID(N'dbo.Seq_DonHang', N'SO') IS NULL
    BEGIN
        SELECT @BatDau = ISNULL(MAX(TRY_CONVERT(bigint, SUBSTRING(MaDonHang, 3, 20))), 0)
        FROM dbo.DonHang WITH (TABLOCKX, HOLDLOCK)
        WHERE MaDonHang LIKE 'DH%';
        IF @BatDau >= 99999999999999999
            THROW 50001, N'Mã hiện có của DonHang vượt giới hạn sequence.', 1;
        SET @BatDau = CASE WHEN @BatDau < 0 THEN 1 ELSE @BatDau + 1 END;
        SET @Lenh = N'CREATE SEQUENCE dbo.Seq_DonHang AS bigint START WITH '
            + CONVERT(nvarchar(20), @BatDau)
            + N' INCREMENT BY 1 MINVALUE 1 MAXVALUE 99999999999999999 NO CYCLE CACHE 20;';
        EXEC sys.sp_executesql @Lenh;
    END;

    IF NOT EXISTS (SELECT 1 FROM sys.default_constraints
                   WHERE parent_object_id = OBJECT_ID(N'dbo.DonHang')
                     AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'dbo.DonHang'), N'MaDonHang', 'ColumnId'))
        EXEC sys.sp_executesql N'ALTER TABLE dbo.DonHang
            ADD CONSTRAINT DF_DonHang_MaDonHang DEFAULT
            (''DH'' + FORMAT(NEXT VALUE FOR dbo.Seq_DonHang, ''0000'', ''en-US'')) FOR MaDonHang;';

    IF OBJECT_ID(N'dbo.Seq_ChiTietDonHang', N'SO') IS NULL
    BEGIN
        SELECT @BatDau = ISNULL(MAX(TRY_CONVERT(bigint, SUBSTRING(MaChiTiet, 3, 20))), 0)
        FROM dbo.ChiTietDonHang WITH (TABLOCKX, HOLDLOCK)
        WHERE MaChiTiet LIKE 'CT%';
        IF @BatDau >= 99999999999999999
            THROW 50001, N'Mã hiện có của ChiTietDonHang vượt giới hạn sequence.', 1;
        SET @BatDau = CASE WHEN @BatDau < 0 THEN 1 ELSE @BatDau + 1 END;
        SET @Lenh = N'CREATE SEQUENCE dbo.Seq_ChiTietDonHang AS bigint START WITH '
            + CONVERT(nvarchar(20), @BatDau)
            + N' INCREMENT BY 1 MINVALUE 1 MAXVALUE 99999999999999999 NO CYCLE CACHE 20;';
        EXEC sys.sp_executesql @Lenh;
    END;

    IF NOT EXISTS (SELECT 1 FROM sys.default_constraints
                   WHERE parent_object_id = OBJECT_ID(N'dbo.ChiTietDonHang')
                     AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'dbo.ChiTietDonHang'), N'MaChiTiet', 'ColumnId'))
        EXEC sys.sp_executesql N'ALTER TABLE dbo.ChiTietDonHang
            ADD CONSTRAINT DF_ChiTietDonHang_MaChiTiet DEFAULT
            (''CT'' + FORMAT(NEXT VALUE FOR dbo.Seq_ChiTietDonHang, ''0000'', ''en-US'')) FOR MaChiTiet;';

    IF OBJECT_ID(N'dbo.Seq_ChamSocKhachHang', N'SO') IS NULL
    BEGIN
        SELECT @BatDau = ISNULL(MAX(TRY_CONVERT(bigint, SUBSTRING(MaChamSoc, 3, 20))), 0)
        FROM dbo.ChamSocKhachHang WITH (TABLOCKX, HOLDLOCK)
        WHERE MaChamSoc LIKE 'CS%';
        IF @BatDau >= 99999999999999999
            THROW 50001, N'Mã hiện có của ChamSocKhachHang vượt giới hạn sequence.', 1;
        SET @BatDau = CASE WHEN @BatDau < 0 THEN 1 ELSE @BatDau + 1 END;
        SET @Lenh = N'CREATE SEQUENCE dbo.Seq_ChamSocKhachHang AS bigint START WITH '
            + CONVERT(nvarchar(20), @BatDau)
            + N' INCREMENT BY 1 MINVALUE 1 MAXVALUE 99999999999999999 NO CYCLE CACHE 20;';
        EXEC sys.sp_executesql @Lenh;
    END;

    IF NOT EXISTS (SELECT 1 FROM sys.default_constraints
                   WHERE parent_object_id = OBJECT_ID(N'dbo.ChamSocKhachHang')
                     AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'dbo.ChamSocKhachHang'), N'MaChamSoc', 'ColumnId'))
        EXEC sys.sp_executesql N'ALTER TABLE dbo.ChamSocKhachHang
            ADD CONSTRAINT DF_ChamSocKhachHang_MaChamSoc DEFAULT
            (''CS'' + FORMAT(NEXT VALUE FOR dbo.Seq_ChamSocKhachHang, ''0000'', ''en-US'')) FOR MaChamSoc;';

    /* 4. Index cho 10 khóa ngoại, không tạo trùng khi chạy lại. */

    IF NOT EXISTS (SELECT 1 FROM sys.indexes
                   WHERE name = N'IX_Xe_MaDanhMuc' AND object_id = OBJECT_ID(N'dbo.Xe'))
        CREATE INDEX IX_Xe_MaDanhMuc ON dbo.Xe (MaDanhMuc);

    IF NOT EXISTS (SELECT 1 FROM sys.indexes
                   WHERE name = N'IX_Xe_MaNhaCungCap' AND object_id = OBJECT_ID(N'dbo.Xe'))
        CREATE INDEX IX_Xe_MaNhaCungCap ON dbo.Xe (MaNhaCungCap);

    IF NOT EXISTS (SELECT 1 FROM sys.indexes
                   WHERE name = N'IX_DanhGia_MaNguoiDung' AND object_id = OBJECT_ID(N'dbo.DanhGia'))
        CREATE INDEX IX_DanhGia_MaNguoiDung ON dbo.DanhGia (MaNguoiDung);

    IF NOT EXISTS (SELECT 1 FROM sys.indexes
                   WHERE name = N'IX_DanhGia_MaXe' AND object_id = OBJECT_ID(N'dbo.DanhGia'))
        CREATE INDEX IX_DanhGia_MaXe ON dbo.DanhGia (MaXe);

    IF NOT EXISTS (SELECT 1 FROM sys.indexes
                   WHERE name = N'IX_DonHang_MaNguoiDung' AND object_id = OBJECT_ID(N'dbo.DonHang'))
        CREATE INDEX IX_DonHang_MaNguoiDung ON dbo.DonHang (MaNguoiDung);

    IF NOT EXISTS (SELECT 1 FROM sys.indexes
                   WHERE name = N'IX_DonHang_MaNguoiDungXuLy' AND object_id = OBJECT_ID(N'dbo.DonHang'))
        CREATE INDEX IX_DonHang_MaNguoiDungXuLy ON dbo.DonHang (MaNguoiDungXuLy);

    IF NOT EXISTS (SELECT 1 FROM sys.indexes
                   WHERE name = N'IX_ChiTietDonHang_MaDonHang' AND object_id = OBJECT_ID(N'dbo.ChiTietDonHang'))
        CREATE INDEX IX_ChiTietDonHang_MaDonHang ON dbo.ChiTietDonHang (MaDonHang);

    IF NOT EXISTS (SELECT 1 FROM sys.indexes
                   WHERE name = N'IX_ChiTietDonHang_MaXe' AND object_id = OBJECT_ID(N'dbo.ChiTietDonHang'))
        CREATE INDEX IX_ChiTietDonHang_MaXe ON dbo.ChiTietDonHang (MaXe);

    IF NOT EXISTS (SELECT 1 FROM sys.indexes
                   WHERE name = N'IX_ChamSocKhachHang_MaNguoiDung' AND object_id = OBJECT_ID(N'dbo.ChamSocKhachHang'))
        CREATE INDEX IX_ChamSocKhachHang_MaNguoiDung ON dbo.ChamSocKhachHang (MaNguoiDung);

    IF NOT EXISTS (SELECT 1 FROM sys.indexes
                   WHERE name = N'IX_ChamSocKhachHang_MaDonHang' AND object_id = OBJECT_ID(N'dbo.ChamSocKhachHang'))
        CREATE INDEX IX_ChamSocKhachHang_MaDonHang ON dbo.ChamSocKhachHang (MaDonHang);

    COMMIT TRANSACTION;
    PRINT N'Đã tạo hoặc cập nhật cơ sở dữ liệu WebBanXeHonda thành công.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

/* 5. Kiểm tra cấu trúc sau khi chạy (không sửa dữ liệu). */
SELECT t.name AS TenBang,
       (SELECT COUNT(*) FROM sys.columns c WHERE c.object_id = t.object_id) AS SoThuocTinh,
       (SELECT COUNT(*) FROM sys.foreign_keys f WHERE f.parent_object_id = t.object_id) AS SoKhoaNgoai
FROM sys.tables t
WHERE t.schema_id = SCHEMA_ID(N'dbo')
  AND t.name IN (N'DanhMuc', N'NhaCungCap', N'NguoiDung', N'Xe',
                 N'DanhGia', N'DonHang', N'ChiTietDonHang', N'ChamSocKhachHang')
ORDER BY t.name;
GO

/*
    6. Ví dụ thêm dữ liệu với mã tự sinh (bỏ comment nếu muốn thêm thật):
    INSERT dbo.DanhMuc (TenDanhMuc, LoaiPhuongTien)
    OUTPUT inserted.MaDanhMuc
    VALUES (N'Xe tay ga', N'Xe máy');

    Khi tạo database mới, mã đầu tiên là DM001.
    OUTPUT inserted.MaDanhMuc trả về mã để backend sử dụng.

    7. Nghiệp vụ cần kiểm soát trong backend bằng transaction:
    - Một đơn hàng phải có ít nhất một chi tiết; không xóa chi tiết cuối cùng
      của đơn hàng nếu vẫn giữ đơn hàng đó.
    - Kiểm tra tồn kho và cập nhật có điều kiện trong cùng transaction để
      tránh bán vượt tồn kho khi nhiều khách đặt đồng thời.
    - Tính tổng tiền từ chi tiết, kiểm tra tiền cọc và lưu đơn/chi tiết
      trong cùng transaction. Khi chỉnh sửa, tính lại tổng tiền.
    - MaNguoiDungXuLy chỉ được phép là Admin hoặc NhanVien.
    - Nếu yêu cầu chăm sóc có MaDonHang, kiểm tra đơn thuộc đúng MaNguoiDung.
    - Chuỗi trạng thái thanh toán, đơn hàng và chăm sóc khách hàng phải
      thống nhất với quy ước nghiệp vụ của website.
    - Mật khẩu phải được băm tại backend trước khi INSERT/UPDATE.
*/
