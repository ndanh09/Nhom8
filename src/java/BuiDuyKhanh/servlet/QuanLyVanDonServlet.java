package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import model.VanDon;
import model.VanDonLichSu;
import modeldao.VanDonDAO;
import util.AdminGuard;
import util.CsrfToken;

/**
 * QUẢN LÝ ĐƠN HÀNG VẬN CHUYỂN (Bùi Duy Khánh) - vai trò QUANLY.
 *
 *  GET  /quanlyvandon?loc=all|cholay|dabangiao|dangvc|dagiao|thatbai|huy&q=...&taodon=MÃ_ĐƠN&sua=MÃ_VD
 *       Danh sách vận đơn + đơn đang chờ tạo vận đơn + thống kê. taodon nạp thông tin đơn vào form tạo vận đơn,
 *       sua nạp vận đơn vào form để thêm / sửa mã vận và thông tin (kèm lịch sử cập nhật).
 *  POST action=add | update | trangthai | xoa   (có CSRF; xử lý xong chuyển hướng về danh sách)
 *
 * Mỗi đơn hàng có tối đa 1 vận đơn, mỗi vận đơn có mã riêng của hệ thống (mavandon) và mã do đơn vị vận chuyển cấp (magiaohang).
 */
@WebServlet(name = "QuanLyVanDonServlet", urlPatterns = {"/quanlyvandon"})
public class QuanLyVanDonServlet extends HttpServlet {

    private static final String FORM_LOI = "vdForm";
    private static final String FORM_LOI_DANG_SUA = "vdFormDangSua";

    private final VanDonDAO dao = new VanDonDAO();

    private static String nz(String s) {
        return s == null ? "" : s;
    }

    private static int toInt(String s, int macDinh) {
        try {
            return Integer.parseInt(nz(s).trim());
        } catch (NumberFormatException e) {
            return macDinh;
        }
    }

    private static String nguoiThaoTac(HttpServletRequest request) {
        HttpSession s = request.getSession(false);
        Object email = s == null ? null : s.getAttribute("email");
        return email == null ? "QUANLY" : String.valueOf(email);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
            return;
        }
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();

        String loc = nz(request.getParameter("loc"));
        if (!loc.matches("all|cholay|dabangiao|dangvc|dagiao|thatbai|huy")) {
            loc = "all";
        }
        String q = nz(request.getParameter("q")).trim();

        boolean coBang = dao.coBang();
        request.setAttribute("coBang", coBang);
        request.setAttribute("loc", loc);
        request.setAttribute("q", q);
        request.setAttribute("csrfToken", CsrfToken.getOrCreate(request));
        request.setAttribute("donViGoiY", VanDon.DON_VI_GOI_Y);

        if (coBang) {
            List<VanDon> tatCa = dao.getDanhSach();
            String maLoc = loc.equals("all") ? null : loc.toUpperCase(Locale.ROOT);
            String qThuong = q.toLowerCase(Locale.ROOT);
            List<VanDon> ds = new ArrayList<>();
            for (VanDon v : tatCa) {
                if (maLoc != null && !maLoc.equals(v.getTrangthai())) {
                    continue;
                }
                if (!qThuong.isEmpty() && !(nz(v.getMavandon()).toLowerCase(Locale.ROOT).contains(qThuong)
                        || nz(v.getMagiaohang()).toLowerCase(Locale.ROOT).contains(qThuong)
                        || String.valueOf(v.getMadonhang()).equals(qThuong.replace("#ord-", "").replace("ord-", ""))
                        || nz(v.getTennguoinhan()).toLowerCase(Locale.ROOT).contains(qThuong)
                        || nz(v.getSdtnguoinhan()).contains(qThuong)
                        || nz(v.getDonvivanchuyen()).toLowerCase(Locale.ROOT).contains(qThuong))) {
                    continue;
                }
                ds.add(v);
            }
            Map<String, Integer> tk = dao.thongKe();
            List<VanDon> choTao = dao.getDonChoTaoVanDon(0);

            request.setAttribute("dsVanDon", ds);
            request.setAttribute("tk", tk);
            request.setAttribute("dsChoTao", choTao);

            // Form: ưu tiên dữ liệu vừa nhập lỗi (giữ lại cho khỏi gõ lại), sau đó tới vận đơn đang sửa / đơn đang tạo
            Object formLoi = session.getAttribute(FORM_LOI);
            Object dangSuaLoi = session.getAttribute(FORM_LOI_DANG_SUA);
            session.removeAttribute(FORM_LOI);
            session.removeAttribute(FORM_LOI_DANG_SUA);
            VanDon vd = null;
            boolean dangSua = false;
            if (formLoi instanceof VanDon) {
                vd = (VanDon) formLoi;
                dangSua = Boolean.TRUE.equals(dangSuaLoi);
            } else if (request.getParameter("sua") != null) {
                vd = dao.layTheoMavd(toInt(request.getParameter("sua"), 0));
                dangSua = vd != null;
            } else if (request.getParameter("taodon") != null) {
                vd = dao.layDonDeTao(toInt(request.getParameter("taodon"), 0));
                if (vd != null) {
                    vd.setDonvivanchuyen(VanDon.DON_VI_GOI_Y[0]);
                    vd.setTrangthai(VanDon.CHO_LAY);
                } else {
                    request.setAttribute("canhBao", "Đơn #ORD-" + nz(request.getParameter("taodon"))
                            + " không còn ở danh sách chờ tạo vận đơn (đã có vận đơn, chưa xác nhận hoặc đã bị khóa).");
                }
            }
            if (vd != null) {
                request.setAttribute("vd", vd);
                request.setAttribute("dangSua", dangSua);
                if (dangSua && vd.getMavd() > 0) {
                    List<VanDonLichSu> ls = dao.layLichSu(vd.getMavd());
                    request.setAttribute("lichSu", ls);
                }
            }
        }
        request.getRequestDispatcher("/view/quanlyvandon.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
            return;
        }
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();

