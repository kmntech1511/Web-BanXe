# Xây dựng website bán xe Honda

Đồ án kết thúc môn **Phát triển web mã nguồn mở**, sử dụng PHP, CodeIgniter 4 và SQL Server.

## Nhóm thực hiện

| STT | Họ tên | Mã số sinh viên | Mã lớp |
|---:|---|---:|---|
| 1 | Thạch Ngọc Phú | 110123039 | DA23TTA |
| 2 | Trương Quang Khải | 110123019 | DA23TTA |
| 3 | Ngô Thanh Trà | 110123189 | DA23TTD |

## Cách dự án chạy

Hướng dẫn này dành cho **Windows và PowerShell**, kể cả máy chưa có môi trường phát triển.

```text
Trình duyệt: http://localhost:8080
    → Docker: PHP 8.3 + CodeIgniter 4
    → host.docker.internal:1433
    → SQL Server trên Windows: WebBanXeHonda

SSMS → SQL Server trên Windows để xem bảng và quản lý dữ liệu
```

Docker chạy PHP, Composer và driver SQL Server. SQL Server được cài trực tiếp trên Windows; SSMS là ứng dụng quản lý SQL Server. Có thể đóng hoặc Disconnect SSMS khi chạy web, miễn dịch vụ SQL Server vẫn chạy.

**Mỗi thành viên có database và mật khẩu riêng trên máy mình.** Git chia sẻ mã nguồn và script tạo bảng; dữ liệu nhập trên máy một người không tự xuất hiện trên máy người khác.

Hiện dự án có bộ khung CI4, script tạo database và cấu hình kết nối. Trang chủ hiện là trang chào CI4; các chức năng bán xe sẽ được phát triển tiếp.

## 1. Cài phần mềm trên máy mới

