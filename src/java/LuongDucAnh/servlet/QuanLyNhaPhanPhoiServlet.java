package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.ArrayList;
import java.util.regex.Pattern;
import model.KhoNhaPhanPhoi;
import model.NhaPhanPhoi;
import modeldao.NhaPhanPhoiDAO;
import util.AdminGuard;
import util.CsrfToken;

/**
 * LUỒNG QUẢN LÝ SẢN PHẨM (vai trò QUANLY, tab "Nhà phân phối" cạnh tab "Nhập hàng"):
 * quản lý NHÀ PHÂN PHỐI ÁO - các hãng Nike, Adidas, Puma...
 *
 *  - Danh sách + tìm kiếm + lọc theo trạng thái (Hợp tác / Tạm ngừng); thêm, sửa, tạm ngừng / hợp tác lại, xóa
 *    (chỉ xóa được khi chưa có dòng kho / phiếu nhập nào gắn với nhà phân phối đó)
 *  - Chi tiết 1 nhà phân phối (?ma=): thông tin liên hệ, thống kê nhập - tồn, các DÒNG KHO đang gắn với hãng,
 *    gán thêm dòng kho chưa có nhà phân phối / gỡ dòng kho khỏi hãng, lịch sử phiếu nhập
 *
 * LIÊN KẾT KHO HÀNG: khohang.manhaphanphoi (+ phieunhap.manhaphanphoi). Cột chữ khohang.nhacungcap vẫn được giữ
 * bằng tên nhà phân phối nên trang Quản lý kho hàng / Nhập hàng chạy như cũ. Gõ tên nhà cung cấp trùng tên nhà
 * phân phối ở trang Kho hàng sẽ tự liên kết (trigger trong migration_nhaphanphoi.sql).
 */
@WebServlet(name = "QuanLyNhaPhanPhoiServlet", urlPatterns = {"/quanlynhaphanphoi"})
public class QuanLyNhaPhanPhoiServlet extends HttpServlet {

    private static final Pattern EMAIL = Pattern.compile("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$");
    private static final Pattern SDT = Pattern.compile("^[0-9+().\\s-]{8,20}$");

