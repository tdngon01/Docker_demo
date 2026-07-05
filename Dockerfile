# syntax=docker/dockerfile:1

# Các chú thích được cung cấp xuyên suốt file này để giúp bạn bắt đầu.
# Nếu cần thêm trợ giúp, hãy xem tài liệu tham khảo Dockerfile tại:
# https://docs.docker.com/go/dockerfile-reference/

# Muốn giúp chúng tôi cải thiện mẫu Dockerfile này?
# Hãy gửi phản hồi tại: https://forms.gle/ybq9Krt8jtBL3iCk7

ARG NODE_VERSION=22.22.1

FROM node:${NODE_VERSION}-alpine

# Mặc định sử dụng môi trường Node.js ở chế độ production.
ENV NODE_ENV production

WORKDIR /usr/src/app

# Tải các thư viện phụ thuộc (dependencies) ở một bước riêng
# để tận dụng cơ chế cache của Docker.
#
# Sử dụng cache mount tại /root/.npm để tăng tốc
# cho những lần build tiếp theo.
#
# Sử dụng bind mount cho package.json và package-lock.json
# để không cần phải sao chép (COPY) chúng vào image
# ở bước (layer) này.
RUN --mount=type=bind,source=package.json,target=package.json \
    --mount=type=bind,source=package-lock.json,target=package-lock.json \
    --mount=type=cache,target=/root/.npm \
    npm ci --omit=dev

# Chạy ứng dụng bằng người dùng không phải root
# nhằm tăng tính bảo mật.
USER node

# Sao chép toàn bộ mã nguồn còn lại vào Docker image.
COPY . .

# Khai báo rằng ứng dụng sẽ lắng nghe trên cổng 8080.
EXPOSE 8080

# Chạy ứng dụng.
CMD npm run start