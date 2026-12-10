package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.File;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import model.KetQuaKiemTra;
import model.ThietKeMauAo;
import modeldao.KiemTraBoCucDAO;
import modeldao.ThietKeMauAoDAO;
import util.AdminGuard;
import util.CsrfToken;
import util.KiemTraBoCuc;

/**
 * LUỒNG QUẢN LÝ SẢN PHẨM (vai trò QUANLY): KIỂM TRA LỖI BỐ CỤC & THÀNH PHẦN VƯỢT KHỎI VÙNG IN.
 *
 *  GET  /kiemtrabocuc?loc=canxuly|canloi|cancanhbao|hople|daxuly|all&nguon=all|thietke|donhang&q=...
 *       Kiểm tra (tính lại mỗi lần xem) mọi thiết kế màu áo của khách + mọi dòng đơn đang chờ sản xuất: logo vượt vùng in,
 *       đè cổ / bo tay / viền gấu, tên / số quá khổ vùng in lưng, chữ in khó đọc, họa tiết không thấy...
 *  POST action=chophep : QLSP xác nhận vẫn cho in (lỗi nặng bắt buộc ghi lý do)      -> ghi nhật ký (bảng kiemtrabocuc)
 *       action=tuchoi  : từ chối vì lỗi - dùng đúng luồng duyệt hiện có (thiết kế: capNhatTrangThai; đơn chờ duyệt: tuChoiDon)
 *       action=hoantac : mở lại 1 xác nhận "cho phép" đã ghi
 *  Server luôn kiểm tra lại nguồn lúc xử lý, không tin kết quả hiển thị trên trình duyệt.
 */
@WebServlet(name = "KiemTraBoCucServlet", urlPatterns = {"/kiemtrabocuc"})
public class KiemTraBoCucServlet extends HttpServlet {

    private final KiemTraBoCucDAO dao = new KiemTraBoCucDAO();
    private final ThietKeMauAoDAO thietKeDao = new ThietKeMauAoDAO();

    private File thuMucTinh() {
        String p = getServletContext().getRealPath("/image");
        return p == null ? null : new File(p);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
            return;
        }
        request.setCharacterEncoding("UTF-8");
        String loc = request.getParameter("loc");
        if (loc == null || !loc.matches("canxuly|canloi|cancanhbao|hople|daxuly|all")) {
            loc = "canxuly";
        }
        String nguon = request.getParameter("nguon");
        if (nguon == null || !nguon.matches("all|thietke|donhang")) {
            nguon = "all";
        }
        String q = request.getParameter("q") == null ? "" : request.getParameter("q").trim();

        boolean coBang = dao.coBang();
        List<KetQuaKiemTra> tatCa = dao.quet(thuMucTinh(), coBang);

        // Thẻ thống kê tính trên TOÀN BỘ nguồn (không phụ thuộc bộ lọc)
        int canLoi = 0, canCanhBao = 0, hopLe = 0, daXuLy = 0;
        for (KetQuaKiemTra k : tatCa) {
            if (k.getMucDo() == 0) {
                hopLe++;
            } else if (k.isDaXuLy()) {
                daXuLy++;
            } else if (k.getMucDo() >= 2) {
                canLoi++;
            } else {
                canCanhBao++;
            }
        }

        List<KetQuaKiemTra> ds = new ArrayList<>();
        String qThuong = q.toLowerCase(Locale.ROOT);
        for (KetQuaKiemTra k : tatCa) {
            if ("thietke".equals(nguon) && !KetQuaKiemTra.THIETKE.equals(k.getLoainguon())) {
                continue;
            }
            if ("donhang".equals(nguon) && !KetQuaKiemTra.DONHANG.equals(k.getLoainguon())) {
                continue;
            }
            if (!khop(loc, k) || !qThuong.isEmpty() && !chua(k, qThuong)) {
                continue;
            }
            ds.add(k);
        }