        String loc = nz(request.getParameter("loc"));
        String q = nz(request.getParameter("q"));
        String quayVe = request.getContextPath() + "/quanlyvandon?loc="
                + URLEncoder.encode(loc, StandardCharsets.UTF_8) + "&q=" + URLEncoder.encode(q, StandardCharsets.UTF_8);

        if (!CsrfToken.isValid(request)) {
            session.setAttribute("error", "Phiên làm việc không hợp lệ, vui lòng tải lại trang rồi thử lại.");
            response.sendRedirect(quayVe);
            return;
        }
        if (!dao.coBang()) {
            session.setAttribute("error", "Database chưa có bảng vận đơn. Hãy chạy migration_vandon.sql rồi thử lại.");
            response.sendRedirect(quayVe);
            return;
        }

        try {
            response.sendRedirect(xuLy(request, session, quayVe));
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("error", "Có lỗi xảy ra, vui lòng thử lại.");
            response.sendRedirect(quayVe);
        }
    }

    /** Đọc form vận đơn. Trả về thông báo lỗi định dạng (hoặc null). */
    private static String docForm(HttpServletRequest request, VanDon v) {
        v.setMavd(toInt(request.getParameter("mavd"), 0));
        v.setMadonhang(toInt(request.getParameter("madonhang"), 0));
        v.setDonvivanchuyen(request.getParameter("donvivanchuyen"));
        v.setMagiaohang(request.getParameter("magiaohang"));
        v.setTennguoinhan(request.getParameter("tennguoinhan"));
        v.setSdtnguoinhan(request.getParameter("sdtnguoinhan"));
        v.setDiachinhan(request.getParameter("diachinhan"));
        v.setGhichu(request.getParameter("ghichu"));
        v.setTrangthai(nz(request.getParameter("trangthai")).trim());

        String kl = nz(request.getParameter("khoiluong")).trim().replace(',', '.');
        if (!kl.isEmpty()) {
            try {
                v.setKhoiluong(Double.valueOf(kl));
            } catch (NumberFormatException e) {
                return "Khối lượng phải là số (kg).";
            }
        }
        String cod = nz(request.getParameter("tienthuho")).trim();
        if (!cod.isEmpty()) {
            try {
                v.setTienthuho(Integer.parseInt(cod));
            } catch (NumberFormatException e) {
                return "Tiền thu hộ (COD) phải là số nguyên.";
            }
        }
        String gui = nz(request.getParameter("ngaygui")).trim();
        if (!gui.isEmpty()) {
            try {
                v.setNgaygui(new SimpleDateFormat("yyyy-MM-dd'T'HH:mm").parse(gui));
            } catch (Exception e) {
                return "Ngày gửi hàng không hợp lệ.";
            }
        }
        String dk = nz(request.getParameter("ngaydukien")).trim();
        if (!dk.isEmpty()) {
            try {
                v.setNgaydukien(new SimpleDateFormat("yyyy-MM-dd").parse(dk));
            } catch (Exception e) {
                return "Ngày giao dự kiến không hợp lệ.";
            }
        }
        return null;
    }

    /** Xử lý 1 thao tác, ghi thông báo vào session, trả về địa chỉ chuyển hướng. */
    private String xuLy(HttpServletRequest request, HttpSession session, String quayVe) {
        String action = nz(request.getParameter("action"));
        String nguoi = nguoiThaoTac(request);

        switch (action) {
            case "add":
            case "update": {
                boolean them = "add".equals(action);
                VanDon v = new VanDon();
                String loi = docForm(request, v);
                if (loi == null) {
                    loi = v.kiemTraDuLieu();
                }
                if (loi == null && !them && v.getMavd() <= 0) {
                    loi = "Thiếu mã vận đơn cần sửa.";
                }
                if (loi == null) {
                    loi = them ? dao.them(v, nguoi) : dao.sua(v, nguoi);
                }
                if (loi != null) {
                    session.setAttribute("error", loi);
                    session.setAttribute(FORM_LOI, v);
                    session.setAttribute(FORM_LOI_DANG_SUA, !them);
                    return quayVe + (them ? "" : "&sua=" + v.getMavd()) + "#formVd";
                }
                session.setAttribute("success", (them ? "Đã tạo vận đơn " + v.getMavandon() + " cho đơn #ORD-" + v.getMadonhang()
                        : "Đã cập nhật vận đơn #" + v.getMavd()) + ".");
                return quayVe;
            }
            case "trangthai": {
                int mavd = toInt(request.getParameter("mavd"), 0);
                String loi = dao.doiTrangThai(mavd, nz(request.getParameter("trangthai")).trim(),
                        request.getParameter("ghichu"), nguoi);
                if (loi != null) {
                    session.setAttribute("error", loi);
                } else {
                    session.setAttribute("success", "Đã cập nhật trạng thái vận đơn #" + mavd + ".");
                }
                return quayVe;
            }
            case "xoa": {
                String loi = dao.xoa(toInt(request.getParameter("mavd"), 0));
                if (loi != null) {
                    session.setAttribute("error", loi);
                } else {
                    session.setAttribute("success", "Đã xóa vận đơn.");
                }
                return quayVe;
            }
            default:
                session.setAttribute("error", "Thao tác không hợp lệ.");
                return quayVe;
        }
    }
}
