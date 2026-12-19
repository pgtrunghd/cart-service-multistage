# Bài 2: Hoàn thiện Dockerfile Multi-stage Build

Bài tập: https://portal.rikkei.edu.vn/learn/212/homework/9390

## Hai chỗ trống cần điền

```dockerfile
FROM eclipse-temurin:17-jre-alpine
COPY --from=builder /app/build/libs/app.jar app.jar
```

Stage `builder` dùng JDK 17 và Gradle Wrapper để tạo executable Spring Boot JAR.
Stage runtime dùng JRE 17 và chỉ nhận JAR qua `COPY --from=builder`.
Mã nguồn thô, JDK, Gradle Wrapper và cache build không được sao chép sang runtime.
JAR vẫn chứa bytecode có thể phân tích; multi-stage không phải cơ chế mã hóa mã nguồn.

`bootJar.archiveFileName = 'app.jar'` giúp chọn chính xác executable JAR,
tránh lấy nhầm `*-plain.jar`. Dockerfile cấp quyền chạy cho `gradlew` trước khi build.

## Mã nguồn

Giữ ứng dụng Java 17 của [quickbite-cart-service](https://github.com/pgtrunghd/quickbite-cart-service/tree/524120a71c0d13c8f05de05d938d01d4ee78af5b).
API `GET /cart` trả về `{"items":[],"total":0}`.
Thay đổi cấu hình Gradle duy nhất: cố định tên executable JAR thành `app.jar`.

## Build và đo tại máy cục bộ

Yêu cầu Docker đang chạy, Python 3 và curl. Chạy:

```bash
bash verify.sh
docker images --filter 'reference=cart-service:*'
```

Script build cùng ứng dụng bằng `Dockerfile.single` và `Dockerfile`, xuất bảng
`docker images`, đo byte bằng `docker image inspect`, tính phần trăm giảm,
kiểm tra runtime không chứa source/Gradle/JDK và gọi API của container thật.
Hai image cùng kiến trúc và cùng mã nguồn để so sánh có ý nghĩa.

## Kết quả kiểm chứng

[GitHub Actions thành công](https://github.com/pgtrunghd/cart-service-multistage/actions/runs/50504065765)
ngày 19/12/2026. Môi trường: GitHub-hosted Ubuntu, linux/amd64.
Hai image build thành công; runtime không còn `/app/src`, Gradle Wrapper hoặc `javac`.
Container khởi động thành công, `GET /cart` trả về `{"items":[],"total":0}`;
log kết thúc bằng `MULTISTAGE_OK`.

| Chỉ số đo | Single-stage | Multi-stage |
|---|---:|---:|
| Hiển thị bằng `docker images` | 1,01 GB | 304 MB |
| Trường `Size` từ `docker image inspect` (byte) | 385.118.776 | 88.908.311 |
| Trường `Size` quy đổi MB thập phân | 385,12 MB | 88,91 MB |

Theo trường `Size` của API: giảm **296,21 MB (76,91%)**.
Số hiển thị của Docker CLI và trường `Size` không trùng nhau trong lần chạy này;
bảng giữ riêng hai cách đo, không trộn chúng khi tính tỷ lệ.
Mốc 150 MB trong đề là ước lượng; thực tế `docker images` ở môi trường CI này hiển thị 304 MB.

Xem [trích log thực tế](ci-result.txt) và artifact `multistage-evidence`
trong lần chạy thành công để lấy `docker-images.txt`, `images.json`, `size-report.md`,
`cart-response.json`, `runtime.log` và log kiểm chứng đầy đủ.

Docker cục bộ trong phiên công cụ bị hạn chế truy cập socket.
Các kết quả trên được đo trên runner GitHub Actions, không phải Terminal máy cá nhân.

![Ảnh báo cáo CI thành công, số đo bằng docker image inspect](ci-success.png)

## Nộp bài

Dockerfile hoàn chỉnh nằm tại thư mục gốc. Đề yêu cầu thêm ảnh Terminal máy cục bộ
chạy `docker images` so sánh hai image; chụp sau khi chạy `bash verify.sh` tại máy cá nhân.

## Tài liệu chính thức

- https://docs.docker.com/build/building/multi-stage/
- https://hub.docker.com/_/eclipse-temurin
