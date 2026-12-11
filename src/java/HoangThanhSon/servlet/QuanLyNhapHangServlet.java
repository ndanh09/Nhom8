package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.text.NumberFormat;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import model.PhieuNhap;
import model.PhieuNhapChiTiet;
import model.SanPhamNhap;
import modeldao.NhaPhanPhoiDAO;
import modeldao.PhieuNhapDAO;
import util.AdminGuard;

/**
 * Quản lý nhập hàng (/quanlynhaphang) - nằm trong luồng Quản lý sản phẩm: vai trò QUANLY vào từ tab "Nhập hàng"
 * của trang Quản lý sản phẩm; vai trò ADMIN vào từ tab "Nhập hàng" ở trang Quản lý phụ kiện. Khách hàng và các vai
 * trò khác (vận chuyển) không thấy gì: gõ thẳng địa chỉ sẽ bị chuyển về trang đăng nhập / trang chủ
 * của vai trò đó (giống /quanlyphukien).
 *
 * GET : form lập phiếu + danh sách phiếu + thẻ thống kê (lọc: q = từ khóa, tt = ht | huy, tu / den = khoảng ngày nhập).
 * POST: action = create (lập phiếu nhập, cộng kho) | cancel (hủy phiếu, trừ lại kho).
 *
 * Mỗi dòng phiếu ghi rõ SIZE (lấy từ DB theo mã dòng sản phẩm) và MÔ TẢ của sản phẩm (bắt buộc nhập).
 */
@WebServlet(name = "QuanLyNhapHangServlet", urlPatterns = {"/quanlynhaphang"})
public class QuanLyNhapHangServlet extends HttpServlet {

    private static final int SO_LUONG_TOI_DA = 1_000_000;
    private static final int GIA_TOI_DA = 1_000_000_000;
    private static final int SO_DONG_TOI_DA = 50;
    private static final List<String> KICH_CO_HOP_LE = java.util.Arrays.asList("S", "M", "L", "XL", "XXL", "XXXL", "FREE");

    private final PhieuNhapDAO dao = new PhieuNhapDAO();

    /** Dữ liệu form người dùng vừa gửi, giữ nguyên dạng chuỗi để điền lại form khi có lỗi (khỏi gõ lại cả phiếu). */
    private static class FormLai {

        String nhacungcap = "";
        String ngaynhap = "";
        String ghichu = "";
        final List<String[]> dong = new ArrayList<>();   // mỗi phần tử: {magoc, tensanpham, kichco, mota, soluong, gianhap}
    }

    // ------------------------------------------------------------ đọc dữ liệu form

    private static String lam(String s) {
        return s == null ? "" : s.trim();
    }

    private static String maPhieuHienThi(int ma) {
        return String.format("PN%04d", ma);
    }

    private static String tien(long v) {
        return NumberFormat.getIntegerInstance(Locale.forLanguageTag("vi-VN")).format(v) + " đ";
    }

    /** Ngày dùng để lọc: sai định dạng thì bỏ qua bộ lọc đó. */
    private static String ngayLoc(String s) {
        String v = lam(s);
        if (v.isEmpty()) {
            return "";
        }
        try {
            return LocalDate.parse(v).toString();
        } catch (DateTimeParseException e) {
            return "";
        }
    }

    private static String get(String[] arr, int i) {
        return (arr != null && i < arr.length && arr[i] != null) ? arr[i] : "";
    }

    private static String chiLaySo(String s) {
        return s == null ? "" : s.replaceAll("\\D", "");
    }

    // ------------------------------------------------------------ JSON cho trang (tự escape, an toàn khi nhúng trong <script>)

    private static String json(String s) {
        StringBuilder b = new StringBuilder("\"");
        if (s != null) {
            for (int i = 0; i < s.length(); i++) {
                char c = s.charAt(i);
                switch (c) {
                    case '"':
                        b.append("\\\"");
                        break;
                    case '\\':
                        b.append("\\\\");
                        break;
                    case '\n':
                        b.append("\\n");
                        break;
                    case '\r':
                        b.append("\\r");
                        break;
                    case '\t':
                        b.append("\\t");
                        break;
                    case '<':
                        b.append("\\u003c");
                        break;
                    case '>':
                        b.append("\\u003e");
                        break;
                    case '&':
                        b.append("\\u0026");
                        break;
                    case '\u2028':
                        b.append("\\u2028");
                        break;
                    case '\u2029':
                        b.append("\\u2029");
                        break;
                    default:
                        if (c < 0x20) {
                            b.append(String.format("\\u%04x", (int) c));
                        } else {
                            b.append(c);
                        }
                }
            }
        }
        return b.append('"').toString();
    }

