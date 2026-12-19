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

Workflow `Verify multi-stage Docker build` chạy trên GitHub-hosted Ubuntu runner.
Log và artifact `multistage-evidence` cung cấp số đo thực tế sau mỗi lần chạy.
Tại thời điểm tạo repository, chưa có kết quả đo thành công; không dùng số liệu giả định.
Docker cục bộ trong phiên công cụ bị hạn chế truy cập socket. Kết quả CI, nếu thành công,
được ghi rõ là kết quả trên runner, không phải ảnh Terminal máy cá nhân.

Mốc dưới 150 MB trong đề là ước lượng: dung lượng phụ thuộc tag base image,
kiến trúc CPU và thư viện của ứng dụng. Kết luận dựa trên số byte đo được.

## Nộp bài

Dockerfile hoàn chỉnh nằm tại thư mục gốc. Đề yêu cầu thêm ảnh Terminal máy cục bộ
chạy `docker images` so sánh hai image; chụp sau khi chạy `bash verify.sh` tại máy cá nhân.

## Tài liệu chính thức

- https://docs.docker.com/build/building/multi-stage/
- https://hub.docker.com/_/eclipse-temurin
