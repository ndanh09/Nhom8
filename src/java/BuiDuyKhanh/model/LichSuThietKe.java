package model;

/**
 * 1 thiết kế màu áo khách ĐÃ LƯU (bảng thietkemauao) cho trang ADMIN xem danh sách:
 * thêm số lần khách đã đặt mua thiết kế này (đếm từ bảng trangthai).
 */
public class LichSuThietKe extends ThietKeMauAo {

    private int soLanDat;

    public int getSoLanDat() { return soLanDat; }
    public void setSoLanDat(int soLanDat) { this.soLanDat = soLanDat; }

    /** Class CSS của nhãn trạng thái: 0 mới, 1 đã duyệt, 2 từ chối. */
    public String getClassTrangThai() {
        switch (getTrangthai()) {
            case 1:
                return "badge-top";
            case 2:
                return "badge-hide";
            default:
                return "badge-muted";
        }
    }
}
