# QuickBite Cart Service

Bài 1: Sửa lỗi cấu hình GitHub Actions cơ bản.

Ứng dụng Spring Boot tối giản dùng Java 17, Gradle Wrapper; `GET /cart` trả về giỏ hàng rỗng.

## Phân tích và sửa lỗi

1. Cấu hình ban đầu: `runs-on` và `steps` ngang hàng với `build`, làm cấu trúc job không hợp lệ. Run: https://github.com/pgtrunghd/quickbite-cart-service/actions/runs/49573622386
2. Sửa thụt lề: đặt `runs-on`, `steps` bên trong job `build`, và các bước bên trong `steps`.
3. Run tiếp theo chạy được checkout và setup Java nhưng build báo `./gradlew: Permission denied`, exit code 126: https://github.com/pgtrunghd/quickbite-cart-service/actions/runs/49573707577
4. Nguyên nhân: file `gradlew` được lưu trong Git với mode `100644`, chưa có quyền thực thi trên Linux. Thêm bước `chmod +x gradlew` trước `./gradlew bootJar`.

## Chạy cục bộ

```bash
chmod +x gradlew
./gradlew bootJar
```

File JAR được tạo trong `build/libs/`.

Workflow: [.github/workflows/ci.yml](.github/workflows/ci.yml).
