<?php

namespace App\Controllers;

use App\Models\DanhMucModel;
use App\Models\XeModel;

class Home extends BaseController
{
    public function index(): string
    {
        $xeNoiBat = [];
        $cacLoaiPhuongTien = [];
        $loiTaiXe = false;

        try {
            $cacLoaiPhuongTien = (new DanhMucModel())->layCacLoaiPhuongTienDangBan();
            $xeNoiBat = (new XeModel())
                ->where('TrangThai', 1)
                ->orderBy('NgayTao', 'DESC')
                ->orderBy('MaXe', 'DESC')
                ->findAll(3);
        } catch (\Throwable $exception) {
            log_message('error', 'Không tải được danh sách xe nổi bật: ' . $exception->getMessage());
            $loiTaiXe = true;
        }

        return view('home', [
            'xeNoiBat' => $xeNoiBat,
            'cacLoaiPhuongTien' => $cacLoaiPhuongTien,
            'loiTaiXe' => $loiTaiXe,
        ]);
    }
}
