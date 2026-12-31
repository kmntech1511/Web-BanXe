<?php

namespace App\Controllers;

use App\Models\DanhMucModel;
use App\Models\XeModel;

class XeController extends BaseController
{
    public function index(): string
    {
        $loaiPhuongTien = '';
        $tuKhoa = trim((string) $this->request->getGet('q'));
        $cacLoaiPhuongTien = [];
        $danhSachXe = [];
        $loiTaiDuLieu = false;

        try {
            $danhMucModel = new DanhMucModel();
            $cacLoaiPhuongTien = $danhMucModel->layCacLoaiPhuongTienDangBan();

            $loaiDuocChon = trim((string) $this->request->getGet('loai'));
            if (in_array($loaiDuocChon, $cacLoaiPhuongTien, true)) {
                $loaiPhuongTien = $loaiDuocChon;
            }

            $danhSachXe = (new XeModel())->layDanhSachCongKhai($loaiPhuongTien, $tuKhoa);
        } catch (\Throwable $exception) {
            log_message('error', 'Không tải được danh mục xe: ' . $exception->getMessage());
            $loiTaiDuLieu = true;
        }

        return view('xe/index', [
            'cacLoaiPhuongTien' => $cacLoaiPhuongTien,
            'danhSachXe' => $danhSachXe,
            'loaiPhuongTien' => $loaiPhuongTien,
            'tuKhoa' => $tuKhoa,
            'loiTaiDuLieu' => $loiTaiDuLieu,
        ]);
    }
}