        request.setAttribute("dsKetQua", ds);
        request.setAttribute("tongSo", tatCa.size());
        request.setAttribute("tk", new int[]{canLoi, canCanhBao, hopLe, daXuLy});
        request.setAttribute("loc", loc);
        request.setAttribute("nguon", nguon);
        request.setAttribute("q", q);
        request.setAttribute("coBang", coBang);
        request.setAttribute("nhatKy", coBang ? dao.layNhatKy(30) : new ArrayList<KiemTraBoCucDAO.NhatKy>());
        request.setAttribute("giaiHan", KiemTraBoCucDAO.TOI_DA);
        request.setAttribute("tsLungRong", KiemTraBoCuc.LUNG_RONG_CM);
        request.setAttribute("tsTenCao", KiemTraBoCuc.TEN_CAO_CM);
        request.setAttribute("tsSoCao", KiemTraBoCuc.SO_CAO_CM);
        request.setAttribute("tsLeCm", KiemTraBoCuc.LE_AN_TOAN * KiemTraBoCuc.DON_VI_CM);
        request.setAttribute("csrfToken", CsrfToken.getOrCreate(request));
        request.getRequestDispatcher("/view/kiemtrabocuc.jsp").forward(request, response);
    }

    private static boolean khop(String loc, KetQuaKiemTra k) {
        switch (loc) {
            case "canxuly":
                return k.isCanXuLy();
            case "canloi":
                return k.isCanXuLy() && k.getMucDo() >= 2;
            case "cancanhbao":
                return k.isCanXuLy() && k.getMucDo() == 1;
            case "hople":
                return k.getMucDo() == 0;
            case "daxuly":
                return k.getMucDo() > 0 && k.isDaXuLy();
            default:
                return true;
        }
    }

    private static boolean chua(KetQuaKiemTra k, String q) {
        String gop = (nz(k.getTieude()) + " " + nz(k.getMakhachhang()) + " " + nz(k.getHoten()) + " " + nz(k.getThongtin()) + " "
                + nz(k.getTenin()) + " " + nz(k.getSoin()) + " #" + k.getManguon()).toLowerCase(Locale.ROOT);
        return gop.contains(q);
    }

    private static String nz(String s) {
        return s == null ? "" : s;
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
        String nguon = nz(request.getParameter("nguon"));
        String q = nz(request.getParameter("q"));
        String quayVe = request.getContextPath() + "/kiemtrabocuc?loc=" + URLEncoder.encode(loc, StandardCharsets.UTF_8)
                + "&nguon=" + URLEncoder.encode(nguon, StandardCharsets.UTF_8) + "&q=" + URLEncoder.encode(q, StandardCharsets.UTF_8);

        if (!CsrfToken.isValid(request)) {
            session.setAttribute("error", "Phiên làm việc không hợp lệ, vui lòng tải lại trang rồi thử lại.");
            response.sendRedirect(quayVe);
            return;
        }

        try {
            xuLy(request, session);
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("error", "Có lỗi xảy ra, vui lòng thử lại.");
        }
        response.sendRedirect(quayVe);
    }

    private void xuLy(HttpServletRequest request, HttpSession session) {
        String action = nz(request.getParameter("action"));
        String loai = nz(request.getParameter("loai"));
        int ma = docSo(request.getParameter("ma"));
        String ghichu = nz(request.getParameter("ghichu")).trim();
        String nguoi = session.getAttribute("email") == null ? null : String.valueOf(session.getAttribute("email"));

        if (!dao.coBang()) {
            session.setAttribute("error", "Database chưa có bảng kiemtrabocuc. Hãy chạy migration_kiemtra_bocuc.sql (hoặc datn_final_gop.sql bản mới) rồi thử lại.");
            return;
        }
        // Kiểm tra lại nguồn ngay lúc xử lý (không tin dữ liệu trình duyệt gửi lên)
        KetQuaKiemTra kq = dao.kiemTraMot(loai, ma, thuMucTinh(), true);
        if (kq == null) {
            session.setAttribute("error", "Không tìm thấy thiết kế / dòng đơn này (có thể đã bị hủy, đã in xong hoặc đã bị từ chối).");
            return;
        }

        switch (action) {
            case "chophep":
                if (kq.getMucDo() == 0) {
                    session.setAttribute("error", "Mục này không có lỗi hay cảnh báo nào cần xác nhận.");
                } else if (kq.getMucDo() >= 2 && ghichu.isEmpty()) {
                    session.setAttribute("error", "Mục có LỖI: cần ghi lý do vẫn cho phép in.");
                } else if (dao.ghiXuLy(kq, KetQuaKiemTra.XL_CHO_PHEP, ghichu, nguoi)) {
                    session.setAttribute("success", "Đã xác nhận cho phép in " + kq.getTieude() + ".");
                } else {
                    session.setAttribute("error", "Không ghi được nhật ký xử lý.");
                }
                break;

            case "tuchoi":
                tuChoi(kq, ghichu, nguoi, session);
                break;

            case "hoantac":
                if (kq.getXuly() != KetQuaKiemTra.XL_CHO_PHEP) {
                    session.setAttribute("error", "Mục này không có xác nhận \"cho phép\" nào để hoàn tác.");
                } else if (dao.ghiXuLy(kq, KetQuaKiemTra.XL_CHUA, ghichu, nguoi)) {
                    session.setAttribute("success", "Đã mở lại " + kq.getTieude() + " - mục quay về trạng thái chưa xử lý.");
                } else {
                    session.setAttribute("error", "Không ghi được nhật ký xử lý.");
                }
                break;

            default:
                session.setAttribute("error", "Thao tác không hợp lệ!");
        }
    }

    private void tuChoi(KetQuaKiemTra kq, String ghichu, String nguoi, HttpSession session) {
        if (kq.getSoLoi() == 0) {
            session.setAttribute("error", "Chỉ từ chối được khi có LỖI (cảnh báo thì chỉ cần xác nhận hoặc nhắc khách).");
            return;
        }
        if (!kq.isChoPhepTuChoi()) {
            session.setAttribute("error", "Mục này không còn từ chối được ở đây (đã bị từ chối, hoặc đơn đã được duyệt). "
                    + "Hãy xử lý tiếp ở trang Cập nhật trạng thái đơn hàng.");
            return;
        }
        // Lý do gửi khách do SERVER dựng từ kết quả kiểm tra; ghi chú của QLSP (nếu có) nối thêm vào cuối
        String lyDo = kq.getLyDoTuChoi();
        if (!ghichu.isEmpty()) {
            lyDo = lyDo + " Ghi chú: " + ghichu;
            if (lyDo.length() > 255) {
                lyDo = lyDo.substring(0, 252) + "...";
            }
        }
        boolean ok;
        if (KetQuaKiemTra.THIETKE.equals(kq.getLoainguon())) {
            ok = thietKeDao.capNhatTrangThai(kq.getManguon(), ThietKeMauAo.TU_CHOI, lyDo) == 1;
        } else {
            ok = thietKeDao.tuChoiDon(kq.getManguon(), lyDo) == 1;
        }
        if (!ok) {
            session.setAttribute("error", "Không từ chối được: mục đã được xử lý trước đó, khách đã hủy hoặc đơn đang bị khóa.");
            return;
        }
        if (dao.ghiXuLy(kq, KetQuaKiemTra.XL_TU_CHOI, ghichu, nguoi)) {
            session.setAttribute("success", "Đã TỪ CHỐI " + kq.getTieude() + " vì lỗi bố cục / vùng in. Khách thấy lý do ở trang của mình.");
        } else {
            session.setAttribute("success", "Đã từ chối " + kq.getTieude() + " (nhưng chưa ghi được nhật ký xử lý).");
        }
    }

    private static int docSo(String s) {
        try {
            return Integer.parseInt(s == null ? "" : s.trim());
        } catch (NumberFormatException e) {
            return 0;
        }
    }

    @Override
    public String getServletInfo() {
        return "Kiểm tra lỗi bố cục và thành phần vượt khỏi vùng in - luồng quản lý sản phẩm (QUANLY)";
    }
}
