<?php

namespace App\Models;

use CodeIgniter\Model;

class DanhMucModel extends Model
{
    protected $table = 'DanhMuc';
    protected $primaryKey = 'MaDanhMuc';
    protected $returnType = 'array';
    protected $allowedFields = [
        'TenDanhMuc',
        'LoaiPhuongTien',
        'MoTa',
        'TrangThai',
    ];
    protected $useTimestamps = false;

    /** @return list<string> */
    public function layCacLoaiPhuongTienDangBan(): array
    {
        $rows = $this->select('LoaiPhuongTien')
            ->distinct()
            ->where('TrangThai', 1)
            ->orderBy('LoaiPhuongTien', 'ASC')
            ->findAll();

        return array_values(array_unique(array_map(
            static fn (array $row): string => (string) $row['LoaiPhuongTien'],
            $rows,
        )));
    }
}