    private static String sanPhamJson(List<SanPhamNhap> ds) {
        StringBuilder b = new StringBuilder("[");
        for (int i = 0; i < ds.size(); i++) {
            SanPhamNhap s = ds.get(i);
            if (i > 0) {
                b.append(',');
            }
            b.append("{\"ma\":").append(json(s.getMasanpham()))
                    .append(",\"goc\":").append(json(s.getMagoc()))
                    .append(",\"ten\":").append(json(s.getTensanpham()))
                    .append(",\"size\":").append(json(s.getKichco()))
                    .append(",\"dm\":").append(json(s.getDanhmuc()))
                    .append(",\"ton\":").append(s.getTonKho())
                    .append(",\"mota\":").append(json(s.getMotaGoiY()))
                    .append(",\"cho\":").append(s.getChuaPhieu())
                    .append(",\"gia\":").append(s.getGianhapGoiY())
                    .append('}');
        }
        return b.append(']').toString();
    }

    private static String formJson(FormLai f) {
        StringBuilder b = new StringBuilder("{\"nhacungcap\":").append(json(f.nhacungcap))
                .append(",\"ngaynhap\":").append(json(f.ngaynhap))
                .append(",\"ghichu\":").append(json(f.ghichu))
                .append(",\"dong\":[");
        for (int i = 0; i < f.dong.size(); i++) {
            String[] d = f.dong.get(i);
            if (i > 0) {
                b.append(',');
            }
            b.append("{\"goc\":").append(json(d[0]))
                    .append(",\"ten\":").append(json(d[1]))
                    .append(",\"size\":").append(json(d[2]))
                    .append(",\"mota\":").append(json(d[3]))
                    .append(",\"soluong\":").append(json(d[4]))
                    .append(",\"gianhap\":").append(json(d[5]))
                    .append('}');
        }
        return b.append("]}").toString();
    }

