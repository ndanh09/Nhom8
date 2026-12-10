package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;
import java.util.Locale;
import model.ThietKeIn;
import modeldao.ThietKeInDAO;
import util.AdminGuard;

@WebServlet("/quanlythietkeservlet")
public class QuanLyThietKeServlet extends HttpServlet {

    private static final int GIA_IN_TOI_DA = 10000000;

    private final ThietKeInDAO dao = new ThietKeInDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
            return;
        }

        HttpSession session = request.getSession();
        request.setAttribute("tkThongBao", session.getAttribute("tkThongBao"));
        request.setAttribute("tkLoi", session.getAttribute("tkLoi"));
        session.removeAttribute("tkThongBao");
        session.removeAttribute("tkLoi");

        String q = request.getParameter("q");
        String clb = request.getParameter("clb");
        String tt = request.getParameter("tt");
        q = q == null ? "" : q.trim();
        clb = clb == null ? "" : clb.trim();
        tt = tt == null ? "" : tt.trim();

        ThietKeIn dangSua = null;
        String edit = request.getParameter("edit");
        if (edit != null && !edit.isEmpty()) {
            try {
                dangSua = dao.layTheoId(Integer.parseInt(edit));
            } catch (NumberFormatException e) {
                dangSua = null;
            }
        }

        List<ThietKeIn> ds = dao.tim(q, clb, tt);
        request.setAttribute("dsThietKe", ds);
        request.setAttribute("dsClb", dao.layDanhSachClb());
        request.setAttribute("tongSo", ds.size());
        request.setAttribute("q", q);
        request.setAttribute("clb", clb);
        request.setAttribute("tt", tt);
        request.setAttribute("dangSua", dangSua);
        request.getRequestDispatcher("/view/quanlythietke.jsp").forward(request, response);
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
        String quayLai = request.getContextPath() + "/quanlythietkeservlet";

        if ("xoa".equals(action) || "doitrangthai".equals(action)) {
            int id;
            try {
                id = Integer.parseInt(request.getParameter("id"));
            } catch (NumberFormatException e) {
                session.setAttribute("tkLoi", "Thiết kế không hợp lệ.");
                response.sendRedirect(quayLai);
                return;
            }
            if ("xoa".equals(action)) {
                if (dao.xoa(id)) {
                    session.setAttribute("tkThongBao", "Đã xóa thiết kế #" + id + ".");
                } else {
                    session.setAttribute("tkLoi", "Thiết kế #" + id + " không còn tồn tại.");
                }
            } else {
                if (dao.doiTrangThai(id)) {
                    session.setAttribute("tkThongBao", "Đã đổi trạng thái thiết kế #" + id + ".");
                } else {
                    session.setAttribute("tkLoi", "Thiết kế #" + id + " không còn tồn tại.");
                }
            }
            response.sendRedirect(quayLai);
            return;
        }

        if (!"them".equals(action) && !"sua".equals(action)) {
            response.sendRedirect(quayLai);
            return;
        }

        String clb = tham(request, "clb");
        String ten = tham(request, "tencauthu").toUpperCase(Locale.ROOT);
        String mua = tham(request, "mua");
        String mauAo = mauHex(tham(request, "mauao"), "#C8102E");
        String mauChu = mauHex(tham(request, "mauchu"), "#FFFFFF");
        String soAoStr = tham(request, "soao");
        String giaStr = tham(request, "giain");
        String trangThai = tham(request, "trangthai");

        String loi = null;
        int soAo = 0;
        int giaIn = 0;
        if (clb.isEmpty() || clb.length() > 100) {
            loi = "Vui lòng nhập tên CLB (tối đa 100 ký tự).";
        } else if (ten.isEmpty() || ten.length() > modeldao.InAnDAO.TEN_TOI_DA) {
            loi = "Vui lòng nhập tên cầu thủ in trên áo (tối đa " + modeldao.InAnDAO.TEN_TOI_DA + " ký tự).";
        } else if (mua.isEmpty() || mua.length() > 20) {
            loi = "Vui lòng nhập mùa giải, ví dụ 2026-2027.";
        } else {
            try {
                soAo = Integer.parseInt(soAoStr);
                if (soAo < 0 || soAo > 99) {
                    loi = "Số áo phải từ 0 đến 99.";
                }
            } catch (NumberFormatException e) {
                loi = "Số áo không hợp lệ.";
            }
            if (loi == null) {
                try {
                    giaIn = giaStr.isEmpty() ? 0 : Integer.parseInt(giaStr);
                    if (giaIn < 0 || giaIn > GIA_IN_TOI_DA) {
                        loi = "Giá in thêm phải từ 0 đến " + GIA_IN_TOI_DA + ".";
                    }
                } catch (NumberFormatException e) {
                    loi = "Giá in thêm không hợp lệ.";
                }
            }
        }
        if (loi == null && !ThietKeInDAO.DANG_BAN.equals(trangThai) && !ThietKeInDAO.NGUNG_BAN.equals(trangThai)) {
            trangThai = ThietKeInDAO.DANG_BAN;
        }

        ThietKeIn t = new ThietKeIn();
        t.setClb(clb);
        t.setTencauthu(ten);
        t.setSoao(soAo);
        t.setMua(mua);
        t.setMauAo(mauAo);
        t.setMauChu(mauChu);
        t.setGiain(giaIn);
        t.setTrangthai(trangThai);

        if (loi != null) {
            session.setAttribute("tkLoi", loi);
            response.sendRedirect(quayLai + ("sua".equals(action) ? "?edit=" + tham(request, "id") : ""));
            return;
        }

        int kq;
        if ("sua".equals(action)) {
            try {
                t.setId(Integer.parseInt(request.getParameter("id")));
            } catch (NumberFormatException e) {
                session.setAttribute("tkLoi", "Thiết kế không hợp lệ.");
                response.sendRedirect(quayLai);
                return;
            }
            kq = dao.capNhat(t);
        } else {
            kq = dao.them(t);
        }

        switch (kq) {
            case ThietKeInDAO.OK:
                session.setAttribute("tkThongBao", ("sua".equals(action) ? "Đã cập nhật" : "Đã thêm")
                        + " thiết kế: " + clb + " - " + ten + " số " + soAo + ".");
                break;
            case ThietKeInDAO.TRUNG:
                session.setAttribute("tkLoi", "CLB " + clb + " mùa " + mua + " đã có thiết kế số áo " + soAo + ".");
                response.sendRedirect(quayLai + ("sua".equals(action) ? "?edit=" + tham(request, "id") : ""));
                return;
            case ThietKeInDAO.KHONG_TON_TAI:
                session.setAttribute("tkLoi", "Thiết kế không còn tồn tại.");
                break;
            default:
                session.setAttribute("tkLoi", "Lỗi hệ thống, vui lòng thử lại.");
        }
        response.sendRedirect(quayLai);
    }

    private String tham(HttpServletRequest request, String ten) {
        String v = request.getParameter(ten);
        return v == null ? "" : v.trim();
    }

    private String mauHex(String mau, String macDinh) {
        return mau.matches("#[0-9a-fA-F]{6}") ? mau.toUpperCase(Locale.ROOT) : macDinh;
    }
}
