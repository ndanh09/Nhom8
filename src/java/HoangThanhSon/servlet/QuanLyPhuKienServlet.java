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
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;
import model.PhuKien;
import modeldao.GioiHanNhapHang;
import modeldao.PhuKienDAO;
import util.AdminGuard;

/**
 * Trang quản lý phụ kiện (/quanlyphukien), nằm trong luồng Quản lý sản phẩm: chỉ vai trò QUANLY vào từ tab "Phụ kiện" của
 * trang Quản lý sản phẩm. Khách và các vai trò khác (ADMIN,
 * vận chuyển) chỉ thấy trang bán phụ kiện; vào địa chỉ này sẽ bị chuyển về trang chủ của vai trò đó.
 *
 * GET : danh sách + thẻ thống kê + lọc (q = từ khóa, loai, tt = 1 | saphet | 2 | 0).
 * POST: action = add | update | delete | status | restock.
 */
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024 * 2,
        maxFileSize = 1024 * 1024 * 10,
        maxRequestSize = 1024 * 1024 * 50
)
@WebServlet(name = "QuanLyPhuKienServlet", urlPatterns = {"/quanlyphukien"})
public class QuanLyPhuKienServlet extends HttpServlet {

    /** Gợi ý loại phụ kiện trong ô nhập (người quản lý vẫn gõ loại khác được). */
    private static final String[] LOAI_GOI_Y = {
        "Găng tay thủ môn", "Bóng", "Tất - Vớ", "Mũ - Nón", "Balo - Túi",
        "Băng đội trưởng", "Khăn cổ động", "Móc khóa - Lưu niệm", "Khác"
    };

    private static final int GIA_TOI_DA = 1_000_000_000;
    private static final int SO_LUONG_TOI_DA = 1_000_000;

    private final PhuKienDAO dao = new PhuKienDAO();

    // ------------------------------------------------------------ đọc dữ liệu form

    private static String lam(String s) {
        return s == null ? "" : s.trim();
    }

    private static String batBuoc(String s, String tenTruong, int toiDa) {
        String v = lam(s);
        if (v.isEmpty()) {
            throw new IllegalArgumentException("Vui lòng nhập " + tenTruong + "!");
        }
        if (v.length() > toiDa) {
            throw new IllegalArgumentException(tenTruong + " tối đa " + toiDa + " ký tự!");
        }
        return v;
    }

    private static String tuyChon(String s, String tenTruong, int toiDa) {
        String v = lam(s);
        if (v.length() > toiDa) {
            throw new IllegalArgumentException(tenTruong + " tối đa " + toiDa + " ký tự!");
        }
        return v;
    }

    private static int docGia(String s) {
        String so = s == null ? "" : s.replaceAll("\\D", "");
        if (so.isEmpty() || so.length() > 10) {
            throw new IllegalArgumentException("Giá bán không hợp lệ!");
        }
        long gia = Long.parseLong(so);
        if (gia <= 0) {
            throw new IllegalArgumentException("Giá bán phải lớn hơn 0!");
        }
        if (gia > GIA_TOI_DA) {
            throw new IllegalArgumentException("Giá bán quá lớn!");
        }
        return (int) gia;
    }

    private static int docSoLuong(String s, String tenTruong, boolean choPhepRong) {
        String so = s == null ? "" : s.trim();
        if (so.isEmpty()) {
            if (choPhepRong) {
                return 0;
            }
            throw new IllegalArgumentException("Vui lòng nhập " + tenTruong + "!");
        }
        try {
            int n = Integer.parseInt(so);
            if (n < 0 || n > SO_LUONG_TOI_DA) {
                throw new IllegalArgumentException(tenTruong + " phải từ 0 đến " + SO_LUONG_TOI_DA + "!");
            }
            return n;
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException(tenTruong + " không hợp lệ!");
        }
    }

    private static String docNgay(String s) {
        String v = lam(s);
        if (v.isEmpty()) {
            return LocalDate.now().toString();
        }
        try {
            return LocalDate.parse(v).toString();
        } catch (DateTimeParseException e) {
            throw new IllegalArgumentException("Ngày mở bán không hợp lệ!");
        }
    }

