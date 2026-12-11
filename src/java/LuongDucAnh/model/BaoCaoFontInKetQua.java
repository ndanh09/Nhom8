package model;

import java.util.ArrayList;
import java.util.List;

/**
 * Kết quả đầy đủ của BÁO CÁO FONT CHỮ & MẪU IN: 3 bảng xếp hạng + số tổng.
 * Cả 3 bảng và các số tổng đều được tính từ CÙNG MỘT lần đọc dữ liệu nên luôn khớp nhau:
 * tổng "số áo đặt in" của bảng font = của bảng kiểu in = của bảng mẫu áo = tongSoAoDat.
 */
public class BaoCaoFontInKetQua {

    private List<BaoCaoFontIn> dsFont = new ArrayList<>();
    private List<BaoCaoFontIn> dsKieu = new ArrayList<>();
    private List<BaoCaoFontIn> dsMauAo = new ArrayList<>();

    private long tongSoAoDat;
    private long tongSoAoDaBan;
    private long tongSoAoHuy;
    private long tongDoanhThu;
    private long tongDoanhThuPhiIn;
    private BaoCaoFontIn fontDungNhieuNhat;   // font có số áo đặt in nhiều nhất (không phụ thuộc cách xếp bảng)

    public List<BaoCaoFontIn> getDsFont() { return dsFont; }
    public void setDsFont(List<BaoCaoFontIn> dsFont) { this.dsFont = dsFont; }

    public List<BaoCaoFontIn> getDsKieu() { return dsKieu; }
    public void setDsKieu(List<BaoCaoFontIn> dsKieu) { this.dsKieu = dsKieu; }

    public List<BaoCaoFontIn> getDsMauAo() { return dsMauAo; }
    public void setDsMauAo(List<BaoCaoFontIn> dsMauAo) { this.dsMauAo = dsMauAo; }

    public long getTongSoAoDat() { return tongSoAoDat; }
    public void setTongSoAoDat(long tongSoAoDat) { this.tongSoAoDat = tongSoAoDat; }

    public long getTongSoAoDaBan() { return tongSoAoDaBan; }
    public void setTongSoAoDaBan(long tongSoAoDaBan) { this.tongSoAoDaBan = tongSoAoDaBan; }

    public long getTongSoAoHuy() { return tongSoAoHuy; }
    public void setTongSoAoHuy(long tongSoAoHuy) { this.tongSoAoHuy = tongSoAoHuy; }

    public long getTongDoanhThu() { return tongDoanhThu; }
    public void setTongDoanhThu(long tongDoanhThu) { this.tongDoanhThu = tongDoanhThu; }

    public long getTongDoanhThuPhiIn() { return tongDoanhThuPhiIn; }
    public void setTongDoanhThuPhiIn(long tongDoanhThuPhiIn) { this.tongDoanhThuPhiIn = tongDoanhThuPhiIn; }

    /** Font có SỐ ÁO ĐẶT IN nhiều nhất (cố định theo số áo, dù bảng đang xếp theo tiêu chí nào); null nếu chưa có đơn in. */
    public BaoCaoFontIn getFontDungNhieuNhat() { return fontDungNhieuNhat; }
    public void setFontDungNhieuNhat(BaoCaoFontIn fontDungNhieuNhat) { this.fontDungNhieuNhat = fontDungNhieuNhat; }

    public boolean isCoDuLieu() {
        return tongSoAoDat > 0;
    }
}
