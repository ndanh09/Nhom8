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
import model.nguoidung;
import modeldao.GioHangDAO;
import modeldao.nguoidungdao;

@WebServlet(name = "ChiTietSanPhamServlet", urlPatterns = {"/chitietsanpham"})
public class ChiTietSanPhamServlet extends HttpServlet {

    nguoidungdao dao = new nguoidungdao();
    GioHangDAO ghDAO = new GioHangDAO();

    // Gom danh sách sản phẩm về 1 dòng đại diện / 1 tên sản phẩm,
    // dùng cho ô tìm kiếm gợi ý sang trang Sản phẩm (giống nguoidungservlet).
    private ArrayList<nguoidung> gomTheoTenSanPham(ArrayList<nguoidung> dsGoc) {
        LinkedHashMap<String, nguoidung> unique = new LinkedHashMap<>();
        for (nguoidung sp : dsGoc) {
            if (!unique.containsKey(sp.getTensanpham())) {
                unique.put(sp.getTensanpham(), sp);
            }
        }
        return new ArrayList<>(unique.values());
    }

    // Sản phẩm CÙNG DANH MỤC với sản phẩm đang xem: Áo CLB gợi ý Áo CLB, Áo ĐTQG gợi ý Áo ĐTQG,
    // Áo Retro ĐTQG & CLB gợi ý Áo Retro ĐTQG & CLB (so sánh đúng tên danh mục, không phân biệt hoa/thường).
    // - Loại chính sản phẩm đang xem (so theo tên, vì mỗi size là 1 dòng riêng trong DB).
    // - Bỏ sản phẩm ngừng bán; mỗi tên sản phẩm chỉ hiện 1 lần (ưu tiên size còn hàng).
    // - Lấy tối đa "gioiHan" sản phẩm (grid 4 cột nên để 4). Không bù sản phẩm khác danh mục cho đủ số.
    private ArrayList<nguoidung> layCungDanhMuc(ArrayList<nguoidung> tatCa, nguoidung hienTai, int gioiHan) {
        ArrayList<nguoidung> kq = new ArrayList<>();
        String dm = hienTai.getDanhmuc();
        if (dm == null || dm.trim().isEmpty()) {
            return kq;
        }
        LinkedHashMap<String, nguoidung> theoTen = new LinkedHashMap<>();
        for (nguoidung sp : tatCa) {
            if (sp.getDanhmuc() == null || !dm.trim().equalsIgnoreCase(sp.getDanhmuc().trim())) {
                continue;
            }
            if (sp.getTensanpham() == null || sp.getTensanpham().equals(hienTai.getTensanpham())) {
                continue;
            }
            if (!"1".equals(sp.getTrangthai())) {
                continue;
            }
            nguoidung daCo = theoTen.get(sp.getTensanpham());
            if (daCo == null || (daCo.getSoluongsanpham() <= 0 && sp.getSoluongsanpham() > 0)) {
                theoTen.put(sp.getTensanpham(), sp);
            }
        }
        for (nguoidung sp : theoTen.values()) {
            kq.add(sp);
            if (kq.size() >= gioiHan) {
                break;
            }
        }
        return kq;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String ma = request.getParameter("ma");

        if (ma == null || ma.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/nguoidungservlet");
            return;
        }

        // Sản phẩm đang được xem (theo mã / theo size đang chọn)
        nguoidung sp = dao.layTheoMa(ma);

        if (sp == null) {
            response.sendRedirect(request.getContextPath() + "/nguoidungservlet");
            return;
        }

        // Phụ kiện không có size nên có trang chi tiết riêng (/chitietphukien). Chuyển hướng ở đây để
        // mọi liên kết cũ (giỏ hàng, đơn hàng...) trỏ tới /chitietsanpham?ma=... vẫn mở đúng trang.
        if (modeldao.PhuKienDAO.DANH_MUC.equalsIgnoreCase(sp.getDanhmuc() == null ? "" : sp.getDanhmuc().trim())) {
            String madonhang = request.getParameter("madonhang");
            String sao = request.getParameter("sao");
            response.sendRedirect(request.getContextPath() + "/chitietphukien?ma="
                    + java.net.URLEncoder.encode(ma, java.nio.charset.StandardCharsets.UTF_8)
                    + (madonhang == null || madonhang.trim().isEmpty() ? ""
                    : "&madonhang=" + java.net.URLEncoder.encode(madonhang.trim(), java.nio.charset.StandardCharsets.UTF_8))
                    + (sao == null || sao.trim().isEmpty() ? ""
                    : "&sao=" + java.net.URLEncoder.encode(sao.trim(), java.nio.charset.StandardCharsets.UTF_8)));
            return;
        }

        // Danh sách các biến thể (size) khác nhau của cùng sản phẩm này
        ArrayList<nguoidung> dsSize = dao.layTheoTen(sp.getTensanpham());

        StringBuilder variantsJson = new StringBuilder("[");
        for (int i = 0; i < dsSize.size(); i++) {
            nguoidung variant = dsSize.get(i);
            if (i > 0) {
                variantsJson.append(',');
            }
            variantsJson.append("{\"ma\":").append(util.JsonLiteral.quote(variant.getMasanpham()))
                    .append(",\"kichco\":").append(util.JsonLiteral.quote(variant.getKichco()))
                    .append(",\"gia\":").append(variant.getGiasanpham())
                    .append(",\"giagoc\":").append(variant.getGiagoc())
                    .append(",\"pt\":").append(variant.getPhantramflash())
                    .append(",\"conlai\":").append(variant.getConlaiflash())
                    .append(",\"giay\":").append(variant.getFlashgiay())
                    .append(",\"soluong\":").append(variant.getSoluongsanpham())
                    .append(",\"trangthai\":").append(util.JsonLiteral.quote(variant.getTrangthai()))
                    .append(",\"hinhanh\":").append(util.JsonLiteral.quote(
                            variant.getHinhanh() == null || variant.getHinhanh().isEmpty()
                                    ? "default-prod.png" : variant.getHinhanh()))
                    .append('}');
        }
        variantsJson.append(']');

        request.setAttribute("sp", sp);
        request.setAttribute("dsSize", dsSize);
        request.setAttribute("dsKieuIn", new modeldao.InAnDAO().layKieuDangBan());
        request.setAttribute("variantsJson", variantsJson.toString());
        request.setAttribute("currentMaJson", util.JsonLiteral.quote(sp.getMasanpham()));
        request.setAttribute("fallbackImageJson", util.JsonLiteral.quote(
                sp.getHinhanh() == null || sp.getHinhanh().isEmpty() ? "default-prod.png" : sp.getHinhanh()));
        request.setAttribute("contextPathJson", util.JsonLiteral.quote(request.getContextPath()));

        // Toàn bộ danh sách sản phẩm (bên trang nguoidung) để ô tìm kiếm
        // gợi ý theo sản phẩm toàn hệ thống.
        ArrayList<nguoidung> tatCa = dao.sp();
        ArrayList<nguoidung> listsp = gomTheoTenSanPham(tatCa);

        // Sản phẩm cùng danh mục (hiện ở cuối trang chi tiết)
        request.setAttribute("dsCungLoai", layCungDanhMuc(tatCa, sp, 4));

        request.setAttribute("listsp", listsp);

        // Số lượng sản phẩm trong giỏ hàng, để badge giỏ hàng ở header luôn
        // hiển thị đúng số thật, đồng bộ với các trang khác.
        HttpSession session = request.getSession();
        String maKH = (String) session.getAttribute("email");
        int cartCount = (maKH == null || maKH.trim().isEmpty()) ? 0 : ghDAO.countCart(maKH);
        request.setAttribute("cartCount", cartCount);

        // Mục "Đánh giá & nhận xét": điểm trung bình, phân bố sao, danh sách (lọc theo ?sao=1..5)
        // và trạng thái nút "Viết đánh giá". Chỉ lấy đánh giá đang hiển thị.
        DanhGiaServlet.napDanhGiaSanPham(request, ma, request.getParameter("sao"));

        request.getRequestDispatcher("view/chitietsanpham.jsp")
                .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }

    @Override
    public String getServletInfo() {
        return "Servlet xem chi tiết sản phẩm";
    }
}
