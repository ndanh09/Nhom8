package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import model.BaoCaoDanhGia;
import modeldao.BaoCaoDanhGiaDAO;
import modeldao.BaoCaoDanhGiaDAO.KetQuaXuLy;
import modeldao.TaiKhoanViPhamDAO;
import util.AdminGuard;
import util.BaoCaoSchema;
import util.ThongBaoEmail;

/**
 * LUỒNG ADMIN (chỉ vai trò ADMIN) - quản lý báo cáo đánh giá không phù hợp.
 *
 *  GET  /quanlybaocaodanhgia                       : danh sách + thống kê + tìm kiếm / lọc trạng thái / lọc lý do / phân trang
 *  GET  /quanlybaocaodanhgia?action=chitiet&id=... : chi tiết báo cáo + đánh giá + tài khoản người viết + lịch sử vi phạm
 *  POST /quanlybaocaodanhgia action=xacnhan        : XÁC NHẬN VI PHẠM  (cảnh cáo +1, đánh giá hiện đỏ, đủ 3 lần thì khóa)
 *  POST /quanlybaocaodanhgia action=tuchoi         : TỪ CHỐI báo cáo
 *
 * Quyền ADMIN được kiểm tra ở phía server cho MỌI request (GET lẫn POST); POST có CSRF token.
 * Không có thao tác nào xóa đánh giá, đơn hàng hay tài khoản.
 */
@WebServlet(name = "QuanLyBaoCaoDanhGiaServlet", urlPatterns = {"/quanlybaocaodanhgia"})
public class QuanLyBaoCaoDanhGiaServlet extends HttpServlet {

    private static final int KICH_THUOC_TRANG = BaoCaoDanhGiaDAO.KICH_THUOC_TRANG;

