package model;

public class dangkytaikhoan {
    private String email;
    private String hoten;
    private String matkhau;
    private String sodienthoai; // Thêm thuộc tính mới
    private String diachi; // Địa chỉ nhận hàng mặc định (lưu để tự điền lần thanh toán sau)
    private String trangthai; // Trạng thái tài khoản: "Đang hoạt động" / "Đã khóa"
    private String avatar; // Tên file ảnh đại diện (NULL = dùng ảnh mặc định). Xem migration_hoso_khachhang.sql
    private java.util.Date updatedAt; // Thời điểm khách cập nhật hồ sơ gần nhất (NULL = chưa cập nhật)
    private int diem; // Điểm thưởng (chỉ đọc, hiển thị ở trang cá nhân)

    public dangkytaikhoan() {
    }

    // Cập nhật Constructor đầy đủ tham số
    public dangkytaikhoan(String email, String hoten, String matkhau, String sodienthoai) {
        this.email = email;
        this.hoten = hoten;
        this.matkhau = matkhau;
        this.sodienthoai = sodienthoai;
    }

    public dangkytaikhoan(String email, String hoten, String matkhau, String sodienthoai, String diachi) {
        this.email = email;
        this.hoten = hoten;
        this.matkhau = matkhau;
        this.sodienthoai = sodienthoai;
        this.diachi = diachi;
    }

    public String getTrangthai() {
        return trangthai;
    }

    public void setTrangthai(String trangthai) {
        this.trangthai = trangthai;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getHoten() {
        return hoten;
    }

    public void setHoten(String hoten) {
        this.hoten = hoten;
    }

    public String getMatkhau() {
        return matkhau;
    }

    public void setMatkhau(String matkhau) {
        this.matkhau = matkhau;
    }

    public String getSodienthoai() {
        return sodienthoai;
    }

    public void setSodienthoai(String sodienthoai) {
        this.sodienthoai = sodienthoai;
    }

    public String getDiachi() {
        return diachi;
    }

    public void setDiachi(String diachi) {
        this.diachi = diachi;
    }

    public String getAvatar() {
        return avatar;
    }

    public void setAvatar(String avatar) {
        this.avatar = avatar;
    }

    public java.util.Date getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(java.util.Date updatedAt) {
        this.updatedAt = updatedAt;
    }

    public int getDiem() {
        return diem;
    }

    public void setDiem(int diem) {
        this.diem = diem;
    }
}