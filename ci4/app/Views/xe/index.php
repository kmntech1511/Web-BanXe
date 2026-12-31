<!doctype html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="description" content="Danh mục các loại xe Honda đang được giới thiệu trong đồ án.">
    <title>Danh sách xe Honda</title>
    <style>
        :root{--red:#e51b23;--ink:#191b1f;--muted:#747982;--line:#e8e9ec;--soft:#f5f6f7}
        *{box-sizing:border-box}body{margin:0;color:var(--ink);font:15px/1.55 Inter,"Segoe UI",Arial,sans-serif}a{color:inherit;text-decoration:none}.wrap{width:min(1160px,calc(100% - 40px));margin:auto}.topline{height:5px;background:var(--red)}header{height:72px;border-bottom:1px solid var(--line)}nav{height:100%;display:flex;align-items:center;gap:36px}.brand{font-size:19px;font-weight:800;letter-spacing:.06em;display:flex;align-items:center;gap:10px}.mark{color:var(--red);border:2px solid;border-radius:50%;width:30px;height:30px;display:grid;place-items:center}.links{display:flex;gap:26px;color:#50545b;font-size:14px}.account{margin-left:auto}.hero{padding:45px 0 25px}.eyebrow{color:var(--red);font-weight:750;font-size:12px;letter-spacing:.13em;text-transform:uppercase}.hero h1{font-size:clamp(33px,4vw,48px);letter-spacing:-.04em;line-height:1.1;margin:11px 0}.hero p{color:var(--muted);margin:0}.filters{display:grid;grid-template-columns:1fr 1.5fr auto;gap:10px;padding:13px;background:white;border:1px solid var(--line);border-radius:10px;box-shadow:0 8px 24px #15191f0c;margin-bottom:31px}.control{height:46px;border:1px solid var(--line);border-radius:6px;padding:0 13px;display:flex;align-items:center}.control select,.control input{width:100%;height:100%;border:0;outline:0;background:transparent;color:#50545b;font:inherit}.button{border:0;background:var(--red);color:#fff;border-radius:6px;padding:0 19px;font-weight:700;cursor:pointer}.summary{display:flex;justify-content:space-between;align-items:center;margin-bottom:15px}.summary h2{font-size:23px;margin:0}.summary p{margin:0;color:var(--muted);font-size:13px}.grid{display:grid;grid-template-columns:repeat(3,1fr);gap:18px}.card{border:1px solid var(--line);border-radius:10px;padding:12px;transition:.18s}.card:hover{transform:translateY(-3px);box-shadow:0 10px 24px #15191f12}.photo{height:190px;border-radius:7px;background:linear-gradient(145deg,#f8f8f8,#f0f1f3);display:grid;place-items:center;overflow:hidden}.photo img{width:100%;height:100%;object-fit:cover}.placeholder{color:#a9adb3;font-size:48px;font-weight:300}.tag{display:inline-block;margin:13px 4px 0;padding:3px 9px;border-radius:20px;background:#fff0f0;color:var(--red);font-size:11px;font-weight:700}.card h3{font-size:19px;margin:5px 4px 2px}.desc{font-size:13px;color:var(--muted);margin:0 4px 12px}.cardfoot{display:flex;justify-content:space-between;align-items:center;margin:0 4px 3px;font-size:13px}.price{font-weight:750}.stock{font-size:12px;color:var(--muted)}.empty{padding:30px 18px;text-align:center;border:1px dashed #d5d8dc;border-radius:10px;background:#fafafa;color:var(--muted);grid-column:1/-1}.back{display:inline-block;margin:30px 0;color:var(--red);font-size:14px;font-weight:700}footer{border-top:1px solid var(--line);padding:21px 0 28px;color:var(--muted);font-size:12px}.foot{display:flex;justify-content:space-between}
        @media(max-width:720px){.wrap{width:calc(100% - 28px)}header{height:62px}.links{display:none}.hero{padding:31px 0 20px}.filters{grid-template-columns:1fr 1fr}.filters .button{grid-column:span 2;height:44px}.control{height:43px}.grid{grid-template-columns:1fr;gap:12px}.card{display:grid;grid-template-columns:40% 1fr;column-gap:12px;align-items:center}.photo{height:140px;grid-row:span 4}.tag{justify-self:start;margin-top:7px}.card h3{margin:1px 0 0}.desc{margin:0}.cardfoot{align-self:start;margin:0}.summary h2{font-size:20px}.foot{display:block}.foot span{display:block;margin:4px 0}}
    </style>
</head>
<body>
<div class="topline"></div>
<header><nav class="wrap" aria-label="Điều hướng chính"><a class="brand" href="<?= site_url('/') ?>"><span class="mark">H</span> HONDA</a><div class="links"><a href="<?= site_url('xe') ?>">Tất cả xe</a><a href="<?= site_url('/') ?>#dich-vu">Dịch vụ</a><a href="<?= site_url('/') ?>#cua-hang">Cửa hàng</a></div><a class="account" href="<?= site_url('/') ?>#tai-khoan">Đăng nhập</a></nav></header>
<main class="wrap">
    <section class="hero"><span class="eyebrow">Danh mục xe Honda</span><h1>Tìm chiếc xe phù hợp với bạn</h1><p>Lọc theo loại phương tiện hoặc tìm theo tên xe, nhãn hiệu và phiên bản.</p></section>
    <form class="filters" method="get" action="<?= site_url('xe') ?>">
        <label class="control"><select name="loai" aria-label="Lọc theo loại phương tiện"><option value="">Tất cả loại xe</option><?php foreach ($cacLoaiPhuongTien as $loai): ?><option value="<?= esc($loai) ?>" <?= $loaiPhuongTien === $loai ? 'selected' : '' ?>><?= esc($loai) ?></option><?php endforeach; ?></select></label>
        <label class="control"><input type="search" name="q" value="<?= esc($tuKhoa) ?>" placeholder="Tên xe, nhãn hiệu hoặc phiên bản" aria-label="Tìm kiếm xe"></label>
        <button class="button" type="submit">Tìm xe</button>
    </form>
    <div class="summary"><h2><?= $loaiPhuongTien !== '' ? esc($loaiPhuongTien) : 'Tất cả xe' ?></h2><p><?= count($danhSachXe) ?> mẫu xe</p></div>
    <section class="grid" aria-label="Danh sách xe">
        <?php if ($loiTaiDuLieu): ?>
            <p class="empty">Chưa kết nối được dữ liệu xe. Vui lòng kiểm tra cấu hình SQL Server.</p>
        <?php elseif ($danhSachXe === []): ?>
            <p class="empty">Chưa tìm thấy xe phù hợp. Thử đổi loại xe hoặc từ khóa tìm kiếm.</p>
        <?php else: ?>
            <?php foreach ($danhSachXe as $xe): ?>
                <article class="card">
                    <div class="photo" aria-hidden="true">
                        <?php if (! empty($xe['HinhAnh'])): ?>
                            <img src="<?= esc(base_url($xe['HinhAnh'])) ?>" alt="">
                        <?php else: ?>
                            <span class="placeholder">Xe</span>
                        <?php endif; ?>
                    </div>
                    <span class="tag"><?= esc($xe['LoaiPhuongTien']) ?></span>
                    <h3><?= esc($xe['TenXe']) ?></h3>
                    <p class="desc"><?= esc($xe['MoTa'] ?? 'Xe Honda phù hợp cho hành trình mỗi ngày.') ?></p>
                    <div class="cardfoot"><span class="price"><?= number_format((float) $xe['GiaBan'], 0, ',', '.') ?> đ</span><span class="stock">Còn <?= (int) $xe['SoLuongTon'] ?> xe</span></div>
                </article>
            <?php endforeach; ?>
        <?php endif; ?>
    </section>
    <a class="back" href="<?= site_url('/') ?>">← Về trang chủ</a>
</main>
<footer><div class="wrap foot"><span>© <?= date('Y') ?> Website giới thiệu và bán xe Honda</span><span>Thông tin xe hiện là dữ liệu minh họa của đồ án.</span></div></footer>
</body>
</html>
