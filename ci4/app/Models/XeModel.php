<?php

namespace App\Models;

use CodeIgniter\Model;

class XeModel extends Model
{
    protected $table = 'Xe';
    protected $primaryKey = 'MaXe';
    protected $returnType = 'array';
    protected $allowedFields = [
        'MaDanhMuc',
        'MaNhaCungCap',
        'TenXe',
        'NhanHieu',
        'PhienBan',
        'MauSacCoSan',
        'NamSanXuat',
        'GiaBan',
        'SoLuongTon',
        'ThoiHanBaoHanh',
        'HinhAnh',
        'HinhAnhPhu',
        'MoTa',
        'TrangThai',
    ];
    protected $useTimestamps = false;

    /** @return list<array<string, mixed>> */
    public function layDanhSachCongKhai(string $loaiPhuongTien = '', string $tuKhoa = ''): array
    {
        $builder = $this->select(
            'Xe.MaXe, Xe.TenXe, Xe.NhanHieu, Xe.PhienBan, Xe.MauSacCoSan, Xe.NamSanXuat, '
            . 'Xe.GiaBan, Xe.SoLuongTon, Xe.HinhAnh, Xe.MoTa, DanhMuc.TenDanhMuc, DanhMuc.LoaiPhuongTien',
        )
            ->join('DanhMuc', 'DanhMuc.MaDanhMuc = Xe.MaDanhMuc')
            ->where('Xe.TrangThai', 1)
            ->where('DanhMuc.TrangThai', 1);

        if ($loaiPhuongTien !== '') {
            $builder->where('DanhMuc.LoaiPhuongTien', $loaiPhuongTien);
        }

        if ($tuKhoa !== '') {
            $builder->groupStart()
                ->like('Xe.TenXe', $tuKhoa)
                ->orLike('Xe.NhanHieu', $tuKhoa)
                ->orLike('Xe.PhienBan', $tuKhoa)
                ->groupEnd();
        }

        return $builder
            ->orderBy('Xe.NgayTao', 'DESC')
            ->orderBy('Xe.MaXe', 'DESC')
            ->findAll(60);
    }
}
