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

#==========================HUONG DAN VIET Dockerfile=========================
# # Bước 1: Chọn hệ điều hành cơ sở (Base image). Dùng bản 'alpine' cho nhẹ.
# FROM node:18-alpine

# # Bước 2: Tạo một thư mục ảo bên trong container để làm việc
# WORKDIR /app

# # Bước 3: Copy 2 file quản lý thư viện vào trước (package.json và package-lock.json)
# COPY package*.json ./

# # Bước 4: Cài đặt thư viện. 
# # (Làm bước này trước khi copy toàn bộ code giúp Docker lưu cache lại, 
# # lần sau build sẽ cực kỳ nhanh nếu bạn không thêm thư viện mới).
# RUN npm install

# # Bước 5: Copy toàn bộ mã nguồn của bạn vào container
# COPY . .

# # Bước 6: Khai báo cổng mà app của bạn đang chạy (ví dụ 3000)
# EXPOSE 3000

# # Bước 7: Lệnh khởi chạy ứng dụng khi container bắt đầu
# CMD ["npm", "start"]
# ==================================================================================