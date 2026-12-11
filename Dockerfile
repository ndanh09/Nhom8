# Stage 1: Build WAR bằng JDK + Ant (hoặc nếu đã có file .war sẵn thì copy trực tiếp)
FROM eclipse-temurin:17-jdk AS build
WORKDIR /app
COPY . .

# Nếu bạn dùng Ant (thấy có build.xml trong dự án) hoặc build sẵn dist/*.war:
RUN apt-get update && apt-get install -y ant --no-install-recommends && rm -rf /var/lib/apt/lists/*
RUN ant dist || true

# Stage 2: Chạy trên Apache Tomcat
FROM tomcat:10.1-jdk17
RUN rm -rf /usr/local/tomcat/webapps/*
# Thay đường dẫn dưới đây theo đúng tên/vị trí file .war xuất ra của bạn
COPY --from=build /app/dist/*.war /usr/local/tomcat/webapps/ROOT.war

# Render cung cấp biến môi trường PORT (mặc định thường là 10000)
ENV PORT=8080
EXPOSE 8080
CMD sed -i "s/8080/${PORT:-8080}/g" /usr/local/tomcat/conf/server.xml && catalina.sh run
