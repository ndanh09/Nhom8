package NguyenXuanLoc.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import java.io.IOException;
import modeldao.DoiTraDAO;
import util.ImageStorage;

// Khách đính kèm ảnh sản phẩm lỗi nên form gửi dạng multipart (tối đa 10MB/ảnh)
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,
        maxFileSize = 1024 * 1024 * 10,
        maxRequestSize = 1024 * 1024 * 12
)
@WebServlet("/doitraservlet")
public class DoiTraServlet extends HttpServlet {

    private static final int DO_DAI_LY_DO_TOI_DA = 500;
    private static final int DO_DAI_MO_TA_TOI_THIEU = 10;
    private static final long DUNG_LUONG_ANH_TOI_DA = 5L * 1024 * 1024; // 5MB

    private final DoiTraDAO dao = new DoiTraDAO();

    private String layEmailKhach(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            return null;
        }
        Object email = session.getAttribute("email");
        return email == null ? null : email.toString();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = layEmailKhach(request);
        if (email == null || email.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/view/dangnhap.jsp");
            return;
        }

        HttpSession session = request.getSession();
        Object thongBao = session.getAttribute("doiTraThongBao");
        Object loi = session.getAttribute("doiTraLoi");
        session.removeAttribute("doiTraThongBao");
        session.removeAttribute("doiTraLoi");
        request.setAttribute("doiTraThongBao", thongBao);
        request.setAttribute("doiTraLoi", loi);

