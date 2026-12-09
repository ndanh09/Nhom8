package model;

/**
 * 1 phát hiện của chức năng KIỂM TRA LỖI BỐ CỤC & THÀNH PHẦN VƯỢT KHỎI VÙNG IN (luồng Quản lý sản phẩm).
 * Mức độ: CANH_BAO (nên xem lại, vẫn in được) hoặc LOI (in ra sẽ hỏng / sai - nên từ chối hoặc yêu cầu khách sửa).
 */
public class LoiBoCuc {

    public static final int CANH_BAO = 1;
    public static final int LOI = 2;

    private final String ma;
    private final int mucdo;
    private final String noidung;
    private final String goiy;

    public LoiBoCuc(String ma, int mucdo, String noidung, String goiy) {
        this.ma = ma;
        this.mucdo = mucdo;
        this.noidung = noidung;
        this.goiy = goiy;
    }

    /** Mã ổn định của loại lỗi, vd LOGO_DE_BO_TAY (lưu vào nhật ký xử lý). */
    public String getMa() { return ma; }

    public int getMucdo() { return mucdo; }

    public String getNoidung() { return noidung; }

    /** Gợi ý cách sửa (có thể null). */
    public String getGoiy() { return goiy; }

    public boolean isLoi() {
        return mucdo >= LOI;
    }

    public String getTenMucDo() {
        return isLoi() ? "Lỗi" : "Cảnh báo";
    }
}
