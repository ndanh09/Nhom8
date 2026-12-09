package util;

import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.YearMonth;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.time.temporal.ChronoField;
import java.time.temporal.IsoFields;

/**
 * Khoảng thời gian của Báo cáo tỷ lệ đơn hàng (Hoàng Thanh Sơn).
 *
 * Luôn là khoảng nửa mở [tu, den): BAO GỒM thời điểm bắt đầu, KHÔNG bao gồm thời điểm kết thúc
 * (vd cả ngày 21/11 là [21/11 00:00, 22/11 00:00)) để không trùng hay thiếu đơn ở ranh giới.
 * Mọi mốc tính theo múi giờ Việt Nam (Asia/Ho_Chi_Minh), độc lập với múi giờ của JVM.
 *
 * Trục thời gian của biểu đồ cột theo từng chế độ lọc:
 *   Ngày -> theo giờ (24 cột); Tuần -> theo ngày (7 cột); Tháng -> theo ngày (28-31 cột);
 *   Quý -> theo tháng (3 cột); Năm -> theo tháng (12 cột).
 */
public final class KhoangThoiGianBaoCao {

    public static final ZoneId VN = ZoneId.of("Asia/Ho_Chi_Minh");
    public static final String LOAI_NGAY = "ngay", LOAI_TUAN = "tuan", LOAI_THANG = "thang", LOAI_QUY = "quy", LOAI_NAM = "nam";
    public static final String TRUC_GIO = "gio", TRUC_NGAY = "ngay", TRUC_THANG = "thang";

    private static final int NAM_MIN = 2000, NAM_MAX = 2100;
    private static final DateTimeFormatter DMY = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    private static final DateTimeFormatter DM = DateTimeFormatter.ofPattern("dd/MM");
    private static final String[] THU = {"T2", "T3", "T4", "T5", "T6", "T7", "CN"};

    public final String loai;
    public final LocalDateTime tu;      // bao gồm
    public final LocalDateTime den;     // KHÔNG bao gồm
    public final String truc;           // gio | ngay | thang
    public final String[] nhan;         // nhãn từng cột của trục thời gian
    public final String moTa;           // mô tả hiển thị cho người dùng
    public final LocalDate ngayDau;     // ngày đầu của khoảng (để hiển thị)
    public final LocalDate ngayCuoi;    // ngày cuối của khoảng (bao gồm, để hiển thị)

    private KhoangThoiGianBaoCao(String loai, LocalDateTime tu, LocalDateTime den, String truc, String[] nhan, String moTa) {
        this.loai = loai;
        this.tu = tu;
        this.den = den;
        this.truc = truc;
        this.nhan = nhan;
        this.moTa = moTa;
        this.ngayDau = tu.toLocalDate();
        this.ngayCuoi = den.minusDays(1).toLocalDate();
    }

    public int soCot() {
        return nhan.length;
    }

    /** Ngày hiện tại theo giờ Việt Nam. */
    public static LocalDate homNay() {
        return LocalDate.now(VN);
    }

    /** Số tuần ISO của năm (52 hoặc 53). */
    public static int soTuanTrongNam(int nam) {
        return LocalDate.of(nam, 12, 28).get(IsoFields.WEEK_OF_WEEK_BASED_YEAR);
    }

    private static int soNam(String s, String ten) {
        if (s == null || s.trim().isEmpty()) {
            throw new IllegalArgumentException("Vui lòng chọn " + ten + ".");
        }
        int v;
        try {
            v = Integer.parseInt(s.trim());
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Giá trị " + ten + " không hợp lệ.");
        }
        return v;
    }

    private static int nam(String s) {
        int n = soNam(s, "năm");
        if (n < NAM_MIN || n > NAM_MAX) {
            throw new IllegalArgumentException("Năm phải nằm trong khoảng " + NAM_MIN + " - " + NAM_MAX + ".");
        }
        return n;
    }

