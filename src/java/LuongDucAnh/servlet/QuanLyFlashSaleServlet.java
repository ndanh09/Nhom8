package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.time.LocalDateTime;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import model.FlashSale;
import model.FlashSaleSanPham;
import modeldao.FlashSaleDAO;
import util.AdminGuard;

/**
 * LUỒNG QUẢN LÝ SẢN PHẨM (vai trò QUANLY, vào từ tab "Flash Sale" cạnh tab "Áo đấu" / "Phụ kiện" của trang Quản lý sản phẩm):
 * quản lý chương trình FLASH SALE.
 *
 *  - Tạo chương trình giảm X% cho TOÀN BỘ sản phẩm, hoặc chỉ cho các sản phẩm được chọn
 *  - Đặt thời gian bắt đầu / kết thúc; bật / tắt; sửa; xóa (chỉ khi chưa có đơn nào)
 *  - Chương trình chọn sản phẩm: thêm / bớt sản phẩm, % riêng từng sản phẩm, giới hạn số suất
 *  - Xem số lượng đã bán + doanh thu của từng chương trình
 * Giá Flash Sale được áp dụng thật ở trang chủ / sản phẩm / chi tiết / giỏ hàng / thanh toán (xem FlashSaleDAO).
 */
@WebServlet(name = "QuanLyFlashSaleServlet", urlPatterns = {"/quanlyflashsale"})
public class QuanLyFlashSaleServlet extends HttpServlet {