    // ------------------------------------------------------------ GET

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
            return;
        }
        hienTrang(request, response, null, null);
    }

    /**
     * Nạp dữ liệu và hiển thị trang. Khi lập phiếu bị lỗi, gọi lại với formLai + loiForm để hiện lỗi ngay
     * trên form và điền lại những gì người dùng đã nhập.
     */
    private void hienTrang(HttpServletRequest request, HttpServletResponse response, FormLai formLai, String loiForm)
            throws ServletException, IOException {
        String q = lam(request.getParameter("q"));
        String tt = lam(request.getParameter("tt"));
        if (!"ht".equals(tt) && !"huy".equals(tt)) {
            tt = "";
        }
        String tu = ngayLoc(request.getParameter("tu"));
        String den = ngayLoc(request.getParameter("den"));

        request.setAttribute("dsphieunhap", dao.layDanhSach(q, tt, tu, den));
        request.setAttribute("thongke", dao.thongKe());
        List<SanPhamNhap> dsSp = dao.laySanPhamDeNhap();
        request.setAttribute("sanPhamJson", sanPhamJson(dsSp));
        // Gợi ý mã sản phẩm khi gõ: mã đã có ở Quản lý sản phẩm + mã đã từng ghi trên phiếu (kèm tên để tự điền).
        java.util.Map<String, String> goiYMa = new java.util.LinkedHashMap<>();
        for (SanPhamNhap sp : dsSp) {
            goiYMa.putIfAbsent(sp.getMagoc(), sp.getTensanpham());
        }
        for (Object[] o : dao.layMaTuPhieu()) {
            goiYMa.putIfAbsent((String) o[0], (String) o[1]);
        }
        StringBuilder mj = new StringBuilder("[");
        for (java.util.Map.Entry<String, String> e : goiYMa.entrySet()) {
            if (mj.length() > 1) {
                mj.append(',');
            }
            mj.append("{\"goc\":").append(json(e.getKey())).append(",\"ten\":").append(json(e.getValue())).append('}');
        }
        request.setAttribute("maGoiYJson", mj.append(']').toString());
        // Gợi ý nhà cung cấp = nhà cung cấp đã dùng + các nhà phân phối đang hợp tác (Quản lý sản phẩm > Nhà phân phối).
        // Chọn đúng tên nhà phân phối thì phiếu nhập tự liên kết về hãng đó (trigger trong migration_nhaphanphoi.sql).
        List<String> dsNcc = new ArrayList<>(dao.layNhaCungCap());
        Set<String> daCo = new HashSet<>();
        for (String t : dsNcc) {
            daCo.add(t.trim().toLowerCase(Locale.ROOT));
        }
        for (String t : new NhaPhanPhoiDAO().layTenHopTac()) {
            if (daCo.add(t.trim().toLowerCase(Locale.ROOT))) {
                dsNcc.add(t);
            }
        }
        java.util.Collections.sort(dsNcc, String.CASE_INSENSITIVE_ORDER);
        request.setAttribute("dsNhaCungCap", dsNcc);
        // Danh sách nhà phân phối đang hợp tác: form nhập hàng chọn từ đây để phiếu + dòng kho liên kết đúng hãng.
        request.setAttribute("dsNhaPhanPhoi", new NhaPhanPhoiDAO().layTenHopTac());
        request.setAttribute("toiDaPhieu", PhieuNhapDAO.TOI_DA_PHIEU_HIEN);
        request.setAttribute("homnay", LocalDate.now().toString());
        request.setAttribute("fq", q);
        request.setAttribute("ftt", tt);
        request.setAttribute("ftu", tu);
        request.setAttribute("fden", den);
        if (formLai != null) {
            request.setAttribute("formLaiJson", formJson(formLai));
            request.setAttribute("loiForm", loiForm);
        }
        request.setAttribute("nhapHangDaTai", Boolean.TRUE);   // để JSP biết trang được mở qua servlet
        request.getRequestDispatcher("/view/quanlynhaphang.jsp").forward(request, response);
    }

    // ------------------------------------------------------------ POST

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
            return;
        }
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        String action = lam(request.getParameter("action"));

        if ("create".equals(action)) {
            lapPhieu(request, response, session);
            return;
        }
        try {
            if ("cancel".equals(action)) {
                huyPhieu(request, session);
            } else {
                session.setAttribute("error", "Thao tác không hợp lệ!");
            }
        } catch (IllegalArgumentException e) {
            session.setAttribute("error", e.getMessage());
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("error", "Có lỗi xảy ra, vui lòng thử lại.");
        }
        response.sendRedirect(request.getContextPath() + "/quanlynhaphang");
    }

    private FormLai docForm(HttpServletRequest request) {
        FormLai f = new FormLai();
        f.nhacungcap = lam(request.getParameter("nhacungcap"));
        f.ngaynhap = lam(request.getParameter("ngaynhap"));
        f.ghichu = lam(request.getParameter("ghichu"));
        String[] goc = request.getParameterValues("magoc");
        String[] ten = request.getParameterValues("tensanpham");
        String[] size = request.getParameterValues("kichco");
        String[] mota = request.getParameterValues("mota");
        String[] sl = request.getParameterValues("soluong");
        String[] gia = request.getParameterValues("gianhap");
        int n = 0;
        for (String[] a : new String[][]{goc, ten, size, mota, sl, gia}) {
            n = Math.max(n, a == null ? 0 : a.length);
        }
        for (int i = 0; i < n && i < 200; i++) {
            f.dong.add(new String[]{lam(get(goc, i)), lam(get(ten, i)), lam(get(size, i)), lam(get(mota, i)),
                lam(get(sl, i)), lam(get(gia, i))});
        }
        return f;
    }

    private void lapPhieu(HttpServletRequest request, HttpServletResponse response, HttpSession session)
            throws ServletException, IOException {
        FormLai form = docForm(request);
        try {
            PhieuNhap phieu = new PhieuNhap();
            List<PhieuNhapChiTiet> dong = kiemTraForm(form, phieu, (String) session.getAttribute("email"));
            int ma = dao.taoPhieu(phieu, dong);
            int congThem = 0;
            for (PhieuNhapChiTiet d : dong) {
                congThem += d.getSoluongcong();
            }
            session.setAttribute("success", "Đã lập phiếu nhập " + maPhieuHienThi(ma) + ": " + dong.size()
                    + " dòng, " + phieu.getTongsoluong() + " sản phẩm, tổng " + tien(phieu.getTongtien())
                    + (congThem > 0
                            ? ". Tồn kho và sản phẩm được cộng thêm " + congThem + " (phần còn lại là số đã có sẵn, chỉ ghi nhận vào phiếu)."
                            : ". Phiếu ghi nhận số lượng đã có ở Quản lý sản phẩm, tồn kho giữ nguyên."));
            response.sendRedirect(request.getContextPath() + "/quanlynhaphang");
        } catch (IllegalArgumentException e) {
            hienTrang(request, response, form, e.getMessage());
        } catch (Exception e) {
            e.printStackTrace();
            hienTrang(request, response, form, "Có lỗi xảy ra khi lưu phiếu nhập, vui lòng thử lại.");
        }
    }

    /**
     * Kiểm tra dữ liệu form, điền thông tin chung vào phieu và trả về các dòng hợp lệ.
     *
     * @throws IllegalArgumentException message là câu báo lỗi hiện cho người dùng
     */
    private List<PhieuNhapChiTiet> kiemTraForm(FormLai f, PhieuNhap phieu, String emailNguoiLap) {
        if (f.nhacungcap.isEmpty()) {
            throw new IllegalArgumentException("Vui lòng nhập nhà cung cấp!");
        }
        if (f.nhacungcap.length() > 100) {
            throw new IllegalArgumentException("Nhà cung cấp tối đa 100 ký tự!");
        }
        if (f.ghichu.length() > 500) {
            throw new IllegalArgumentException("Ghi chú tối đa 500 ký tự!");
        }
        LocalDate ngay;
        if (f.ngaynhap.isEmpty()) {
            ngay = LocalDate.now();
        } else {
            try {
                ngay = LocalDate.parse(f.ngaynhap);
            } catch (DateTimeParseException e) {
                throw new IllegalArgumentException("Ngày nhập không hợp lệ!");
            }
        }
        if (ngay.isAfter(LocalDate.now())) {
            throw new IllegalArgumentException("Ngày nhập không được ở tương lai!");
        }
        if (ngay.getYear() < 2000) {
            throw new IllegalArgumentException("Ngày nhập không hợp lệ!");
        }

        List<PhieuNhapChiTiet> ds = new ArrayList<>();
        Set<String> daCo = new HashSet<>();
        java.util.Map<String, String> tenTheoMa = new java.util.HashMap<>();
        int tongSoLuong = 0;
        long tongTien = 0;
        for (int i = 0; i < f.dong.size(); i++) {
            String[] d = f.dong.get(i);
            if (d[0].isEmpty() && d[1].isEmpty() && d[2].isEmpty() && d[3].isEmpty() && d[4].isEmpty() && d[5].isEmpty()) {
                continue;   // dòng trống người dùng chưa điền: bỏ qua
            }
            String stt = "Dòng " + (i + 1) + ": ";
            if (d[0].isEmpty()) {
                throw new IllegalArgumentException(stt + "chưa nhập mã sản phẩm!");
            }
            if (!d[0].matches("[A-Za-z0-9._-]{1,40}")) {
                throw new IllegalArgumentException(stt + "mã sản phẩm chỉ gồm chữ, số, dấu chấm, gạch dưới hoặc gạch ngang (tối đa 40 ký tự, không có dấu cách)!");
            }
            if (d[1].isEmpty()) {
                throw new IllegalArgumentException(stt + "chưa nhập tên sản phẩm!");
            }
            if (d[1].length() > 200) {
                throw new IllegalArgumentException(stt + "tên sản phẩm tối đa 200 ký tự!");
            }
            if (!KICH_CO_HOP_LE.contains(d[2])) {
                throw new IllegalArgumentException(stt + "chưa chọn size hợp lệ!");
            }
            String khoa = d[0].toLowerCase(Locale.ROOT) + "|" + d[2];
            if (!daCo.add(khoa)) {
                throw new IllegalArgumentException(stt + "sản phẩm \"" + d[0] + "\" size " + d[2]
                        + " bị nhập 2 dòng trong cùng 1 phiếu, hãy gộp thành 1 dòng!");
            }
            String tenTruoc = tenTheoMa.putIfAbsent(d[0].toLowerCase(Locale.ROOT), d[1]);
            if (tenTruoc != null && !tenTruoc.equalsIgnoreCase(d[1])) {
                throw new IllegalArgumentException(stt + "mã \"" + d[0] + "\" đang ghi 2 tên khác nhau trong phiếu (\""
                        + tenTruoc + "\" và \"" + d[1] + "\")!");
            }
            if (d[3].isEmpty()) {
                throw new IllegalArgumentException(stt + "vui lòng ghi mô tả của sản phẩm trên phiếu "
                        + "(chất liệu, phiên bản, màu sắc...)!");
            }
            if (d[3].length() > 500) {
                throw new IllegalArgumentException(stt + "mô tả tối đa 500 ký tự!");
            }
            String so = chiLaySo(d[4]);
            if (so.isEmpty() || so.length() > 7 || Integer.parseInt(so) <= 0) {
                throw new IllegalArgumentException(stt + "số lượng phải là số nguyên lớn hơn 0!");
            }
            int soLuong = Integer.parseInt(so);
            if (soLuong > SO_LUONG_TOI_DA) {
                throw new IllegalArgumentException(stt + "số lượng tối đa " + SO_LUONG_TOI_DA + " mỗi dòng!");
            }
            String g = chiLaySo(d[5]);
            if (g.isEmpty() || g.length() > 10 || Long.parseLong(g) <= 0) {
                throw new IllegalArgumentException(stt + "giá nhập phải lớn hơn 0!");
            }
            long gia = Long.parseLong(g);
            if (gia > GIA_TOI_DA) {
                throw new IllegalArgumentException(stt + "giá nhập quá lớn!");
            }
            PhieuNhapChiTiet ct = new PhieuNhapChiTiet();
            ct.setMagoc(d[0]);
            ct.setTensanpham(d[1]);
            ct.setKichco(d[2]);
            ct.setMota(d[3]);
            ct.setSoluong(soLuong);
            ct.setGianhap((int) gia);
            ds.add(ct);
            tongSoLuong += soLuong;
            tongTien += ct.getThanhtien();
        }
        if (ds.isEmpty()) {
            throw new IllegalArgumentException("Vui lòng thêm ít nhất 1 sản phẩm vào phiếu nhập!");
        }
        if (ds.size() > SO_DONG_TOI_DA) {
            throw new IllegalArgumentException("Mỗi phiếu tối đa " + SO_DONG_TOI_DA + " dòng, hãy tách thành 2 phiếu!");
        }
        phieu.setNhacungcap(f.nhacungcap);
        phieu.setNgaynhap(ngay.toString());
        phieu.setNguoinhap(emailNguoiLap == null ? "" : emailNguoiLap);
        phieu.setGhichu(f.ghichu);
        phieu.setTongsoluong(tongSoLuong);
        phieu.setTongtien(tongTien);
        return ds;
    }

    private void huyPhieu(HttpServletRequest request, HttpSession session) throws Exception {
        String so = chiLaySo(request.getParameter("maphieunhap"));
        if (so.isEmpty() || so.length() > 9) {
            throw new IllegalArgumentException("Mã phiếu nhập không hợp lệ!");
        }
        int ma = Integer.parseInt(so);
        String lyDo = lam(request.getParameter("lydo"));
        if (lyDo.length() > 255) {
            throw new IllegalArgumentException("Lý do hủy tối đa 255 ký tự!");
        }
        if (lyDo.isEmpty()) {
            lyDo = "Không ghi lý do";
        }
        dao.huyPhieu(ma, lyDo);
        session.setAttribute("success", "Đã hủy phiếu nhập " + maPhieuHienThi(ma)
                + " và trừ lại số lượng đã nhập khỏi tồn kho.");
    }

    @Override
    public String getServletInfo() {
        return "Quản lý nhập hàng";
    }
}