    /**
     * Dựng khoảng thời gian từ tham số lọc.
     *
     * @throws IllegalArgumentException tham số thiếu / sai (thông điệp thân thiện, hiển thị được cho người dùng)
     */
    public static KhoangThoiGianBaoCao tao(String loai, String ngay, String namStr, String thangStr, String quyStr, String tuanStr) {
        if (loai == null) {
            throw new IllegalArgumentException("Thiếu chế độ báo cáo.");
        }
        switch (loai) {
            case LOAI_NGAY: {
                LocalDate d;
                try {
                    d = LocalDate.parse(ngay == null ? "" : ngay.trim());
                } catch (DateTimeParseException e) {
                    throw new IllegalArgumentException("Ngày không hợp lệ. Vui lòng chọn lại.");
                }
                if (d.getYear() < NAM_MIN || d.getYear() > NAM_MAX) {
                    throw new IllegalArgumentException("Năm phải nằm trong khoảng " + NAM_MIN + " - " + NAM_MAX + ".");
                }
                String[] nhan = new String[24];
                for (int h = 0; h < 24; h++) {
                    nhan[h] = String.format("%02dh", h);
                }
                return new KhoangThoiGianBaoCao(loai, d.atStartOfDay(), d.plusDays(1).atStartOfDay(), TRUC_GIO, nhan,
                        "Ngày " + d.format(DMY));
            }
            case LOAI_TUAN: {
                int n = nam(namStr);
                int w = soNam(tuanStr, "tuần");
                int tong = soTuanTrongNam(n);
                if (w < 1 || w > tong) {
                    throw new IllegalArgumentException("Năm " + n + " chỉ có " + tong + " tuần (tuần chọn: " + w + ").");
                }
                LocalDate thuHai = LocalDate.of(n, 1, 4).with(IsoFields.WEEK_OF_WEEK_BASED_YEAR, w).with(ChronoField.DAY_OF_WEEK, DayOfWeek.MONDAY.getValue());
                String[] nhan = new String[7];
                for (int i = 0; i < 7; i++) {
                    nhan[i] = THU[i] + " " + thuHai.plusDays(i).format(DM);
                }
                LocalDate chuNhat = thuHai.plusDays(6);
                return new KhoangThoiGianBaoCao(loai, thuHai.atStartOfDay(), thuHai.plusDays(7).atStartOfDay(), TRUC_NGAY, nhan,
                        "Tuần " + w + "/" + n + " (Thứ Hai " + thuHai.format(DMY) + " - Chủ nhật " + chuNhat.format(DMY) + ")");
            }
            case LOAI_THANG: {
                int n = nam(namStr);
                int m = soNam(thangStr, "tháng");
                if (m < 1 || m > 12) {
                    throw new IllegalArgumentException("Tháng phải từ 1 đến 12.");
                }
                YearMonth ym = YearMonth.of(n, m);
                int ngayTrongThang = ym.lengthOfMonth();
                String[] nhan = new String[ngayTrongThang];
                for (int i = 0; i < ngayTrongThang; i++) {
                    nhan[i] = ym.atDay(i + 1).format(DM);
                }
                return new KhoangThoiGianBaoCao(loai, ym.atDay(1).atStartOfDay(), ym.plusMonths(1).atDay(1).atStartOfDay(), TRUC_NGAY, nhan,
                        "Tháng " + m + "/" + n);
            }
            case LOAI_QUY: {
                int n = nam(namStr);
                int q = soNam(quyStr, "quý");
                if (q < 1 || q > 4) {
                    throw new IllegalArgumentException("Quý phải từ 1 đến 4.");
                }
                int thangDau = (q - 1) * 3 + 1;
                LocalDate dau = LocalDate.of(n, thangDau, 1);
                String[] nhan = new String[3];
                for (int i = 0; i < 3; i++) {
                    nhan[i] = "Tháng " + (thangDau + i);
                }
                return new KhoangThoiGianBaoCao(loai, dau.atStartOfDay(), dau.plusMonths(3).atStartOfDay(), TRUC_THANG, nhan,
                        "Quý " + q + "/" + n + " (Tháng " + thangDau + " - Tháng " + (thangDau + 2) + ")");
            }
            case LOAI_NAM: {
                int n = nam(namStr);
                LocalDate dau = LocalDate.of(n, 1, 1);
                String[] nhan = new String[12];
                for (int i = 0; i < 12; i++) {
                    nhan[i] = "T" + (i + 1);
                }
                return new KhoangThoiGianBaoCao(loai, dau.atStartOfDay(), dau.plusYears(1).atStartOfDay(), TRUC_THANG, nhan,
                        "Năm " + n);
            }
            default:
                throw new IllegalArgumentException("Chế độ báo cáo không hợp lệ.");
        }
    }
}
