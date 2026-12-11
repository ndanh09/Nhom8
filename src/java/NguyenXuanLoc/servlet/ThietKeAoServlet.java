package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;
import model.NhomAoClb;
import model.ThietKeIn;
import modeldao.NhomAoClbDAO;
import modeldao.ThietKeInDAO;

/** Public catalog for active club shirt print designs. */
@WebServlet("/thietkeaoservlet")
public class ThietKeAoServlet extends HttpServlet {

    private final ThietKeInDAO dao = new ThietKeInDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<ThietKeIn> ds = dao.layDanhSachMauDangBan();
        request.setAttribute("dsMauThietKe", ds);

        // ĐẶT NHIỀU ÁO THEO CLB: áo CLB gom theo size + danh sách CLB (chỉ CLB nào có áo đang bán).
        ArrayList<NhomAoClb> dsNhomAo = new NhomAoClbDAO().layDanhSach(ds);
        Set<String> dsClb = new LinkedHashSet<>();
        for (NhomAoClb g : dsNhomAo) {
            if (!g.getClb().isEmpty()) {
                dsClb.add(g.getClb());
            }
        }
        request.setAttribute("dsNhomAo", dsNhomAo);
        request.setAttribute("dsClbCoAo", dsClb);
        request.getRequestDispatcher("/view/thietkeclb.jsp").forward(request, response);
    }
}