        request.setAttribute("dsLyDoLoi", DoiTraDAO.LY_DO_LOI);
        request.setAttribute("soNgayDoiTra", DoiTraDAO.SO_NGAY_DOI_TRA);
        request.setAttribute("dsCoTheTra", dao.layDongCoTheTra(email));
        request.setAttribute("dsYeuCau", dao.layCuaKhach(email));
        request.getRequestDispatcher("/view/doitra.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String email = layEmailKhach(request);
        if (email == null || email.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/view/dangnhap.jsp");
            return;
        }

        HttpSession session = request.getSession();

        int maTrangThai;
        try {
            maTrangThai = Integer.parseInt(request.getParameter("matrangthai"));
        } catch (NumberFormatException e) {
            session.setAttribute("doiTraLoi", "Sản phẩm không hợp lệ.");
            response.sendRedirect(request.getContextPath() + "/doitraservlet");
            return;
        }

        String lyDo = request.getParameter("lydo");
        String chiTiet = request.getParameter("chitiet");
        lyDo = lyDo == null ? "" : lyDo.trim();
        chiTiet = chiTiet == null ? "" : chiTiet.trim();

        // Chỉ nhận đổi trả khi sản phẩm LỖI: lý do phải nằm trong danh sách lỗi cho phép
        if (!DoiTraDAO.LY_DO_LOI.contains(lyDo)) {
            session.setAttribute("doiTraLoi", "Chỉ nhận đổi trả khi sản phẩm bị lỗi. Vui lòng chọn lỗi của sản phẩm.");
            response.sendRedirect(request.getContextPath() + "/doitraservlet");
            return;
        }
        if (chiTiet.length() < DO_DAI_MO_TA_TOI_THIEU) {
            session.setAttribute("doiTraLoi", "Vui lòng mô tả lỗi của sản phẩm (ít nhất " + DO_DAI_MO_TA_TOI_THIEU + " ký tự).");
            response.sendRedirect(request.getContextPath() + "/doitraservlet");
            return;
        }

        String hinhThuc = request.getParameter("hinhthuc");
        hinhThuc = DoiTraDAO.DOI_SAN_PHAM.equals(hinhThuc) ? DoiTraDAO.DOI_SAN_PHAM : DoiTraDAO.HOAN_TIEN;

        String noiDung = lyDo + ": " + chiTiet;
        if (noiDung.length() > DO_DAI_LY_DO_TOI_DA) {
            session.setAttribute("doiTraLoi", "Mô tả quá dài (tối đa " + DO_DAI_LY_DO_TOI_DA + " ký tự).");
            response.sendRedirect(request.getContextPath() + "/doitraservlet");
            return;
        }

        // Bắt buộc có ảnh sản phẩm lỗi để cửa hàng đối chiếu khi duyệt
        String tenAnh;
        try {
            Part anh = request.getPart("hinhanh");
            if (anh == null || anh.getSize() <= 0) {
                session.setAttribute("doiTraLoi", "Vui lòng đính kèm ảnh chụp sản phẩm bị lỗi.");
                response.sendRedirect(request.getContextPath() + "/doitraservlet");
                return;
            }
            String loaiFile = anh.getContentType();
            if (loaiFile == null || !loaiFile.toLowerCase().startsWith("image/")) {
                session.setAttribute("doiTraLoi", "File đính kèm phải là ảnh (png, jpg, jpeg, gif, webp).");
                response.sendRedirect(request.getContextPath() + "/doitraservlet");
                return;
            }
            if (anh.getSize() > DUNG_LUONG_ANH_TOI_DA) {
                session.setAttribute("doiTraLoi", "Ảnh quá lớn (tối đa 5MB). Vui lòng chọn ảnh nhỏ hơn.");
                response.sendRedirect(request.getContextPath() + "/doitraservlet");
                return;
            }
            tenAnh = ImageStorage.luuAnh(anh, "doitra_");
        } catch (IllegalArgumentException e) {
            session.setAttribute("doiTraLoi", e.getMessage());
            response.sendRedirect(request.getContextPath() + "/doitraservlet");
            return;
        } catch (IllegalStateException | ServletException e) {
            session.setAttribute("doiTraLoi", "Không đọc được ảnh tải lên. Vui lòng chọn lại ảnh.");
            response.sendRedirect(request.getContextPath() + "/doitraservlet");
            return;
        }

        int kq = dao.guiYeuCau(email, maTrangThai, noiDung, hinhThuc, tenAnh);
        if (kq != DoiTraDAO.OK) {
            // Không tạo được yêu cầu -> xóa ảnh vừa lưu để khỏi rác thư mục upload
            new java.io.File(ImageStorage.getUploadDir(), tenAnh).delete();
        }
        switch (kq) {
            case DoiTraDAO.OK:
                session.setAttribute("doiTraThongBao", DoiTraDAO.DOI_SAN_PHAM.equals(hinhThuc)
                        ? "Đã gửi yêu cầu đổi sản phẩm mới. Cửa hàng sẽ xem xét và phản hồi bạn."
                        : "Đã gửi yêu cầu hoàn tiền. Cửa hàng sẽ xem xét và phản hồi bạn.");
                break;
            case DoiTraDAO.DA_CO_YEU_CAU:
                session.setAttribute("doiTraLoi", "Sản phẩm này đã có yêu cầu trả hàng.");
                break;
            case DoiTraDAO.DON_BI_KHOA:
                session.setAttribute("doiTraLoi", "Đơn hàng đang bị khóa, vui lòng liên hệ cửa hàng.");
                break;
            case DoiTraDAO.HET_HAN:
                session.setAttribute("doiTraLoi", "Đã quá " + DoiTraDAO.SO_NGAY_DOI_TRA + " ngày kể từ khi nhận hàng nên không thể đổi trả.");
                break;
            case DoiTraDAO.HET_HANG:
                session.setAttribute("doiTraLoi", "Sản phẩm này hiện hết hàng nên chưa đổi được, bạn có thể chọn hoàn tiền.");
                break;
            case DoiTraDAO.KHONG_HOP_LE:
                session.setAttribute("doiTraLoi", "Chỉ sản phẩm đã nhận hàng của bạn mới được yêu cầu trả.");
                break;
            default:
                session.setAttribute("doiTraLoi", "Không gửi được yêu cầu, vui lòng thử lại.");
        }
        response.sendRedirect(request.getContextPath() + "/doitraservlet");
    }
}