    private final FlashSaleDAO dao = new FlashSaleDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
            return;
        }

        int ma = docSo(request.getParameter("ma"), 0);
        FlashSale ct = ma > 0 ? dao.layTheoMa(ma) : null;

        if (ct != null) {
            // ----- Chi tiết 1 chương trình -----
            ArrayList<FlashSaleSanPham> dsSp = dao.laySanPhamTrongCT(ct);
            request.setAttribute("ct", ct);
            request.setAttribute("dsSp", dsSp);
            request.setAttribute("dsUngVien", ct.isApdungtatca() ? new ArrayList<FlashSaleSanPham>() : dao.layUngVien(ct.getMaflash()));
        } else {
            // ----- Danh sách chương trình -----
            ArrayList<FlashSale> ds = dao.layTatCa();
            int dangChay = 0;
            int sapDienRa = 0;
            int tongDaBan = 0;
            for (FlashSale f : ds) {
                if (f.isDangChay()) {
                    dangChay++;
                } else if (f.isSapDienRa()) {
                    sapDienRa++;
                }
                tongDaBan += f.getDaBan();
            }
            request.setAttribute("dsFlash", ds);
            request.setAttribute("tkTong", ds.size());
            request.setAttribute("tkDangChay", dangChay);
            request.setAttribute("tkSapDienRa", sapDienRa);
            request.setAttribute("tkDaBan", tongDaBan);
            request.setAttribute("phanTramToiDa", FlashSaleDAO.PHAN_TRAM_TOI_DA);
        }
        request.setAttribute("phanTramToiDa", FlashSaleDAO.PHAN_TRAM_TOI_DA);
        request.getRequestDispatcher("/view/quanlyflashsale.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
            return;
        }
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        String action = request.getParameter("action");
        int ma = docSo(request.getParameter("ma"), 0);
        String quayVe = request.getContextPath() + "/quanlyflashsale";

        try {
            if (action == null) {
                session.setAttribute("error", "Yêu cầu không hợp lệ!");
            } else if ("tao".equals(action)) {
                int moi = xuLyTao(request, session);
                if (moi > 0) {
                    // Chương trình chọn sản phẩm -> đưa sang trang chi tiết để chọn sản phẩm ngay.
                    FlashSale f = dao.layTheoMa(moi);
                    if (f != null && !f.isApdungtatca()) {
                        quayVe += "?ma=" + moi;
                    }
                }
            } else if (ma <= 0 || dao.layTheoMa(ma) == null) {
                session.setAttribute("error", "Chương trình Flash Sale không tồn tại!");
            } else {
                quayVe += "?ma=" + ma;   // các thao tác dưới đây đều ở trang chi tiết (trừ bật/tắt/xóa ở danh sách)
                switch (action) {
                    case "sua":
                        xuLySua(request, session, ma);
                        break;
                    case "bat":
                        xuLyBatTat(session, ma, true);
                        quayVe = request.getContextPath() + "/quanlyflashsale" + (request.getParameter("tuChiTiet") != null ? "?ma=" + ma : "");
                        break;
                    case "tat":
                        xuLyBatTat(session, ma, false);
                        quayVe = request.getContextPath() + "/quanlyflashsale" + (request.getParameter("tuChiTiet") != null ? "?ma=" + ma : "");
                        break;
                    case "xoa":
                        if (dao.xoa(ma)) {
                            session.setAttribute("success", "Đã xóa chương trình Flash Sale.");
                        } else {
                            session.setAttribute("error", "Không xóa được: chương trình đã có đơn hàng nên cần giữ lại để thống kê. Hãy bấm TẮT thay vì xóa.");
                        }
                        quayVe = request.getContextPath() + "/quanlyflashsale";
                        break;
                    case "themsp":
                        xuLyThemSanPham(request, session, ma);
                        break;
                    case "suasp":
                        xuLySuaSanPham(request, session);
                        break;
                    case "xoasp":
                        xuLyXoaSanPham(request, session);
                        break;
                    default:
                        session.setAttribute("error", "Thao tác không hợp lệ!");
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
    private int xuLyTao(HttpServletRequest request, HttpSession session) {
        DuLieu d = docForm(request, session);
        if (d == null) {
            return -1;
        }
        int ma = dao.them(d.ten, d.mota, d.tatCa, d.phantram, d.batdau, d.ketthuc);
        if (ma > 0) {
            session.setAttribute("success", d.tatCa
                    ? "Đã tạo chương trình Flash Sale giảm " + d.phantram + "% cho TOÀN BỘ sản phẩm."
                    : "Đã tạo chương trình Flash Sale. Hãy chọn các sản phẩm tham gia ở bên dưới.");
        } else {
            session.setAttribute("error", "Không tạo được chương trình. Hãy kiểm tra đã chạy migration_flashsale.sql chưa.");
        }
        return ma;
    }

    private void xuLySua(HttpServletRequest request, HttpSession session, int ma) {
        DuLieu d = docForm(request, session);
        if (d == null) {
            return;
        }
        if (dao.sua(ma, d.ten, d.mota, d.tatCa, d.phantram, d.batdau, d.ketthuc)) {
            session.setAttribute("success", "Đã cập nhật chương trình Flash Sale. Giá mới được áp dụng ngay cho khách.");
        } else {
            session.setAttribute("error", "Không cập nhật được chương trình!");
        }
    }

    private void xuLyBatTat(HttpSession session, int ma, boolean bat) {
        if (dao.datTrangThai(ma, bat)) {
            session.setAttribute("success", bat
                    ? "Đã BẬT chương trình (chạy trong khung giờ đã đặt)."
                    : "Đã TẮT chương trình - giá quay về bình thường ngay lập tức.");
        } else {
            session.setAttribute("error", "Không đổi được trạng thái chương trình!");
        }
    }

    private void xuLyThemSanPham(HttpServletRequest request, HttpSession session, int ma) {
        FlashSale ct = dao.layTheoMa(ma);
        if (ct != null && ct.isApdungtatca()) {
            session.setAttribute("error", "Chương trình này đang áp dụng cho TOÀN BỘ sản phẩm. Hãy sửa phạm vi sang \"Chỉ các sản phẩm được chọn\" trước.");
            return;
        }
        String[] dsMagoc = request.getParameterValues("magoc");
        if (dsMagoc == null || dsMagoc.length == 0) {
            session.setAttribute("error", "Hãy tích chọn ít nhất 1 sản phẩm để thêm!");
            return;
        }
        Integer pt = docPhanTramTuyChon(request.getParameter("phantram"));
        if (pt != null && pt == -1) {
            session.setAttribute("error", "% giảm riêng phải từ " + FlashSaleDAO.PHAN_TRAM_TOI_THIEU + " đến " + FlashSaleDAO.PHAN_TRAM_TOI_DA + " (hoặc để trống để theo chương trình)!");
            return;
        }
        int soluong = docSo(request.getParameter("soluong"), 0);
        if (soluong < 0) {
            soluong = 0;
        }
        int them = dao.themSanPham(ma, dsMagoc, pt, soluong);
        session.setAttribute("success", "Đã thêm " + them + " sản phẩm vào chương trình Flash Sale.");
    }

    private void xuLySuaSanPham(HttpServletRequest request, HttpSession session) {
        int id = docSo(request.getParameter("id"), 0);
        Integer pt = docPhanTramTuyChon(request.getParameter("phantram"));
        if (pt != null && pt == -1) {
            session.setAttribute("error", "% giảm riêng phải từ " + FlashSaleDAO.PHAN_TRAM_TOI_THIEU + " đến " + FlashSaleDAO.PHAN_TRAM_TOI_DA + " (hoặc để trống để theo chương trình)!");
            return;
        }
        int soluong = docSo(request.getParameter("soluong"), 0);
        if (soluong < 0) {
            soluong = 0;
        }
        if (id > 0 && dao.suaSanPham(id, pt, soluong)) {
            session.setAttribute("success", "Đã cập nhật sản phẩm trong chương trình.");
        } else {
            session.setAttribute("error", "Không cập nhật được sản phẩm!");
        }
    }

    private void xuLyXoaSanPham(HttpServletRequest request, HttpSession session) {
        int id = docSo(request.getParameter("id"), 0);
        int kq = id > 0 ? dao.xoaSanPham(id) : 0;
        if (kq == 1) {
            session.setAttribute("success", "Đã bỏ sản phẩm khỏi chương trình Flash Sale.");
        } else if (kq == -1) {
            session.setAttribute("error", "Sản phẩm này đã có đơn mua giá Flash Sale nên không thể bỏ. Hãy đặt lại số suất hoặc TẮT chương trình.");
        } else {
            session.setAttribute("error", "Không bỏ được sản phẩm khỏi chương trình!");
        }
    }

    // ------------------------------------------------------------------
    // Đọc + kiểm tra dữ liệu form tạo / sửa chương trình
    // ------------------------------------------------------------------
    private static class DuLieu {
        String ten;
        String mota;
        boolean tatCa;
        int phantram;
        String batdau;
        String ketthuc;
    }

    /** @return null (và đã ghi lỗi vào session) nếu dữ liệu không hợp lệ. */
    private DuLieu docForm(HttpServletRequest request, HttpSession session) {
        DuLieu d = new DuLieu();
        d.ten = cat(request.getParameter("tenchuongtrinh"), 150);
        d.mota = cat(request.getParameter("mota"), 255);
        d.tatCa = "tatca".equals(request.getParameter("phamvi"));
        d.phantram = docSo(request.getParameter("phantram"), -1);
        d.batdau = request.getParameter("batdau") == null ? "" : request.getParameter("batdau").trim();
        d.ketthuc = request.getParameter("ketthuc") == null ? "" : request.getParameter("ketthuc").trim();

        if (d.ten.isEmpty()) {
            session.setAttribute("error", "Vui lòng nhập tên chương trình!");
            return null;
        }
        if (d.phantram < FlashSaleDAO.PHAN_TRAM_TOI_THIEU || d.phantram > FlashSaleDAO.PHAN_TRAM_TOI_DA) {
            session.setAttribute("error", "% giảm phải là số nguyên từ " + FlashSaleDAO.PHAN_TRAM_TOI_THIEU + " đến " + FlashSaleDAO.PHAN_TRAM_TOI_DA + "!");
            return null;
        }
        LocalDateTime bd;
        LocalDateTime kt;
        try {
            bd = LocalDateTime.parse(d.batdau);
            kt = LocalDateTime.parse(d.ketthuc);
        } catch (DateTimeParseException e) {
            session.setAttribute("error", "Thời gian bắt đầu / kết thúc không hợp lệ!");
            return null;
        }
        if (!kt.isAfter(bd)) {
            session.setAttribute("error", "Thời gian kết thúc phải SAU thời gian bắt đầu!");
            return null;
        }
        return d;
    }

    private static String cat(String s, int max) {
        if (s == null) {
            return "";
        }
        s = s.trim();
        return s.length() > max ? s.substring(0, max) : s;
    }

    private static int docSo(String s, int macDinh) {
        try {
            return Integer.parseInt(s == null ? "" : s.trim());
        } catch (NumberFormatException e) {
            return macDinh;
        }
    }

    /** Trống -> null (theo % chương trình); hợp lệ -> số; sai -> -1. */
    private static Integer docPhanTramTuyChon(String s) {
        if (s == null || s.trim().isEmpty()) {
            return null;
        }
        int v = docSo(s, -1);
        if (v < FlashSaleDAO.PHAN_TRAM_TOI_THIEU || v > FlashSaleDAO.PHAN_TRAM_TOI_DA) {
            return -1;
        }
        return v;
    }

    @Override
    public String getServletInfo() {
        return "Quản lý Flash Sale - luồng quản lý sản phẩm (QUANLY)";
    }
}
