package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import java.io.IOException;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.Set;
import model.BaiDang;
import modeldao.BaiDangDAO;
import util.AdminGuard;
import util.ImageStorage;

/**
 * Trang admin: quản lý bài đăng giới thiệu sản phẩm.
 * Mỗi bài tùy chọn: hiện ở trang chủ / trang sản phẩm / gắn vào các sản phẩm cụ thể / để nháp (chưa đăng).
 * Thêm / sửa / đăng - gỡ (nháp) / xóa, ảnh bìa không bắt buộc (upload qua ImageStorage như Banner).
 * Chỉ vai trò ADMIN được vào (giống Quản lý banner).
 */
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024 * 2,  // 2MB
        maxFileSize = 1024 * 1024 * 10,       // 10MB / ảnh
        maxRequestSize = 1024 * 1024 * 12
)
@WebServlet(name = "QuanLyBaiDangServlet", urlPatterns = {"/quanlybaidang"})
public class QuanLyBaiDangServlet extends HttpServlet {

    private static final int MAX_TIEUDE = 200;
    private static final int MAX_TOMTAT = 400;
    private static final int MAX_NOIDUNG = 20000;

    private final BaiDangDAO dao = new BaiDangDAO();

    private static String locHopLe(String loc) {
        if ("TRANGCHU".equals(loc) || "SANPHAM".equals(loc) || "GANSP".equals(loc) || "NHAP".equals(loc)) {
            return loc;
        }
        return "";
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (!AdminGuard.kiemTraAdmin(request, response)) {
            return;
        }

        HttpSession session = request.getSession();
        String loc = locHopLe(request.getParameter("loc"));

        // Lần gửi form trước bị lỗi -> nạp lại đúng nội dung vừa nhập để admin không phải gõ lại bài dài
        Object nhap = session.getAttribute("baiNhap");
        if (nhap != null) {
            session.removeAttribute("baiNhap");
            request.setAttribute("baiSua", nhap);
        } else if ("edit".equals(request.getParameter("action"))) {
            try {
                int id = Integer.parseInt(request.getParameter("id"));
                request.setAttribute("baiSua", dao.getBaiDang(id));
            } catch (NumberFormatException e) {
                // bỏ qua: hiện form thêm mới
            }
        }

        request.setAttribute("dsBaiDang", dao.getDanhSach(loc));
        request.setAttribute("locBai", loc);
        request.setAttribute("dsTenSanPham", dao.getTenSanPhamCoTheGan());
        request.getRequestDispatcher("/view/quanlybaidang.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (!AdminGuard.kiemTraAdmin(request, response)) {
            return;
        }

        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        String action = request.getParameter("action");
        String quayLai = "";
        BaiDang dangNhap = null;   // nội dung đang nhập, giữ lại nếu lỗi

        try {
            switch (action == null ? "" : action) {

                case "them":
                case "sua": {
                    boolean laSua = "sua".equals(action);
                    BaiDang b = new BaiDang();
                    dangNhap = b;

                    if (laSua) {
                        b.setId(Integer.parseInt(request.getParameter("id")));
                        BaiDang cu = dao.getBaiDang(b.getId());   // giữ ảnh hiện tại để form còn hiện ảnh nếu lưu lỗi
                        if (cu != null) {
                            b.setHinhanh(cu.getHinhanh());
                        }
                    }
                    b.setTieude(cat(request.getParameter("tieude"), MAX_TIEUDE));
                    b.setTomtat(cat(request.getParameter("tomtat"), MAX_TOMTAT));
                    b.setNoidung(cat(request.getParameter("noidung"), MAX_NOIDUNG));
                    b.setDang(request.getParameter("dang") != null);
                    b.setHienTrangChu(request.getParameter("hienTrangChu") != null);
                    b.setHienSanPham(request.getParameter("hienSanPham") != null);

                    String thutu = request.getParameter("thutu");
                    b.setThutu(thutu == null || thutu.trim().isEmpty() ? 0 : Integer.parseInt(thutu.trim()));

                    // Chỉ nhận tên sản phẩm có thật trong hệ thống (chống dữ liệu giả gửi lên)
                    Set<String> hopLe = new HashSet<>(dao.getTenSanPhamCoTheGan());
                    Set<String> chon = new LinkedHashSet<>();
                    String[] ten = request.getParameterValues("sanpham");
                    if (ten != null) {
                        for (String t : ten) {
                            if (t != null && hopLe.contains(t)) {
                                chon.add(t);
                            }
                        }
                    }
                    b.setDsSanPham(new ArrayList<>(chon));

                    if (laSua) {
                        quayLai = "?action=edit&id=" + b.getId();
                    }
                    if (b.getTieude() == null) {
                        session.setAttribute("error", "Vui lòng nhập tiêu đề bài đăng.");
                        break;
                    }
                    if (b.getNoidung() == null) {
                        session.setAttribute("error", "Vui lòng nhập nội dung bài đăng.");
                        break;
                    }

                    // Ảnh bìa KHÔNG bắt buộc
                    Part partAnh = request.getPart("hinhanh");
                    boolean coAnh = partAnh != null && partAnh.getSize() > 0;
                    boolean xoaAnh = request.getParameter("xoaanh") != null;
                    if (xoaAnh) {
                        b.setHinhanh(null);
                    }
                    if (coAnh) {
                        b.setHinhanh(ImageStorage.luuAnh(partAnh, "baidang_"));
                    }

                    if (laSua) {
                        boolean ok = dao.sua(b, coAnh || xoaAnh);
                        session.setAttribute(ok ? "success" : "error",
                                ok ? "Đã cập nhật bài đăng." : "Không cập nhật được bài đăng (không tìm thấy hoặc lỗi cơ sở dữ liệu).");
                        if (ok) {
                            quayLai = "";
                            dangNhap = null;
                        }
                    } else {
                        int idMoi = dao.them(b);
                        boolean ok = idMoi > 0;
                        session.setAttribute(ok ? "success" : "error",
                                ok ? "Đã thêm bài đăng mới." : "Thêm bài đăng thất bại. Kiểm tra đã chạy migration_baidang.sql chưa.");
                        if (ok) {
                            dangNhap = null;
                        }
                    }
                    break;
                }

                case "dang":
                case "go": {
                    int id = Integer.parseInt(request.getParameter("id"));
                    boolean dang = "dang".equals(action);
                    boolean ok = dao.capNhatDang(id, dang);
                    session.setAttribute(ok ? "success" : "error",
                            ok ? (dang ? "Đã đăng bài." : "Đã gỡ bài về nháp (khách không còn thấy).") : "Không tìm thấy bài đăng.");
                    break;
                }

                case "xoa": {
                    int id = Integer.parseInt(request.getParameter("id"));
                    boolean ok = dao.xoa(id);
                    session.setAttribute(ok ? "success" : "error",
                            ok ? "Đã xóa bài đăng." : "Không tìm thấy bài đăng.");
                    break;
                }

                default:
                    break;
            }
        } catch (NumberFormatException e) {
            session.setAttribute("error", "Dữ liệu nhập vào không hợp lệ.");
        } catch (IllegalArgumentException e) {
            // VD: file tải lên không phải ảnh -> thông báo đã viết sẵn trong ImageStorage
            session.setAttribute("error", e.getMessage());
        } catch (IllegalStateException e) {
            // Vượt quá dung lượng cho phép của @MultipartConfig
            session.setAttribute("error", "Ảnh quá lớn (tối đa 10MB).");
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("error", "Có lỗi xảy ra khi xử lý yêu cầu.");
        }

        if (dangNhap != null && session.getAttribute("error") != null) {
            session.setAttribute("baiNhap", dangNhap);
        }
        response.sendRedirect(request.getContextPath() + "/quanlybaidang" + quayLai);
    }

    /** Cắt khoảng trắng đầu/cuối, rỗng -> null, quá dài -> cắt bớt. */
    private static String cat(String s, int max) {
        if (s == null) {
            return null;
        }
        s = s.trim();
        if (s.isEmpty()) {
            return null;
        }
        return s.length() > max ? s.substring(0, max) : s;
    }
}
