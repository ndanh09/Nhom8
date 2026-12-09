package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import model.BaiDang;
import model.nguoidung;
import modeldao.BaiDangDAO;
import modeldao.FlashSaleDAO;
import modeldao.GioHangDAO;
import modeldao.nguoidungdao;
import util.AdminGuard;

/**
 * Trang KHÁCH xem bài đăng giới thiệu sản phẩm (không cần đăng nhập):
 *  - /baidang          : danh sách tất cả bài đã đăng
 *  - /baidang?id=...   : đọc 1 bài + các sản phẩm được giới thiệu trong bài
 * Bài nháp (chưa đăng) khách không xem được; ADMIN đang đăng nhập vẫn xem trước được.
 */
@WebServlet(name = "BaiDangServlet", urlPatterns = {"/baidang"})
public class BaiDangServlet extends HttpServlet {

    private static final int TOI_DA_DANH_SACH = 60;
    private static final int TOI_DA_SAN_PHAM_LIEN_QUAN = 12;
    private static final int TOI_DA_BAI_KHAC = 3;

    private final BaiDangDAO dao = new BaiDangDAO();
    private final nguoidungdao spDao = new nguoidungdao();
    private final GioHangDAO ghDao = new GioHangDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        napDuLieuHeader(request);

        String idStr = request.getParameter("id");
        if (idStr == null || idStr.trim().isEmpty()) {
            request.setAttribute("dsBaiDang", dao.getTatCaCongKhai(TOI_DA_DANH_SACH));
            request.getRequestDispatcher("/view/baidang.jsp").forward(request, response);
            return;
        }

        int id;
        try {
            id = Integer.parseInt(idStr.trim());
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/baidang");
            return;
        }

        BaiDang b = dao.getCongKhai(id);
        boolean xemTruoc = false;
        if (b == null && AdminGuard.laAdmin(request)) {
            b = dao.getBaiDang(id);      // admin xem trước bài nháp
            xemTruoc = b != null;
        }
        if (b == null) {
            response.sendRedirect(request.getContextPath() + "/baidang");
            return;
        }

        request.setAttribute("baiDang", b);
        request.setAttribute("xemTruoc", xemTruoc);
        request.setAttribute("dsSanPhamLienQuan", laySanPhamGioiThieu(b));
        request.setAttribute("dsBaiKhac", dao.getBaiKhac(b.getId(), TOI_DA_BAI_KHAC));
        request.getRequestDispatcher("/view/baidang.jsp").forward(request, response);
    }

    /** Mỗi sản phẩm được gắn -> 1 dòng đại diện (ưu tiên size còn hàng) để khách bấm sang trang chi tiết. */
    private ArrayList<nguoidung> laySanPhamGioiThieu(BaiDang b) {
        ArrayList<nguoidung> kq = new ArrayList<>();
        for (String ten : b.getDsSanPham()) {
            if (kq.size() >= TOI_DA_SAN_PHAM_LIEN_QUAN) {
                break;
            }
            ArrayList<nguoidung> dsSize = spDao.layTheoTen(ten);
            if (dsSize == null || dsSize.isEmpty()) {
                continue;     // sản phẩm đã bị xóa khỏi hệ thống
            }
            nguoidung dai = dsSize.get(0);
            for (nguoidung s : dsSize) {
                if ("1".equals(s.getTrangthai()) && s.getSoluongsanpham() > 0) {
                    dai = s;
                    break;
                }
            }
            kq.add(dai);
        }
        try {
            new FlashSaleDAO().apDungGia(kq);   // giá hiển thị = giá flash sale đang chạy (nếu có)
        } catch (Exception e) {
            e.printStackTrace();
        }
        return kq;
    }

    /** Dữ liệu cho header chung: ô tìm kiếm gợi ý (listsp) và số hàng trong giỏ (cartCount). */
    private void napDuLieuHeader(HttpServletRequest request) {
        LinkedHashMap<String, nguoidung> theoTen = new LinkedHashMap<>();
        for (nguoidung sp : spDao.sp()) {
            if (!theoTen.containsKey(sp.getTensanpham())) {
                theoTen.put(sp.getTensanpham(), sp);
            }
        }
        request.setAttribute("listsp", new ArrayList<>(theoTen.values()));

        HttpSession session = request.getSession();
        String email = (String) session.getAttribute("email");
        request.setAttribute("cartCount",
                (email == null || email.trim().isEmpty()) ? 0 : ghDao.countCart(email));
    }
}
