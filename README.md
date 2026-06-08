# AWS Cloud Web App Deployment with Terraform

Dự án này cung cấp mã nguồn Terraform hoàn chỉnh để triển khai một hệ thống Fullstack Cloud Web Application trên AWS tuân thủ kiến trúc thực tế (Real-World Project). 

## 🏗 Kiến trúc hệ thống
Hệ thống sẽ tự động khởi tạo các tài nguyên sau trên AWS:
1. **VPC Module**: Tạo mạng riêng ảo (VPC) với 2 Public Subnets và 2 Private Subnets.
2. **EC2 Instance**: Máy chủ Web (Apache + PHP) nằm trong Public Subnet, được gán IP Public. Tự động tải mã nguồn Web App và kết nối tự động tới Database.
3. **RDS MySQL**: Cơ sở dữ liệu MySQL nằm hoàn toàn trong Private Subnet để bảo mật, chỉ nhận kết nối từ Web Server.
4. **S3 Bucket**: Nơi lưu trữ các tài nguyên tĩnh (Static Assets).
5. **Security Groups**: Phân luồng mạng an toàn, Web nhận traffic HTTP (80)/SSH (22), còn Database chỉ nhận traffic từ Web SG qua cổng 3306.

## 📁 Cấu trúc thư mục
- `provider.tf`: Khai báo AWS Provider và cấu hình S3 Backend.
- `vpc.tf`: Khởi tạo hạ tầng mạng.
- `ec2.tf`: Cấu hình Web Server EC2.
- `rds.tf`: Cấu hình Database RDS.
- `s3.tf`: Cấu hình S3 Bucket.
- `sg.tf`: Cấu hình tường lửa cho EC2 và RDS.
- `variables.tf` / `outputs.tf`: Quản lý các biến đầu vào và in ra kết quả đầu ra.
- `app/`: Chứa giao diện frontend siêu đẹp (HTML/CSS) và mã backend PHP (`userdata.sh`) để ghi đè lên EC2.
- `bootstrap/`: Thư mục dùng để tự tạo S3 Bucket & DynamoDB dùng cho việc Lock State (dành cho làm việc nhóm).

---

## 🚀 Hướng dẫn sử dụng

### Bước 1: Khởi tạo Backend lưu trạng thái (Tuỳ chọn)
Nếu bạn muốn lưu state của Terraform lên S3 và khoá bằng DynamoDB (Best Practice):
1. Mở terminal tại thư mục `bootstrap` và chạy lệnh: `terraform init` sau đó `terraform apply`.
2. Lấy tên S3 Bucket và DynamoDB Table vừa được tạo ra.
3. Mở file `provider.tf` ở thư mục gốc, bỏ dấu comment ở block `backend "s3"` và điền thông tin thay thế vào.

*(Lưu ý: Nếu bạn chỉ chạy Lab/Test cho bài tập cá nhân, bạn có thể **bỏ qua Bước 1** để hệ thống lưu state ngay trên máy tính của bạn cho đơn giản).*

### Bước 2: Khởi tạo Terraform
Mở Terminal tại thư mục gốc của dự án và chạy:
```bash
terraform init
```
*(Lệnh này giúp Terraform tải xuống các plugin cần thiết của AWS).*

### Bước 3: Xem trước bản kế hoạch triển khai
Kiểm tra xem hệ thống sẽ tạo ra những gì (không bắt buộc):
```bash
terraform plan
```

### Bước 4: Triển khai hệ thống lên AWS (Apply)
Bắt đầu đẩy dự án lên môi trường AWS thực tế:
```bash
terraform apply -auto-approve
```
**Lưu ý:** Quá trình này sẽ mất từ **5 đến 8 phút**. (Vì việc tạo một cỗ máy Cơ sở dữ liệu RDS luôn tốn thời gian khởi động lâu nhất).

### Bước 5: Lấy Link truy cập Web App
Khi tiến trình `apply` chạy được 100%, hãy nhìn vào phần cuối cùng trên Terminal, bạn sẽ thấy danh sách **Outputs**:
```text
Outputs:

rds_endpoint = "simple-web-app-mysql...rds.amazonaws.com:3306"
s3_bucket_name = "simple-web-app-static-assets-a1b2"
vpc_id = "vpc-xxxxxxx"
web_public_ip = "54.xxx.xxx.xxx"
```
Hãy copy dòng địa chỉ IP số nằm ở biến **`web_public_ip`** và dán vào trình duyệt web. Bạn sẽ thấy Web App hiển thị thành công trạng thái kết nối Database và số lượt khách truy cập trực tiếp!

### Bước 6: Xoá tài nguyên (Quan trọng)
Sau khi thực hành xong, để tránh việc AWS tính tiền duy trì EC2 và RDS hàng tháng, bạn BẮT BUỘC phải xoá dự án đi bằng lệnh:
```bash
terraform destroy -auto-approve
```
Lệnh này sẽ dọn dẹp sạch sẽ toàn bộ mọi thứ trên AWS trả lại nguyên trạng cho bạn.