| Phần mềm | Mục đích / lưu ý |
|---|---|
| [Git for Windows](https://git-scm.com/downloads/win) | Clone, pull và push mã nguồn |
| [Docker Desktop](https://www.docker.com/products/docker-desktop/) | Chạy PHP và Composer; bật WSL 2 nếu trình cài đặt yêu cầu, dùng Linux containers |
| [SQL Server Developer hoặc Express](https://www.microsoft.com/en-us/sql-server/sql-server-downloads) | Cài **Database Engine Services** để lưu dữ liệu |
| [SQL Server Management Studio — SSMS](https://learn.microsoft.com/en-us/ssms/install/install) | Chạy script SQL và xem dữ liệu |
| [Visual Studio Code](https://code.visualstudio.com/) | Soạn thảo mã nguồn |

Khi cài SQL Server, ghi lại tên instance và thêm tài khoản Windows hiện tại làm quản trị viên SQL Server. Có thể dùng default instance `MSSQLSERVER`; nếu chọn Express, instance thường là `SQLEXPRESS`. Tên thực tế phụ thuộc lựa chọn lúc cài.

Không cần cài PHP, Composer hoặc XAMPP riêng trên Windows. Các công cụ PHP đã được cấu hình trong Dockerfile.

Mở Docker Desktop, đợi engine chạy, sau đó mở PowerShell và kiểm tra:

```powershell
git --version
docker --version
docker compose version
```

## 2. Lấy mã nguồn

Lần đầu, mở PowerShell ở thư mục muốn lưu dự án rồi chạy:

```powershell
git clone https://github.com/kmntech1511/Web-BanXe.git
cd Web-BanXe
code .
```

Nếu đã clone, mở thư mục dự án có file `compose.yml` và chạy `git pull` sau khi đã lưu/commit công việc riêng.

**Từ bước này, các lệnh PowerShell đều chạy tại thư mục gốc `Web-BanXe/`, cùng cấp với `compose.yml`.** Không chạy lại lệnh `create-project`; bộ khung CI4 đã nằm trong repo.

## 3. Chuẩn bị SQL Server trên Windows

### 3.1. Kết nối quản trị bằng SSMS

Mở SSMS → **Connect → Database Engine…**:

| Mục | Giá trị |
|---|---|
| Server type | Database Engine |
| Server name | `localhost` với default instance, hoặc `.\SQLEXPRESS` nếu đã cài instance tên SQLEXPRESS |
| Authentication | Windows Authentication |

Có thể dùng tên máy hoặc tên instance hiển thị lúc cài SQL Server. Mỗi người dùng tên server trên máy mình.

Nếu báo lỗi chứng chỉ tự ký khi kết nối SQL Server trên máy cá nhân, chọn **Trust server certificate** trong cửa sổ kết nối; bấm **Options >>** nếu tùy chọn bị ẩn.

### 3.2. Cho phép tài khoản SQL Server đăng nhập

1. Trong **Object Explorer**, nhấp phải vào server → **Properties**.
2. Chọn **Security**.
3. Chọn **SQL Server and Windows Authentication mode** → **OK**.

### 3.3. Bật TCP/IP ở cổng 1433

1. Mở **SQL Server Configuration Manager** từ Start của Windows.
2. Vào **SQL Server Network Configuration → Protocols for [instance đã cài]**. Ví dụ `MSSQLSERVER` hoặc `SQLEXPRESS`.
3. Bật **TCP/IP → Enabled**.
4. Mở **Properties** của TCP/IP; ở tab **Protocol**, đặt **Listen All = Yes** để dùng cấu hình IPAll.
5. Ở tab **IP Addresses**, kéo xuống **IPAll**: xóa nội dung **TCP Dynamic Ports**, đặt **TCP Port = 1433**.
6. Trong **SQL Server Services**, khởi động lại **SQL Server ([instance đã cấu hình])** để áp dụng cả thay đổi xác thực và TCP/IP.

Nếu máy có nhiều instance, dùng cổng 1433 cho đúng instance của dự án và tránh trùng cổng với instance khác. Với cổng TCP cố định, ứng dụng dùng host + cổng; không cần thêm `\SQLEXPRESS` vào hostname của CI4.

### 3.4. Tạo database và bảng

Trong SSMS, dùng kết nối quản trị ở bước 3.1:

1. Chọn **File → Open → File…**, mở [database/schema.sql](database/schema.sql) trong repo.
2. Bấm **Execute** hoặc **F5** để chạy toàn bộ file.
3. Kiểm tra không có lỗi; nhấp phải **Databases → Refresh** để thấy `WebBanXeHonda`.

Script tạo database, 8 bảng, khóa ngoại, ràng buộc, index và mã tự sinh bằng sequence. Lần đầu tạo database, các bảng chưa có dữ liệu mẫu.

Để thêm xe minh họa cho trang chủ, mở và chạy tiếp [database/seed_data.sql](database/seed_data.sql) trong SSMS. Script có thể chạy lại mà không thêm trùng các mẫu xe; giá trong đó chỉ phục vụ đồ án.

| Bảng | Dữ liệu |
|---|---|
| `DanhMuc` | Danh mục xe |
| `NhaCungCap` | Nhà cung cấp |
| `NguoiDung` | Tài khoản người dùng |
| `Xe` | Sản phẩm xe |
| `DanhGia` | Đánh giá xe |
| `DonHang` | Đơn hàng |
| `ChiTietDonHang` | Các xe trong đơn hàng |
| `ChamSocKhachHang` | Yêu cầu chăm sóc khách hàng |

### 3.5. Tạo tài khoản cho ứng dụng

Mở **New Query** trong kết nối quản trị. **Thay mật khẩu mẫu bên dưới bằng mật khẩu riêng đáp ứng chính sách SQL Server** rồi chạy đoạn này một lần:

```sql
USE [master];
GO

CREATE LOGIN [webbanxe_app]
WITH PASSWORD = N'THAY_BANG_MAT_KHAU_RIENG_CUA_BAN',
     CHECK_POLICY = ON;
GO

USE [WebBanXeHonda];
GO

CREATE USER [webbanxe_app] FOR LOGIN [webbanxe_app];

GRANT SELECT, INSERT, UPDATE, DELETE
ON SCHEMA::[dbo] TO [webbanxe_app];
GO
```

Đây là tài khoản truy cập database của PHP; tài khoản đăng nhập website sẽ được quản lý riêng trong bảng `NguoiDung`. Dùng kết nối quản trị để thay đổi cấu trúc bảng.

Thử mở kết nối **mới** bằng **Connect → Database Engine…**:

| Mục | Giá trị |
|---|---|
| Server name | `tcp:localhost,1433` |
| Authentication | SQL Server Authentication |
| Login | `webbanxe_app` |
| Password | Mật khẩu vừa đặt |

Kết nối được và thấy `WebBanXeHonda` là hoàn tất phần SQL Server. Nếu báo login đã tồn tại, dùng tài khoản đã tạo và mật khẩu tương ứng; không cần chạy lại `CREATE LOGIN` mỗi lần khởi động web.

## 4. Tạo cấu hình riêng cho CI4

Lần đầu, sao chép file mẫu bằng PowerShell:

```powershell
Copy-Item ci4/env ci4/.env
```

Chỉ sao chép khi chưa có `ci4/.env`; chạy lại sẽ ghi đè cấu hình cá nhân. File phải có tên chính xác **`.env`**, nằm trong `ci4/`, cùng cấp với `spark` và `composer.json`.

Mở `ci4/.env` và kiểm tra:

```dotenv
CI_ENVIRONMENT = development

app.baseURL = 'http://localhost:8080/'

database.default.hostname = host.docker.internal
database.default.port = 1433
database.default.database = WebBanXeHonda
database.default.username = webbanxe_app
database.default.password = 'YOUR_SQL_SERVER_PASSWORD'
database.default.DBDriver = SQLSRV
database.default.charset = UTF-8
database.default.encrypt = false
```

Thay `YOUR_SQL_SERVER_PASSWORD` bằng mật khẩu đã tạo ở bước 3.5, rồi lưu file. Giữ dấu nháy bao quanh mật khẩu; chọn mật khẩu không chứa dấu nháy đơn để dễ điền vào các ví dụ trên.

`host.docker.internal` trỏ từ container về Windows. Đặt `localhost` trong cấu hình PHP sẽ trỏ vào chính container, nên không tìm thấy SQL Server trên Windows.

Thiết lập `development` và `encrypt = false` phục vụ môi trường phát triển trên máy cá nhân. Khi triển khai lên server cần cấu hình lại môi trường và kết nối TLS.

**Không đưa mật khẩu thật vào `ci4/env`, README hoặc script SQL trong repo.** File `ci4/env` là mẫu dùng chung; `ci4/.env` là cấu hình cá nhân đã được Git bỏ qua.

## 5. Cài thư viện và khởi chạy web

Mở Docker Desktop và kiểm tra dịch vụ SQL Server trên Windows đang chạy. Chạy lần lượt, đợi mỗi lệnh hoàn tất:

```powershell
docker compose build
docker compose run --rm web composer install
docker compose up -d
```

Lần build đầu cần Internet để tải image, thư viện hệ thống và driver. `composer install` tạo `ci4/vendor/` từ phiên bản thư viện trong `ci4/composer.lock`; thư mục vendor không được đưa lên Git.

Mở [http://localhost:8080](http://localhost:8080). Hiện trang chào CodeIgniter là xác nhận PHP và CI4 chạy được; cần kiểm tra database riêng ở bước tiếp theo.

## 6. Kiểm tra CI4 kết nối database

Khi container web đang chạy:

```powershell
docker compose exec web php spark db:table --show
```

Lệnh chỉ đọc danh sách bảng. Nếu hiện đủ 8 bảng ở bước 3.4 thì CI4 đã kết nối database thành công, kể cả khi bảng chưa có bản ghi.

Để xem hoặc sửa dữ liệu bằng giao diện, mở SSMS → `WebBanXeHonda` → **Tables**, nhấp phải vào bảng → **Select Top 1000 Rows** hoặc **Edit Top 200 Rows**. SSMS không cần mở liên tục để website hoạt động.

## 7. Làm việc những lần sau

Mỗi lần mở máy: mở Docker Desktop, đảm bảo dịch vụ SQL Server đang chạy, vào thư mục dự án rồi chạy:

```powershell
docker compose up -d
```

Sau khi pull thay đổi từ nhóm, dùng các lệnh tương ứng:

| Thay đổi | Việc cần làm |
|---|---|
| Code PHP, view, CSS, JS | Tải lại trang; code được gắn trực tiếp từ `ci4/` vào container |
| `ci4/composer.lock` hoặc `composer.json` | Chạy `docker compose run --rm web composer install` |
| Dockerfile hoặc cấu hình build | Chạy `docker compose up -d --build` |
| File mẫu `ci4/env` | Đối chiếu và bổ sung giá trị cần thiết vào `.env` riêng |
| Script database | Đọc thay đổi và thống nhất cách cập nhật với nhóm; dữ liệu cục bộ không tự đồng bộ qua Git |

Các lệnh thường dùng:

```powershell
# Xem trạng thái container
docker compose ps

# Xem log web
docker compose logs --tail=100 web

# Khởi động lại web
docker compose restart web

# Dừng và gỡ container của dự án khi kết thúc buổi làm
docker compose down
```

`docker compose down` không xóa database trên SQL Server Windows. Không cần tạo lại database, login hay file `.env` mỗi lần chạy dự án.

## 8. Cấu trúc dự án và nơi viết code

```text
Web-BanXe/
├── ci4/                         # Ứng dụng CodeIgniter 4
│   ├── app/
│   │   ├── Config/Routes.php    # Khai báo URL và controller xử lý
│   │   ├── Controllers/        # Xử lý yêu cầu từ trình duyệt
│   │   ├── Models/             # Truy cập dữ liệu
│   │   ├── Views/              # Giao diện HTML/PHP
│   │   └── Database/           # Migration/seeder PHP, chưa dùng để tạo bảng hiện tại
│   ├── public/                 # Điểm vào web, CSS, JS, ảnh tĩnh
│   ├── tests/                  # Mã kiểm thử
│   ├── writable/               # Log, cache, session và file sinh ra khi chạy
│   ├── vendor/                 # Thư viện Composer, được tạo khi cài đặt
│   ├── .env                    # Cấu hình cá nhân, Git bỏ qua
│   ├── env                     # Mẫu cấu hình để chia sẻ
│   ├── composer.json           # Khai báo thư viện
│   ├── composer.lock           # Chốt phiên bản thư viện cho cả nhóm
│   └── spark                   # Công cụ dòng lệnh CI4
├── database/schema.sql         # Tạo/cập nhật cấu trúc SQL Server bằng SSMS
├── docker/php/Dockerfile        # PHP 8.3, Composer, ODBC 18 và sqlsrv
├── compose.yml                 # Dịch vụ web tại cổng 8080
├── .gitignore
└── README.md                    # Hướng dẫn của dự án
```

`database/` ngoài cùng chứa script SQL. `ci4/app/Database/` chứa code migration và seeder của CI4; cả hai được giữ đúng vị trí như trên. Hiện cấu trúc bảng được quản lý bằng `database/schema.sql`, nên không cần chạy migration để hoàn thành cài đặt.

Đưa code, cấu hình dùng chung, `composer.json`, `composer.lock` và `schema.sql` lên Git. Các file `.env`, `vendor/`, log, cache, session và bản sao lưu database đã được ignore. Không sửa code thư viện trong `vendor/`, vì Composer có thể cài lại thư mục đó.

## 9. Lỗi thường gặp

| Hiện tượng | Cách kiểm tra / xử lý |
|---|---|
| Docker báo không kết nối được engine | Mở Docker Desktop, đợi engine chạy; kiểm tra đang dùng Linux containers |
| `no configuration file provided` | Chuyển terminal về thư mục chứa `compose.yml` |
| Thiếu `vendor/autoload.php` hoặc thư viện CI4 | Chạy `docker compose run --rm web composer install` |
| Cổng 8080 đã được sử dụng | Dừng ứng dụng đang dùng cổng đó; hoặc đổi thành `8081:8080` trong Compose và đổi `app.baseURL` sang `http://localhost:8081/` |
| Trang chào chạy nhưng kiểm tra database lỗi | Trang chào chưa truy vấn database; kiểm tra file `ci4/.env` và chạy lại bước 6 |
| `The required PHP extension "sqlsrv" is not loaded` hoặc `sqlsrv_connect()` không tồn tại | Build lại image bằng `docker compose up -d --build`; kiểm tra extension với `docker compose exec web php --ri sqlsrv`, sau đó chạy lại bước 6 |
| `Login failed for user 'webbanxe_app'` | Thử lại kết nối SQL Authentication trong SSMS; kiểm tra Mixed Mode, login và mật khẩu trong `.env` |
| `Cannot open database ... requested by the login` | Kiểm tra đã chạy `schema.sql`, đúng tên database và đã tạo user/cấp quyền ở bước 3.5 |
| Timeout / không kết nối được SQL Server | Kiểm tra dịch vụ SQL Server, đúng instance, TCP/IP, cổng 1433 và đã restart dịch vụ. Thử `tcp:localhost,1433` trong SSMS trước |
| SSMS dùng TCP được nhưng Docker vẫn timeout | Kiểm tra hostname `host.docker.internal` trong `.env` và Windows Firewall cho kết nối từ Docker/WSL đến SQL Server; chỉ cho phép phạm vi mạng phát triển cần thiết |
| SSMS báo lỗi chứng chỉ tự ký | Với SQL Server cục bộ, bật **Trust server certificate** khi kết nối |
| Git cảnh báo `LF will be replaced by CRLF` | Đây là cảnh báo kiểu xuống dòng, không phải lỗi push |

Khi cần nhờ nhóm hỗ trợ, gửi lệnh đã chạy và nội dung lỗi; che mật khẩu nếu lỗi hoặc ảnh chụp có thông tin đăng nhập.
