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
import model.VideoGioiThieu;
import model.nguoidung;
import modeldao.FlashSaleDAO;
import modeldao.GioHangDAO;
import modeldao.VideoGioiThieuDAO;
import modeldao.nguoidungdao;
import util.AdminGuard;

/**
 * Trang KHÁCH xem video giới thiệu sản phẩm (không cần đăng nhập):
 *  - /video          : danh sách tất cả video đã đăng
 *  - /video?id=...   : xem 1 video + sản phẩm được giới thiệu + video khác
 * Video nháp khách không xem được; ADMIN đang đăng nhập vẫn xem trước được.
 */
@WebServlet(name = "VideoServlet", urlPatterns = {"/video"})
public class VideoServlet extends HttpServlet {

    private static final int TOI_DA_DANH_SACH = 60;
    private static final int TOI_DA_SAN_PHAM_LIEN_QUAN = 12;
    private static final int TOI_DA_VIDEO_KHAC = 3;

    private final VideoGioiThieuDAO dao = new VideoGioiThieuDAO();
    private final nguoidungdao spDao = new nguoidungdao();
    private final GioHangDAO ghDao = new GioHangDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        napDuLieuHeader(request);

        String idStr = request.getParameter("id");
        if (idStr == null || idStr.trim().isEmpty()) {
            request.setAttribute("dsVideo", dao.getTatCaCongKhai(TOI_DA_DANH_SACH));
            request.getRequestDispatcher("/view/video.jsp").forward(request, response);
            return;
        }

        int id;
        try {
            id = Integer.parseInt(idStr.trim());
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/video");
            return;
        }

        VideoGioiThieu v = dao.getCongKhai(id);
        boolean xemTruoc = false;
        if (v == null && AdminGuard.laAdmin(request)) {
            v = dao.getVideo(id);
            xemTruoc = v != null;
        }
        if (v == null) {
            response.sendRedirect(request.getContextPath() + "/video");
            return;
        }

        request.setAttribute("video", v);
        request.setAttribute("xemTruoc", xemTruoc);
        request.setAttribute("dsSanPhamLienQuan", laySanPhamGioiThieu(v));
        request.setAttribute("dsVideoKhac", dao.getKhac(v.getId(), TOI_DA_VIDEO_KHAC));
        request.getRequestDispatcher("/view/video.jsp").forward(request, response);
    }

    /** Mỗi sản phẩm được gắn -> 1 dòng đại diện (ưu tiên size còn hàng) để khách bấm sang trang chi tiết. */
    private ArrayList<nguoidung> laySanPhamGioiThieu(VideoGioiThieu v) {
        ArrayList<nguoidung> kq = new ArrayList<>();
        for (String ten : v.getDsSanPham()) {
            if (kq.size() >= TOI_DA_SAN_PHAM_LIEN_QUAN) {
                break;
            }
            ArrayList<nguoidung> dsSize = spDao.layTheoTen(ten);
            if (dsSize == null || dsSize.isEmpty()) {
                continue;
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
            new FlashSaleDAO().apDungGia(kq);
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