    private final NhaPhanPhoiDAO dao = new NhaPhanPhoiDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
            return;
        }
        request.setCharacterEncoding("UTF-8");
        request.setAttribute("csrfToken", CsrfToken.getOrCreate(request));

        if (!dao.daCaiDat()) {
            request.setAttribute("chuaCaiDat", true);
            request.getRequestDispatcher("/view/quanlynhaphanphoi.jsp").forward(request, response);
            return;
        }

        // Số tồn của hãng lấy từ dòng kho -> đồng bộ kho theo Quản lý sản phẩm trước khi thống kê.
        new modeldao.quanlykhohangdao().dongBoTatCa();

        int ma = docSo(request.getParameter("ma"), 0);
        NhaPhanPhoi npp = ma > 0 ? dao.layTheoMa(ma) : null;

        if (ma > 0 && npp == null) {
            request.getSession().setAttribute("error", "Nhà phân phối không tồn tại!");
            response.sendRedirect(request.getContextPath() + "/quanlynhaphanphoi");
            return;
        }

        if (npp != null) {
            // ----- Chi tiết 1 nhà phân phối -----
            String kw = lam(request.getParameter("kw"));
            ArrayList<KhoNhaPhanPhoi> dsKho = dao.layDongKho(ma);
            request.setAttribute("npp", npp);
            request.setAttribute("dsKho", dsKho);
            request.setAttribute("dsChuaGan", dao.layDongKhoChuaGan(kw));
            request.setAttribute("dsPhieu", dao.layPhieuNhap(ma));
            request.setAttribute("kw", kw);
        } else {
            // ----- Danh sách -----
            String keyword = lam(request.getParameter("keyword"));
            String tt = lam(request.getParameter("tt"));
            if (!NhaPhanPhoi.HOP_TAC.equals(tt) && !NhaPhanPhoi.TAM_NGUNG.equals(tt)) {
                tt = "";
            }
            ArrayList<NhaPhanPhoi> tatCa = dao.layTatCa("", "");
            int hopTac = 0;
            int tamNgung = 0;
            int tongTon = 0;
            int dongKho = 0;
            int tonThap = 0;
            for (NhaPhanPhoi n : tatCa) {
                if (n.isHopTac()) {
                    hopTac++;
                } else {
                    tamNgung++;
                }
                tongTon += n.getTongTon();
                dongKho += n.getSoDongKho();
                tonThap += n.getSoDongTonThap();
            }
            request.setAttribute("dsNpp", keyword.isEmpty() && tt.isEmpty() ? tatCa : dao.layTatCa(keyword, tt));
            request.setAttribute("keyword", keyword);
            request.setAttribute("tt", tt);
            request.setAttribute("tkTong", tatCa.size());
            request.setAttribute("tkHopTac", hopTac);
            request.setAttribute("tkTamNgung", tamNgung);
            request.setAttribute("tkTongTon", tongTon);
            request.setAttribute("tkDongKho", dongKho);
            request.setAttribute("tkTonThap", tonThap);
        }
        request.getRequestDispatcher("/view/quanlynhaphanphoi.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
            return;
        }
        request.setCharacterEncoding("UTF-8");
        if (!CsrfToken.isValid(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Yêu cầu không hợp lệ.");
            return;
        }
        HttpSession session = request.getSession();
        String action = request.getParameter("action");
        int ma = docSo(request.getParameter("ma"), 0);
        String goc = request.getContextPath() + "/quanlynhaphanphoi";
        String quayVe = goc;

        try {
            if (action == null) {
                session.setAttribute("error", "Yêu cầu không hợp lệ!");
            } else if ("them".equals(action)) {
                NhaPhanPhoi n = docForm(request, session, 0);
                if (n != null) {
                    int moi = dao.them(n);
                    if (moi > 0) {
                        session.setAttribute("success", "Đã thêm nhà phân phối \"" + n.getTennhaphanphoi() + "\".");
                        quayVe = goc + "?ma=" + moi;   // sang trang chi tiết để gán dòng kho ngay
                    } else {
                        session.setAttribute("error", "Thêm thất bại, vui lòng thử lại.");
                    }
                }
            } else {
                NhaPhanPhoi hienTai = ma > 0 ? dao.layTheoMa(ma) : null;
                if (hienTai == null) {
                    session.setAttribute("error", "Nhà phân phối không tồn tại!");
                } else {
                    quayVe = goc + "?ma=" + ma;   // các thao tác dưới đây đều làm ở trang chi tiết (trừ bật/tắt/xóa ở danh sách)
                    switch (action) {
                        case "sua":
                            xuLySua(request, session, hienTai);
                            break;
                        case "trangthai":
                            xuLyTrangThai(request, session, hienTai);
                            if (request.getParameter("tuChiTiet") == null) {
                                quayVe = goc;
                            }
                            break;
                        case "xoa":
                            if (dao.xoa(ma)) {
                                session.setAttribute("success", "Đã xóa nhà phân phối \"" + hienTai.getTennhaphanphoi() + "\".");
                            } else {
                                session.setAttribute("error", "Không xóa được: nhà phân phối đang có dòng kho / phiếu nhập gắn với hãng "
                                        + "nên cần giữ lại để không mất lịch sử. Hãy chuyển sang \"Tạm ngừng\" thay vì xóa.");
                            }
                            quayVe = goc;
                            break;
                        case "gan":
                            xuLyGan(request, session, hienTai);
                            break;
                        case "go":
                            xuLyGo(request, session, hienTai);
                            break;
                        default:
                            session.setAttribute("error", "Thao tác không hợp lệ!");
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("error", "Có lỗi xảy ra, vui lòng thử lại.");
        }
        response.sendRedirect(quayVe);
    }

    // ------------------------------------------------------------------
    // Xử lý từng thao tác
    // ------------------------------------------------------------------
    private void xuLySua(HttpServletRequest request, HttpSession session, NhaPhanPhoi hienTai) {
        NhaPhanPhoi n = docForm(request, session, hienTai.getManhaphanphoi());
        if (n == null) {
            return;
        }
        n.setManhaphanphoi(hienTai.getManhaphanphoi());
        if (dao.sua(n)) {
            session.setAttribute("success", "Đã cập nhật nhà phân phối \"" + n.getTennhaphanphoi() + "\".");
        } else {
            session.setAttribute("error", "Cập nhật thất bại, vui lòng thử lại.");
        }
    }

    private void xuLyTrangThai(HttpServletRequest request, HttpSession session, NhaPhanPhoi hienTai) {
        String tt = lam(request.getParameter("tt"));
        if (!NhaPhanPhoi.HOP_TAC.equals(tt) && !NhaPhanPhoi.TAM_NGUNG.equals(tt)) {
            session.setAttribute("error", "Trạng thái không hợp lệ!");
            return;
        }
        if (dao.datTrangThai(hienTai.getManhaphanphoi(), tt)) {
            session.setAttribute("success", "\"" + hienTai.getTennhaphanphoi() + "\" đã chuyển sang trạng thái " + tt + ".");
        } else {
            session.setAttribute("error", "Đổi trạng thái thất bại, vui lòng thử lại.");
        }
    }

    private void xuLyGan(HttpServletRequest request, HttpSession session, NhaPhanPhoi npp) {
        int[] ids = docDanhSachSo(request.getParameterValues("ids"));
        if (ids.length == 0) {
            session.setAttribute("error", "Vui lòng chọn ít nhất 1 dòng kho để gán!");
            return;
        }
        int dem = dao.ganDongKho(npp.getManhaphanphoi(), npp.getTennhaphanphoi(), ids);
        if (dem > 0) {
            session.setAttribute("success", "Đã gán " + dem + " dòng kho cho \"" + npp.getTennhaphanphoi() + "\".");
        } else {
            session.setAttribute("error", "Không gán được: các dòng đã chọn có thể đã thuộc nhà phân phối khác.");
        }
    }

    private void xuLyGo(HttpServletRequest request, HttpSession session, NhaPhanPhoi npp) {
        int[] ids = docDanhSachSo(request.getParameterValues("ids"));
        if (ids.length == 0) {
            session.setAttribute("error", "Vui lòng chọn ít nhất 1 dòng kho để gỡ!");
            return;
        }
        int dem = dao.goDongKho(npp.getManhaphanphoi(), npp.getTennhaphanphoi(), ids);
        if (dem > 0) {
            session.setAttribute("success", "Đã gỡ " + dem + " dòng kho khỏi \"" + npp.getTennhaphanphoi() + "\".");
        } else {
            session.setAttribute("error", "Không gỡ được dòng kho nào.");
        }
    }

    // ------------------------------------------------------------------
    // Đọc + kiểm tra form (trả null và đặt thông báo lỗi nếu không hợp lệ)
    // ------------------------------------------------------------------
    private NhaPhanPhoi docForm(HttpServletRequest request, HttpSession session, int boQuaMa) {
        String ten = lam(request.getParameter("tennhaphanphoi"));
        String hang = lam(request.getParameter("thuonghieu"));
        String quocGia = lam(request.getParameter("quocgia"));
        String lienHe = lam(request.getParameter("nguoilienhe"));
        String sdt = lam(request.getParameter("sodienthoai"));
        String email = lam(request.getParameter("email"));
        String diaChi = lam(request.getParameter("diachi"));
        String web = lam(request.getParameter("website"));
        String ghiChu = lam(request.getParameter("ghichu"));
        String tt = lam(request.getParameter("trangthai"));

        String loi = null;
        if (ten.isEmpty()) {
            loi = "Vui lòng nhập tên nhà phân phối!";
        } else if (ten.length() > NhaPhanPhoiDAO.DO_DAI_TEN) {
            loi = "Tên nhà phân phối tối đa 100 ký tự!";
        } else if (hang.isEmpty()) {
            loi = "Vui lòng nhập thương hiệu (hãng áo), ví dụ Nike, Adidas, Puma!";
        } else if (hang.length() > 100) {
            loi = "Thương hiệu tối đa 100 ký tự!";
        } else if (quocGia.length() > 100) {
            loi = "Quốc gia tối đa 100 ký tự!";
        } else if (lienHe.length() > 100) {
            loi = "Tên người liên hệ tối đa 100 ký tự!";
        } else if (!sdt.isEmpty() && !SDT.matcher(sdt).matches()) {
            loi = "Số điện thoại không hợp lệ (8-20 ký tự, chỉ gồm số và + ( ) - .)!";
        } else if (!email.isEmpty() && (email.length() > 100 || !EMAIL.matcher(email).matches())) {
            loi = "Email không hợp lệ!";
        } else if (diaChi.length() > 255) {
            loi = "Địa chỉ tối đa 255 ký tự!";
        } else if (ghiChu.length() > 500) {
            loi = "Ghi chú tối đa 500 ký tự!";
        }

        if (loi == null && !web.isEmpty()) {
            String thuong = web.toLowerCase();
            if (!thuong.startsWith("http://") && !thuong.startsWith("https://")) {
                web = "https://" + web;
            }
            if (web.length() > 150 || web.matches(".*\\s.*")) {
                loi = "Website không hợp lệ (tối đa 150 ký tự, không có khoảng trắng)!";
            }
        }
        if (loi == null && dao.tenDaTonTai(ten, boQuaMa)) {
            loi = "Đã có nhà phân phối tên \"" + ten + "\" rồi!";
        }
        if (loi != null) {
            session.setAttribute("error", loi);
            return null;
        }

        NhaPhanPhoi n = new NhaPhanPhoi();
        n.setTennhaphanphoi(ten);
        n.setThuonghieu(hang);
        n.setQuocgia(rongThanhNull(quocGia));
        n.setNguoilienhe(rongThanhNull(lienHe));
        n.setSodienthoai(rongThanhNull(sdt));
        n.setEmail(rongThanhNull(email));
        n.setDiachi(rongThanhNull(diaChi));
        n.setWebsite(rongThanhNull(web));
        n.setGhichu(rongThanhNull(ghiChu));
        n.setTrangthai(NhaPhanPhoi.TAM_NGUNG.equals(tt) ? NhaPhanPhoi.TAM_NGUNG : NhaPhanPhoi.HOP_TAC);
        return n;
    }

    private static String lam(String s) {
        return s == null ? "" : s.trim();
    }

    private static String rongThanhNull(String s) {
        return s == null || s.isEmpty() ? null : s;
    }

    private static int docSo(String s, int macDinh) {
        try {
            return Integer.parseInt(s == null ? "" : s.trim());
        } catch (NumberFormatException e) {
            return macDinh;
        }
    }

    private static int[] docDanhSachSo(String[] ds) {
        if (ds == null) {
            return new int[0];
        }
        int[] kq = new int[ds.length];
        int n = 0;
        for (String s : ds) {
            int v = docSo(s, -1);
            if (v > 0) {
                kq[n++] = v;
            }
        }
        return java.util.Arrays.copyOf(kq, n);
    }
}