    private final BaoCaoDanhGiaDAO dao = new BaoCaoDanhGiaDAO();
    private final TaiKhoanViPhamDAO taiKhoanDao = new TaiKhoanViPhamDAO();

    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }

    private static String enc(String s) {
        return URLEncoder.encode(s == null ? "" : s, StandardCharsets.UTF_8);
    }

    private static int soTrang(String s) {
        try {
            return Math.max(1, Integer.parseInt(trim(s)));
        } catch (NumberFormatException e) {
            return 1;
        }
    }

    /** "cho" | "vipham" | "tuchoi" | "" (tất cả). */
    private static String chuanHoaTrangThai(String s) {
        s = trim(s);
        return BaoCaoDanhGiaDAO.trangThaiTuMa(s) != null ? s : "";
    }

    /** Mã lý do hợp lệ hoặc "". */
    private static String chuanHoaLyDo(String s) {
        s = trim(s);
        return BaoCaoDanhGiaDAO.LY_DO.containsKey(s) ? s : "";
    }

    /** "uutien" (mặc định: chờ xử lý trước) | "moi" | "cu". */
    private static String chuanHoaSapXep(String s) {
        s = trim(s);
        return ("moi".equals(s) || "cu".equals(s)) ? s : "uutien";
    }

    private static String queryLoc(String q, String tt, String lydo, String sapxep) {
        return "q=" + enc(q) + "&tt=" + tt + "&lydo=" + lydo + "&sapxep=" + sapxep;
    }

    private static String quayLaiHopLe(HttpServletRequest request) {
        String quayLai = trim(request.getParameter("quaylai"));
        return quayLai.matches("[A-Za-z0-9%&=._~+-]*") ? quayLai : "";
    }

    // =====================================================================
    // GET
    // =====================================================================
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdmin(request, response)) {
            return;
        }
        request.setCharacterEncoding("UTF-8");
        request.setAttribute("csrfToken", util.CsrfToken.getOrCreate(request));
        request.setAttribute("chuaCaiDat", !BaoCaoSchema.daCaiDat());
        request.setAttribute("lyDoBaoCao", BaoCaoDanhGiaDAO.LY_DO);
        request.setAttribute("toiDaCanhCao", BaoCaoDanhGiaDAO.TOI_DA_CANH_CAO);

        if ("chitiet".equals(trim(request.getParameter("action")))) {
            hienChiTiet(request, response);
            return;
        }

        String q = trim(request.getParameter("q"));
        String tt = chuanHoaTrangThai(request.getParameter("tt"));
        String lydo = chuanHoaLyDo(request.getParameter("lydo"));
        String sapxep = chuanHoaSapXep(request.getParameter("sapxep"));
        int trang = soTrang(request.getParameter("trang"));

        BaoCaoDanhGiaDAO.BoLoc loc = new BaoCaoDanhGiaDAO.BoLoc()
                .setTuKhoa(q)
                .setTrangThai(BaoCaoDanhGiaDAO.trangThaiTuMa(tt))
                .setLyDo(lydo.isEmpty() ? null : BaoCaoDanhGiaDAO.LY_DO.get(lydo))
                .setSapXep(sapxep);

        // Phân trang trên TẬP KẾT QUẢ ĐÃ LỌC
        int tongKetQua = dao.dem(loc);
        int tongTrang = Math.max(1, (int) Math.ceil(tongKetQua / (double) KICH_THUOC_TRANG));
        if (trang > tongTrang) {
            trang = tongTrang;
        }

        int[] tk = dao.thongKe();
        request.setAttribute("dsBaoCao", dao.timKiem(loc, trang, KICH_THUOC_TRANG));
        request.setAttribute("tkTong", tk[0]);
        request.setAttribute("tkCho", tk[1]);
        request.setAttribute("tkViPham", tk[2]);
        request.setAttribute("tkTuChoi", tk[3]);
        request.setAttribute("tongKetQua", tongKetQua);
        request.setAttribute("trang", trang);
        request.setAttribute("tongTrang", tongTrang);
        request.setAttribute("q", q);
        request.setAttribute("tt", tt);
        request.setAttribute("lydo", lydo);
        request.setAttribute("sapxep", sapxep);
        String queryTrang = queryLoc(q, tt, lydo, sapxep) + "&trang=" + trang;
        request.setAttribute("queryTrang", queryTrang);            // input hidden (POST)
        request.setAttribute("queryTrangEnc", enc(queryTrang));    // tham số trên link

        request.getRequestDispatcher("/view/quanlybaocaodanhgia.jsp").forward(request, response);
    }

    private void hienChiTiet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        BaoCaoDanhGia bc = null;
        try {
            bc = dao.layChiTiet(Integer.parseInt(trim(request.getParameter("id"))));
        } catch (NumberFormatException ignore) {
            // id sai -> coi như không tìm thấy
        }
        if (bc == null) {
            if (!BaoCaoSchema.daCaiDat()) {
                response.sendRedirect(request.getContextPath() + "/quanlybaocaodanhgia");
                return;
            }
            request.getSession().setAttribute("error", "Không tìm thấy báo cáo này!");
            response.sendRedirect(request.getContextPath() + "/quanlybaocaodanhgia");
            return;
        }
        request.setAttribute("bc", bc);
        // Lịch sử vi phạm của ĐÚNG tài khoản chủ đánh giá (danhgia.makhachhang)
        request.setAttribute("lichSu", taiKhoanDao.layLichSu(bc.getEmailTrongDanhGia()));
        request.setAttribute("queryQuayLai", quayLaiHopLe(request));
        request.getRequestDispatcher("/view/chitietbaocaodanhgia.jsp").forward(request, response);
    }

    // =====================================================================
    // POST: xác nhận vi phạm / từ chối
    // =====================================================================
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdmin(request, response)) {
            return;
        }
        request.setCharacterEncoding("UTF-8");
        if (!util.CsrfToken.isValid(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Yêu cầu không hợp lệ.");
            return;
        }

        String action = trim(request.getParameter("action"));
        int id = -1;
        try {
            id = Integer.parseInt(trim(request.getParameter("id")));
        } catch (NumberFormatException ignore) {
            // id = -1 -> báo lỗi bên dưới
        }
        String ghiChu = trim(request.getParameter("ghichu"));
        String admin = (String) request.getSession().getAttribute("email");

        if (id <= 0 || !("xacnhan".equals(action) || "tuchoi".equals(action))) {
            request.getSession().setAttribute("error", "Yêu cầu không hợp lệ!");
        } else if (ghiChu.length() > BaoCaoDanhGiaDAO.TOI_DA_GHI_CHU) {
            request.getSession().setAttribute("error",
                    "Ghi chú tối đa " + BaoCaoDanhGiaDAO.TOI_DA_GHI_CHU + " ký tự.");
        } else if ("xacnhan".equals(action)) {
            xacNhan(request, id, admin, ghiChu);
        } else {
            tuChoi(request, id, admin, ghiChu);
        }

        // Quay lại đúng nơi vừa thao tác, giữ nguyên điều kiện lọc và trang
        String quayLai = quayLaiHopLe(request);
        String ve = request.getContextPath() + "/quanlybaocaodanhgia";
        if ("chitiet".equals(trim(request.getParameter("ve"))) && id > 0) {
            ve += "?action=chitiet&id=" + id + (quayLai.isEmpty() ? "" : "&quaylai=" + enc(quayLai));
        } else if (!quayLai.isEmpty()) {
            ve += "?" + quayLai;
        }
        response.sendRedirect(ve);
    }

    private void xacNhan(HttpServletRequest request, int id, String admin, String ghiChu) {
        KetQuaXuLy kq = dao.xacNhanViPham(id, admin, ghiChu);
        String max = String.valueOf(BaoCaoDanhGiaDAO.TOI_DA_CANH_CAO);
        switch (kq.ma) {
            case KetQuaXuLy.OK:
                StringBuilder sb = new StringBuilder("Đã xác nhận vi phạm báo cáo #" + id + ". Tài khoản ")
                        .append(kq.emailNguoiViet).append(" nhận cảnh cáo lần ").append(kq.lanCanhCao)
                        .append("/").append(max).append(", đánh giá được đánh dấu vi phạm và đã gửi thông báo cho khách hàng.");
                if (kq.biKhoa) {
                    sb.append(" Tài khoản đã đủ ").append(max).append(" lần cảnh cáo nên đã bị khóa tự động.");
                } else if (kq.daKhoaTruoc) {
                    sb.append(" Tài khoản đã ở trạng thái khóa từ trước.");
                }
                request.getSession().setAttribute("success", sb.toString());
                // Email là kênh bổ sung (luồng nền); thông báo trong web đã được ghi cùng transaction
                ThongBaoEmail.guiNen(kq.emailNguoiViet, BaoCaoDanhGiaDAO.tieuDeCanhCao(kq.lanCanhCao),
                        BaoCaoDanhGiaDAO.noiDungCanhCao(kq.tenSanPham, kq.lyDo, kq.lanCanhCao));
                if (kq.biKhoa) {
                    ThongBaoEmail.guiNen(kq.emailNguoiViet, BaoCaoDanhGiaDAO.tieuDeKhoa(), BaoCaoDanhGiaDAO.noiDungKhoa());
                }
                break;
            case KetQuaXuLy.DA_VI_PHAM_TRUOC:
                request.getSession().setAttribute("success", "Đánh giá của báo cáo #" + id
                        + " đã được xác nhận vi phạm từ báo cáo khác trước đó. Báo cáo này được đóng lại, KHÔNG cộng thêm cảnh cáo.");
                break;
            case KetQuaXuLy.DA_DU_CANH_CAO:
                request.getSession().setAttribute("success", "Đã đánh dấu đánh giá của báo cáo #" + id
                        + " là vi phạm. Tài khoản đã đủ " + max + "/" + max + " lần cảnh cáo nên không cộng thêm.");
                break;
            case KetQuaXuLy.DA_XU_LY:
                request.getSession().setAttribute("error", "Báo cáo #" + id + " đã được xử lý trước đó"
                        + (kq.trangThaiHienTai == null ? "" : " (" + kq.trangThaiHienTai + ")")
                        + ". Hệ thống không cộng thêm cảnh cáo.");
                break;
            case KetQuaXuLy.KHONG_TIM_THAY:
                request.getSession().setAttribute("error", "Không tìm thấy báo cáo hoặc đánh giá liên quan #" + id + ".");
                break;
            case KetQuaXuLy.LECH_EMAIL:
                request.getSession().setAttribute("error", "Đối chiếu email người viết đánh giá không khớp với tài khoản "
                        + "nên đã dừng xử lý báo cáo #" + id + ". Chưa cộng cảnh cáo, chưa thay đổi dữ liệu nào.");
                break;
            case KetQuaXuLy.CHUA_CAI_DAT:
                request.getSession().setAttribute("error",
                        "Database chưa chạy migration_baocao_danhgia.sql nên chưa xử lý được báo cáo.");
                break;
            default:
                request.getSession().setAttribute("error", "Không xử lý được báo cáo #" + id
                        + ". Mọi thay đổi đã được hủy, vui lòng thử lại.");
        }
    }

    private void tuChoi(HttpServletRequest request, int id, String admin, String ghiChu) {
        KetQuaXuLy kq = dao.tuChoi(id, admin, ghiChu);
        switch (kq.ma) {
            case KetQuaXuLy.OK:
                request.getSession().setAttribute("success",
                        "Đã từ chối báo cáo #" + id + ". Đánh giá và tài khoản người viết không bị ảnh hưởng.");
                break;
            case KetQuaXuLy.DA_XU_LY:
                request.getSession().setAttribute("error", "Báo cáo #" + id + " đã được xử lý trước đó"
                        + (kq.trangThaiHienTai == null ? "" : " (" + kq.trangThaiHienTai + ")") + ".");
                break;
            case KetQuaXuLy.KHONG_TIM_THAY:
                request.getSession().setAttribute("error", "Không tìm thấy báo cáo #" + id + ".");
                break;
            case KetQuaXuLy.CHUA_CAI_DAT:
                request.getSession().setAttribute("error",
                        "Database chưa chạy migration_baocao_danhgia.sql nên chưa xử lý được báo cáo.");
                break;
            default:
                request.getSession().setAttribute("error", "Không từ chối được báo cáo #" + id + ", vui lòng thử lại.");
        }
    }

    @Override
    public String getServletInfo() {
        return "Servlet quản lý báo cáo đánh giá không phù hợp (quản trị viên)";
    }
}