    // ------------------------------------------------------------ GET

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
            return;
        }
        String q = lam(request.getParameter("q"));
        String loai = lam(request.getParameter("loai"));
        String tt = lam(request.getParameter("tt"));

        List<PhuKien> ds = dao.layDanhSachQuanLy(q, loai, tt);

        // Gợi ý loại = loại mặc định + loại đang có trong DB (không trùng).
        Set<String> loaiGoiY = new LinkedHashSet<>();
        for (String l : LOAI_GOI_Y) {
            loaiGoiY.add(l);
        }
        List<String> loaiDangCo = dao.layDanhSachLoai(false);
        loaiGoiY.addAll(loaiDangCo);

        request.setAttribute("dsphukien", ds);
        request.setAttribute("dsLoaiGoiY", new ArrayList<>(loaiGoiY));
        request.setAttribute("dsLoaiDangCo", loaiDangCo);
        request.setAttribute("thongke", dao.thongKe());
        request.setAttribute("nguongSapHet", PhuKienDAO.NGUONG_SAP_HET);
        request.setAttribute("fq", q);
        request.setAttribute("floai", loai);
        request.setAttribute("ftt", tt);
        request.getRequestDispatcher("/view/quanlyphukien.jsp").forward(request, response);
    }

    // ------------------------------------------------------------ POST

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
            return;
        }
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        String action = lam(request.getParameter("action"));

        try {
            switch (action) {
                case "add":
                    themMoi(request, session);
                    break;
                case "update":
                    capNhat(request, session);
                    break;
                case "delete":
                    xoa(request, session);
                    break;
                case "status":
                    doiTrangThai(request, session);
                    break;
                case "restock":
                    nhapThem(request, session);
                    break;
                default:
                    session.setAttribute("error", "Thao tác không hợp lệ!");
            }
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("error", (e instanceof IllegalArgumentException)
                    ? e.getMessage() : "Có lỗi xảy ra, vui lòng thử lại.");
        }
        response.sendRedirect(request.getContextPath() + "/quanlyphukien");
    }

    private String luuAnh(HttpServletRequest request, String anhHienTai) throws IOException, ServletException {
        Part part = request.getPart("hinhanh");
        if (part != null && part.getSize() > 0) {
            return util.ImageStorage.luuAnh(part, "pk_");
        }
        return anhHienTai;
    }

    private void themMoi(HttpServletRequest request, HttpSession session) throws IOException, ServletException {
        String ma = lam(request.getParameter("masanpham"));
        if (ma.isEmpty()) {
            ma = dao.taoMaMoi();
        }
        if (!ma.matches("[A-Za-z0-9_-]{1,50}")) {
            throw new IllegalArgumentException("Mã chỉ gồm chữ không dấu, số, dấu - hoặc _ (tối đa 50 ký tự)!");
        }
        if (dao.tonTaiMa(ma)) {
            throw new IllegalArgumentException("Mã \"" + ma + "\" đã tồn tại!");
        }
        String ten = batBuoc(request.getParameter("tensanpham"), "tên phụ kiện", 100);
        String loai = batBuoc(request.getParameter("loai"), "loại phụ kiện", 100);
        String hang = tuyChon(request.getParameter("thuonghieu"), "Thương hiệu", 100);
        String mota = tuyChon(request.getParameter("mota"), "Mô tả", 1000);
        int gia = docGia(request.getParameter("giasanpham"));
        int soLuong = docSoLuong(request.getParameter("soluongsanpham"), "số lượng", true);
        // Số lượng không được vượt phiếu nhập; giá không được thấp hơn giá nhập.
        GioiHanNhapHang.kiemTraSoLuong(ma, 0, soLuong);
        GioiHanNhapHang.kiemTraGia(ma, gia);
        String ngay = docNgay(request.getParameter("ngayban"));
        boolean ngungBan = "0".equals(request.getParameter("trangthai"));

        String anh = luuAnh(request, "default.png");

        PhuKien p = new PhuKien();
        p.setMasanpham(ma);
        p.setTensanpham(ten);
        p.setHinhanh(anh);
        p.setSoluongsanpham(soLuong);
        p.setGiasanpham(gia);
        p.setNgayban(ngay);
        p.setTrangthai(PhuKienDAO.tinhTrangThai(ngungBan, soLuong));
        p.setLoai(loai);
        p.setThuonghieu(hang);
        p.setMota(mota);

        if (dao.them(p)) {
            session.setAttribute("success", "Đã thêm phụ kiện \"" + ten + "\" (mã " + ma + ").");
        } else {
            session.setAttribute("error", "Không lưu được phụ kiện, vui lòng thử lại.");
        }
    }

    private void capNhat(HttpServletRequest request, HttpSession session) throws IOException, ServletException {
        String ma = lam(request.getParameter("masanpham"));
        PhuKien cu = dao.layTheoMa(ma);
        if (cu == null) {
            throw new IllegalArgumentException("Không tìm thấy phụ kiện \"" + ma + "\"!");
        }
        String ten = batBuoc(request.getParameter("tensanpham"), "tên phụ kiện", 100);
        String loai = batBuoc(request.getParameter("loai"), "loại phụ kiện", 100);
        String hang = tuyChon(request.getParameter("thuonghieu"), "Thương hiệu", 100);
        String mota = tuyChon(request.getParameter("mota"), "Mô tả", 1000);
        int gia = docGia(request.getParameter("giasanpham"));
        GioiHanNhapHang.kiemTraGia(ma, gia);   // giá bán không được thấp hơn giá nhập trên phiếu
        String ngay = docNgay(request.getParameter("ngayban"));
        boolean ngungBan = "0".equals(request.getParameter("trangthai"));

        String anh = luuAnh(request, cu.getHinhanh());

        PhuKien p = new PhuKien();
        p.setMasanpham(ma);
        p.setTensanpham(ten);
        p.setHinhanh(anh);
        p.setGiasanpham(gia);
        p.setNgayban(ngay);
        p.setTrangthai(PhuKienDAO.tinhTrangThai(ngungBan, cu.getSoluongsanpham()));
        p.setLoai(loai);
        p.setThuonghieu(hang);
        p.setMota(mota);

        if (dao.sua(p)) {
            session.setAttribute("success", "Đã cập nhật phụ kiện \"" + ten + "\".");
        } else {
            session.setAttribute("error", "Không cập nhật được phụ kiện, vui lòng thử lại.");
        }
    }

    private void xoa(HttpServletRequest request, HttpSession session) {
        String ma = lam(request.getParameter("masanpham"));
        int kq = dao.xoa(ma);
        if (kq == 1) {
            session.setAttribute("success", "Đã xóa phụ kiện " + ma + ".");
        } else if (kq == -1) {
            session.setAttribute("error", "Phụ kiện " + ma + " đã có trong đơn hàng nên không thể xóa "
                    + "(sẽ mất lịch sử đơn). Hãy bấm \"Ngừng bán\" thay vì xóa.");
        } else {
            session.setAttribute("error", "Không xóa được phụ kiện " + ma + ".");
        }
    }

    private void doiTrangThai(HttpServletRequest request, HttpSession session) {
        String ma = lam(request.getParameter("masanpham"));
        boolean ngungBan = "1".equals(request.getParameter("ngungban"));
        if (dao.doiTrangThai(ma, ngungBan)) {
            session.setAttribute("success", ngungBan
                    ? "Đã ngừng bán phụ kiện " + ma + "."
                    : "Đã mở bán lại phụ kiện " + ma + ".");
        } else {
            session.setAttribute("error", "Không đổi được trạng thái phụ kiện " + ma + ".");
        }
    }

    private void nhapThem(HttpServletRequest request, HttpSession session) {
        String ma = lam(request.getParameter("masanpham"));
        int soLuong = docSoLuong(request.getParameter("soluong"), "số lượng nhập thêm", false);
        if (soLuong <= 0) {
            throw new IllegalArgumentException("Số lượng nhập thêm phải lớn hơn 0!");
        }
        PhuKien hienTai = dao.layTheoMa(ma);
        if (hienTai != null) {
            // Nhập thêm không được làm tồn vượt tổng số đã ghi trên phiếu nhập hàng.
            GioiHanNhapHang.kiemTraSoLuong(ma, hienTai.getSoluongsanpham(), hienTai.getSoluongsanpham() + soLuong);
        }
        String ncc = tuyChon(request.getParameter("nhacungcap"), "Nhà cung cấp", 100);
        if (dao.nhapThem(ma, soLuong, ncc)) {
            session.setAttribute("success", "Đã nhập thêm " + soLuong + " cho phụ kiện " + ma + ".");
        } else {
            session.setAttribute("error", "Không nhập thêm được cho phụ kiện " + ma + ".");
        }
    }

    @Override
    public String getServletInfo() {
        return "Quản lý phụ kiện";
    }
}
