package servlet;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.Map;
import model.nguoiban;
import model.nhomsanpham;
import modeldao.GioiHanNhapHang;
import modeldao.nguoibandao;
import modeldao.quanlykhohangdao;
import util.AdminGuard;

// Trang "Quản lý size": xem chi tiết TỪNG size (số lượng, giá riêng...) của
// 1 sản phẩm đã được gộp bên trang Quản lý sản phẩm. Truy cập bằng
// quanlysizeservlet?magoc=<mã gốc>, ví dụ quanlysizeservlet?magoc=mu1.
@WebServlet(name = "QuanLySizeServlet", urlPatterns = {"/quanlysizeservlet"})
public class QuanLySizeServlet extends HttpServlet {

    nguoibandao dao = new nguoibandao();
    quanlykhohangdao khoDao = new quanlykhohangdao();

    private static final String[] TAT_CA_SIZE = {"S", "M", "L", "XL", "XXL", "XXXL"};

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // FIX: trang admin phải đăng nhập admin mới được vào/thao tác.
        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
            return;
        }

        String magoc = request.getParameter("magoc");

        if (magoc == null || magoc.trim().isEmpty()) {
            HttpSession session = request.getSession();
            session.setAttribute("error", "Vui lòng chọn 1 sản phẩm để xem size!");
            response.sendRedirect("nguoibanservlet");
            return;
        }

        nhomsanpham dt = dao.layNhomTheoMaGoc(magoc);
        ArrayList<nguoiban> dsSize = dao.layTheoMaGoc(magoc);

        if (dt == null || dsSize.isEmpty()) {
            HttpSession session = request.getSession();
            session.setAttribute("error", "Không tìm thấy sản phẩm với mã \"" + magoc + "\"!");
            response.sendRedirect("nguoibanservlet");
            return;
        }

        request.setAttribute("magoc", magoc);
        request.setAttribute("daidien", dt);
        request.setAttribute("dssize", dsSize);
        // Hạn mức theo phiếu nhập: size đang có -> còn thêm được bao nhiêu; size chưa có -> chỉ hiện size có trên phiếu.
        Map<String, Integer> conThem = new LinkedHashMap<>();
        Map<String, int[]> thongKe = new LinkedHashMap<>();
        for (nguoiban s : dsSize) {
            int nhap = GioiHanNhapHang.tongDaNhap(s.getMasanpham());
            int ban = GioiHanNhapHang.daBan(s.getMasanpham());
            int ct = GioiHanNhapHang.conThemDuoc(s.getMasanpham(), s.getSoluongsanpham());
            conThem.put(s.getMasanpham(), ct);
            thongKe.put(s.getMasanpham(), new int[]{nhap, ban, ct});   // {đã nhập theo phiếu, đã bán, chưa thêm vào QLSP}
        }
        Map<String, Integer> sizeThem = new LinkedHashMap<>();
        for (String sz : TAT_CA_SIZE) {
            String ma = magoc + "-" + sz;
            if (dao.check(ma)) {
                continue;
            }
            int toiDa = GioiHanNhapHang.toiDaChoPhep(ma);
            if (toiDa == GioiHanNhapHang.KHONG_GIOI_HAN || toiDa > 0) {
                sizeThem.put(sz, toiDa);
            }
        }

        // KHO CHƯA ĐĂNG BÁN: với từng size = tồn kho - số đang bán ở Quản lý sản phẩm. Gồm cả size đã có trong kho / phiếu nhập
        // nhưng CHƯA được thêm lên bán. Mỗi phần tử: {đã nhập theo phiếu, tồn kho, đang bán, chưa đăng bán}.
        Map<String, Integer> dangBanTheoMa = new LinkedHashMap<>();
        for (nguoiban s : dsSize) {
            dangBanTheoMa.put(s.getMasanpham(), s.getSoluongsanpham());
        }
        Map<String, int[]> khoChuaBan = new LinkedHashMap<>();
        int tongChuaBan = 0;
        for (String sz : TAT_CA_SIZE) {
            String ma = magoc + "-" + sz;
            int nhap = GioiHanNhapHang.tongDaNhap(ma);
            int ton = GioiHanNhapHang.tonKho(ma);          // -1 nếu chưa có dòng kho
            Integer dangBan = dangBanTheoMa.get(ma);
            boolean coTrongKho = ton >= 0 || nhap > 0;
            if (dangBan == null && !coTrongKho) {
                continue;                                    // size này chưa từng có trong kho / phiếu / Quản lý sản phẩm
            }
            int tonThuc = ton >= 0 ? ton : Math.max(nhap, 0);
            int ban = dangBan == null ? 0 : dangBan;
            int chua = Math.max(0, tonThuc - ban);
            khoChuaBan.put(sz, new int[]{Math.max(nhap, 0), tonThuc, ban, chua});
            tongChuaBan += chua;
        }
        request.setAttribute("khochuaban", khoChuaBan);
        request.setAttribute("tongchuaban", tongChuaBan);
        request.setAttribute("conthem", conThem);
        request.setAttribute("thongke", thongKe);
        request.setAttribute("sizethem", sizeThem);
        request.setAttribute("tatcasize", TAT_CA_SIZE);
        request.getRequestDispatcher("/view/quanlysize.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // FIX: trang admin phải đăng nhập admin mới được vào/thao tác.
        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
            return;
        }

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();

        String action = request.getParameter("action");
        String magoc = request.getParameter("magoc");

        // FIX: thiếu mã gốc thì không có sản phẩm nào để thao tác (trước đây
        // redirect sang "quanlysizeservlet?magoc=null").
        if (magoc == null || magoc.trim().isEmpty()) {
            session.setAttribute("error", "Thiếu mã sản phẩm!");
            response.sendRedirect("nguoibanservlet");
            return;
        }

        try {
            if ("add".equals(action)) {
                // Thêm 1 size mới cho sản phẩm đang xem (thừa hưởng tên/ảnh/giá/danh
                // mục/trạng thái/ngày bán từ dòng đại diện, chỉ cần chọn size + số lượng).
                String kichco = request.getParameter("kichco");
                String soluongStr = request.getParameter("soluong");
                int soluong = 0;
                if (soluongStr != null && !soluongStr.trim().isEmpty()) {
                    try {
                        soluong = Integer.parseInt(soluongStr.trim());
                    } catch (NumberFormatException ignored) {
                    }
                }
                if (soluong < 0) {
                    soluong = 0;
                }

                if (kichco == null || kichco.trim().isEmpty()) {
                    session.setAttribute("error", "Vui lòng chọn size cần thêm!");
                } else {
                    nhomsanpham dt = dao.layNhomTheoMaGoc(magoc);

                    String maMoi = magoc + "-" + kichco;
                    if (dao.check(maMoi)) {
                        session.setAttribute("error", "Size \"" + kichco + "\" đã tồn tại cho sản phẩm này!");
                    } else if (dt != null) {
                        // Số lượng không được vượt phiếu nhập; giá không được thấp hơn giá nhập.
                        GioiHanNhapHang.kiemTraCoPhieu(maMoi);   // size phải có trên phiếu nhập
                        GioiHanNhapHang.kiemTraSoLuong(maMoi, 0, soluong);
                        GioiHanNhapHang.kiemTraGia(maMoi, dt.getGiasanpham());
                        nguoiban spMoi = new nguoiban(maMoi, magoc, dt.getTensanpham(), dt.getHinhanh(), soluong,
                                kichco, dt.getGiasanpham(), dt.getNgayban(), dt.getTrangthai(), dt.getDanhmuc());
                        dao.them(spMoi);
                        session.setAttribute("success", "Thêm size \"" + kichco + "\" thành công!");
                    }
                }
            } else if ("update".equals(action)) {
                // Sửa số lượng / giá riêng của 1 size cụ thể (không đụng đến size khác).
                String masanpham = request.getParameter("masanpham");
                String soluongStr = request.getParameter("soluong");
                String giaStr = request.getParameter("giasanpham");

                nguoiban spCu = dao.layTheoMa(masanpham);
                if (spCu == null) {
                    session.setAttribute("error", "Không tìm thấy size cần sửa!");
                } else {
                    int soluongMoi = spCu.getSoluongsanpham();
                    if (soluongStr != null && !soluongStr.trim().isEmpty()) {
                        try {
                            soluongMoi = Integer.parseInt(soluongStr.trim());
                            if (soluongMoi < 0) {
                                soluongMoi = 0;
                            }
                        } catch (NumberFormatException ignored) {
                        }
                    }
                    int giaMoi = spCu.getGiasanpham();
                    if (giaStr != null && !giaStr.trim().isEmpty()) {
                        try {
                            giaMoi = Integer.parseInt(giaStr.replaceAll("\\D", ""));
                        } catch (NumberFormatException ignored) {
                        }
                    }

                    // Số lượng không được vượt phiếu nhập; giá không được thấp hơn giá nhập.
                    GioiHanNhapHang.kiemTraSoLuong(masanpham, spCu.getSoluongsanpham(), soluongMoi);
                    GioiHanNhapHang.kiemTraGia(masanpham, giaMoi);

                    nguoiban spCapNhat = new nguoiban(masanpham, spCu.getMagoc(), spCu.getTensanpham(), spCu.getHinhanh(),
                            soluongMoi, spCu.getKichco(), giaMoi, spCu.getNgayban(), spCu.getTrangthai(), spCu.getDanhmuc());
                    dao.sua(spCapNhat);

                    // Kho hàng lấy từ phiếu nhập nên KHÔNG ghi gì vào kho ở đây; số lượng đã bị chặn <= tồn kho.
                    session.setAttribute("success", "Cập nhật size \"" + spCu.getKichco() + "\" thành công!");
                }
            } else if ("delete".equals(action)) {
                // Xoá 1 size riêng lẻ. Nếu đây là size CUỐI CÙNG của sản phẩm thì
                // xoá xong sẽ không còn dòng nào để gộp -> quay lại trang danh sách.
                String masanpham = request.getParameter("masanpham");
                dao.xoa(masanpham);
                session.setAttribute("success", "Xoá size thành công!");

                ArrayList<nguoiban> conLai = dao.layTheoMaGoc(magoc);
                if (conLai.isEmpty()) {
                    response.sendRedirect("nguoibanservlet");
                    return;
                }
            }
        } catch (IllegalArgumentException e) {
            // Câu báo lỗi tự viết (vượt giới hạn phiếu nhập...) -> hiện thẳng cho người dùng.
            session.setAttribute("error", e.getMessage());
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("error", "Có lỗi xảy ra, vui lòng thử lại.");
        }

        // FIX: mã hoá magoc (có thể chứa khoảng trắng/ký tự tiếng Việt/&...) khi đưa lên URL.
        response.sendRedirect("quanlysizeservlet?magoc=" + java.net.URLEncoder.encode(magoc, "UTF-8"));
    }
}
