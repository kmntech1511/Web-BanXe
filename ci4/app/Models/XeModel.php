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
}
