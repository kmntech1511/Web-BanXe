/*
    Dữ liệu mẫu cho website bán xe Honda.
    Chạy database/schema.sql trước, sau đó chạy file này trong SSMS.
    Script có thể chạy lại: không thêm trùng danh mục, nhà cung cấp hoặc xe.
    Giá và mô tả chỉ dùng minh họa cho đồ án.
*/

USE [WebBanXeHonda];
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    IF NOT EXISTS (SELECT 1 FROM dbo.DanhMuc WHERE TenDanhMuc = N'Xe số')
        INSERT dbo.DanhMuc (TenDanhMuc, LoaiPhuongTien, MoTa)
        VALUES (N'Xe số', N'Xe máy', N'Dữ liệu danh mục mẫu cho đồ án.');

    IF NOT EXISTS (SELECT 1 FROM dbo.DanhMuc WHERE TenDanhMuc = N'Xe tay ga')
        INSERT dbo.DanhMuc (TenDanhMuc, LoaiPhuongTien, MoTa)
        VALUES (N'Xe tay ga', N'Xe máy', N'Dữ liệu danh mục mẫu cho đồ án.');

    IF NOT EXISTS (SELECT 1 FROM dbo.NhaCungCap WHERE TenNhaCungCap = N'Nhà cung cấp mẫu')
        INSERT dbo.NhaCungCap (TenNhaCungCap, TrangThai)
        VALUES (N'Nhà cung cấp mẫu', 1);

    DECLARE @MaXeSo varchar(20);
    DECLARE @MaXeGa varchar(20);
    DECLARE @MaNhaCungCap varchar(20);

    SELECT TOP (1) @MaXeSo = MaDanhMuc
    FROM dbo.DanhMuc
    WHERE TenDanhMuc = N'Xe số'
    ORDER BY MaDanhMuc;

    SELECT TOP (1) @MaXeGa = MaDanhMuc
    FROM dbo.DanhMuc
    WHERE TenDanhMuc = N'Xe tay ga'
    ORDER BY MaDanhMuc;

    SELECT TOP (1) @MaNhaCungCap = MaNhaCungCap
    FROM dbo.NhaCungCap
    WHERE TenNhaCungCap = N'Nhà cung cấp mẫu'
    ORDER BY MaNhaCungCap;

    IF @MaXeSo IS NULL OR @MaXeGa IS NULL OR @MaNhaCungCap IS NULL
        THROW 50010, N'Không tìm thấy danh mục hoặc nhà cung cấp mẫu.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.Xe WHERE TenXe = N'Wave Alpha' AND MaNhaCungCap = @MaNhaCungCap)
        INSERT dbo.Xe (MaDanhMuc, MaNhaCungCap, TenXe, NhanHieu, PhienBan, MauSacCoSan,
                       NamSanXuat, GiaBan, SoLuongTon, ThoiHanBaoHanh, MoTa)
        VALUES (@MaXeSo, @MaNhaCungCap, N'Wave Alpha', N'Honda', N'110cc', N'Đỏ, xanh, đen',
                2025, 18000000, 8, 36, N'Xe số nhỏ gọn, tiết kiệm. Thông tin và giá minh họa cho đồ án.');

    IF NOT EXISTS (SELECT 1 FROM dbo.Xe WHERE TenXe = N'Vision' AND MaNhaCungCap = @MaNhaCungCap)
        INSERT dbo.Xe (MaDanhMuc, MaNhaCungCap, TenXe, NhanHieu, PhienBan, MauSacCoSan,
                       NamSanXuat, GiaBan, SoLuongTon, ThoiHanBaoHanh, MoTa)
        VALUES (@MaXeGa, @MaNhaCungCap, N'Vision', N'Honda', N'Tiêu chuẩn', N'Đen, trắng, đỏ',
                2025, 32000000, 5, 36, N'Xe tay ga gọn nhẹ, phù hợp đi lại hằng ngày. Thông tin và giá minh họa cho đồ án.');

    IF NOT EXISTS (SELECT 1 FROM dbo.Xe WHERE TenXe = N'Air Blade' AND MaNhaCungCap = @MaNhaCungCap)
        INSERT dbo.Xe (MaDanhMuc, MaNhaCungCap, TenXe, NhanHieu, PhienBan, MauSacCoSan,
                       NamSanXuat, GiaBan, SoLuongTon, ThoiHanBaoHanh, MoTa)
        VALUES (@MaXeGa, @MaNhaCungCap, N'Air Blade', N'Honda', N'160cc', N'Đen, xám, đỏ',
                2025, 46000000, 4, 36, N'Xe tay ga phong cách thể thao. Thông tin và giá minh họa cho đồ án.');

    COMMIT TRANSACTION;
    PRINT N'Đã thêm dữ liệu xe mẫu (nếu chưa tồn tại).';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

SELECT MaXe, TenXe, GiaBan, SoLuongTon, TrangThai
FROM dbo.Xe
WHERE TenXe IN (N'Wave Alpha', N'Vision', N'Air Blade')
ORDER BY TenXe;
GO
