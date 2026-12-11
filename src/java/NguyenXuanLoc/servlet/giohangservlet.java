package NguyenXuanLoc.servlet;

import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Set;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import model.GioHang;
import model.MaGiamGiaVanChuyen;
import model.PhieuGiamGia;
import model.nguoidung;

import modeldao.FlashSaleDAO;
import modeldao.GioHangDAO;
import modeldao.MaVanChuyenDAO;
import modeldao.PhieuGiamGiaDAO;
import modeldao.nguoidungdao;


@WebServlet(name = "giohangservlet", urlPatterns = {"/giohangservlet"})
public class giohangservlet extends HttpServlet {

    private GioHangDAO ghDAO = new GioHangDAO();
    private FlashSaleDAO flashDAO = new FlashSaleDAO();   // FLASH SALE
    private PhieuGiamGiaDAO pggDAO = new PhieuGiamGiaDAO();
    private MaVanChuyenDAO mvDAO = new MaVanChuyenDAO();   // MÃ GIẢM GIÁ VẬN CHUYỂN (Lương Đức Anh)
    private modeldao.QuaTangKemDAO quaTangDAO = new modeldao.QuaTangKemDAO();
    private nguoidungdao spDAO = new nguoidungdao();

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

    // ================== TÍCH CHỌN SẢN PHẨM ĐỂ THANH TOÁN ==================
    // FIX: Trước đây giỏ hàng không có khái niệm "chọn sản phẩm", mọi thao
    // tác (áp mã giảm giá, thanh toán) đều tính/trên TOÀN BỘ giỏ hàng. Nay
    // thêm session "selectedCartIds" (Set<Integer> các magiohang đang được
    // tích chọn) để khách có thể chỉ chọn 1 phần sản phẩm trong giỏ (vd giỏ
    // có 8 sp, chỉ tích 4 sp) rồi áp mã giảm giá / thanh toán CHỈ trên 4 sp
    // đã chọn đó, các sản phẩm không chọn vẫn nằm nguyên trong giỏ.
    //
    // Mặc định lần đầu (chưa từng tích gì) coi như TẤT CẢ sản phẩm đang có
    // trong giỏ đều được chọn, giữ đúng hành vi cũ (giữ tương thích ngược).
    @SuppressWarnings("unchecked")
    private Set<Integer> getSelectedIds(HttpSession session, ArrayList<GioHang> listCart) {

        Set<Integer> selectedIds = (Set<Integer>) session.getAttribute("selectedCartIds");

        if (selectedIds == null) {

            selectedIds = new HashSet<>();

            for (GioHang item : listCart) {
                selectedIds.add(item.getMagiohang());
            }

            session.setAttribute("selectedCartIds", selectedIds);
        }

        return selectedIds;
    }

    // ================== BẢNG CHỌN VOUCHER NGAY TRONG GIỎ (giống Shopee) ==================
    // Tổng tiền hàng của các sản phẩm ĐANG ĐƯỢC TÍCH CHỌN (cùng cách tính với doGet / checkout).
    private int tongTienDaChon(String makhachhang, HttpSession session) {
        ArrayList<GioHang> listCart = ghDAO.getDanhSachGioHang(makhachhang);
        Set<Integer> selectedIds = getSelectedIds(session, listCart);
        int tong = 0;
        for (GioHang item : listCart) {
            if (selectedIds.contains(item.getMagiohang())) {
                tong += item.getGiaban() * item.getSoluong();
            }
        }
        return tong;
    }

    // Tiền hàng sau mã giảm giá sản phẩm (không âm). pgg = null -> không có mã.
    private int tienSauPhieu(int tong, PhieuGiamGia pgg) {
        int giam = pgg == null ? 0 : pggDAO.tinhTienGiam(pgg, tong);
        return Math.max(0, tong - giam);
    }

    private static String vnd(int n) {
        return String.format(java.util.Locale.forLanguageTag("vi-VN"), "%,d", n) + "đ";
    }

    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();

        String makhachhang = (String) session.getAttribute("email");

        if (makhachhang == null || makhachhang.trim().isEmpty()) {
            // FIX: trước đây redirect tới /dangnhap.jsp (không tồn tại -> 404), trang đúng nằm trong /view/.
            response.sendRedirect(request.getContextPath() + "/view/dangnhap.jsp");
            return;
        }

        // FLASH SALE: đưa giá từng dòng trong giỏ về đúng giá hiện tại (Flash Sale vừa bắt đầu / đã kết thúc / hết suất).
        if (flashDAO.dongBoGiaGioHang(makhachhang) > 0) {
            toastInfo(request, "Giá một số sản phẩm trong giỏ đã được cập nhật theo chương trình Flash Sale hiện tại.");
        }

        ArrayList<GioHang> listCart = ghDAO.getDanhSachGioHang(makhachhang);

        // FIX: với mỗi dòng trong giỏ, tra đúng danh sách size mà sản phẩm
        // đó (theo tensanpham) đang có trong bảng nguoidung -> đổ vào dropdown
        // size ở giỏ hàng, thay vì hardcode cứng S/M/L/XL cho mọi sản phẩm.
        Map<Integer, ArrayList<String>> sizeMap = new HashMap<>();

        for (GioHang item : listCart) {

            String tensanpham = item.getTensanpham();

            if (tensanpham != null && !sizeMap.containsKey(item.getMagiohang())) {
                sizeMap.put(item.getMagiohang(), ghDAO.layDanhSachSizeTheoTen(tensanpham));
            }
        }

        request.setAttribute("sizeMap", sizeMap);
        // IN ÁO THEO YÊU CẦU (không bắt buộc): các kiểu in đang bán để khách chọn ngay trong giỏ hàng.
        request.setAttribute("dsKieuIn", new modeldao.InAnDAO().layKieuDangBan());
        // LOẠI ÁO: dự phòng / thủ môn / đội trưởng / ban huấn luyện / không in (cấu hình ở bảng loaiao)
        request.setAttribute("dsLoaiAo", new modeldao.LoaiAoDAO().layDangBan());
        request.setAttribute("dsMauThietKeClb", new modeldao.ThietKeInDAO().layDanhSachMauDangBan());
        // Phụ kiện không in được tên / số -> JSP ẩn khung in ở các dòng này.
        java.util.Set<String> maPhuKien = ghDAO.layMaPhuKien();
        Map<Integer, Boolean> khongInMap = new HashMap<>();
        for (GioHang it : listCart) {
            khongInMap.put(it.getMagiohang(), maPhuKien.contains(it.getMasanpham()));
        }
        request.setAttribute("khongInMap", khongInMap);

        // Toàn bộ danh sách sản phẩm (bên trang nguoidung) để ô tìm kiếm
        // gợi ý theo sản phẩm toàn hệ thống, không chỉ sản phẩm trong giỏ.
        ArrayList<nguoidung> listsp = gomTheoTenSanPham(spDAO.sp());
        request.setAttribute("listsp", listsp);

        // FIX: Khi khách bấm "Dùng ngay" ở trang Mã giảm giá, KHÔNG áp
        // dụng mã luôn (trước đây bấm phát là áp dụng ngay trên toàn bộ
        // giỏ, khách không kịp chọn sản phẩm muốn dùng mã). Thay vào đó,
        // chỉ điền sẵn mã vào ô nhập ở giỏ hàng, khách phải tự tích chọn
        // sản phẩm rồi bấm "ÁP DỤNG" ở đây mới thực sự áp dụng mã.
        String prefillMa = request.getParameter("magiamgia");

        if (prefillMa != null && !prefillMa.trim().isEmpty()) {

            request.setAttribute("prefillMaGiamGia", prefillMa.trim());

            toastInfo(request, "Đã điền mã \"" + prefillMa.trim()
                    + "\". Hãy tích chọn sản phẩm bạn muốn áp dụng rồi bấm ÁP DỤNG.");
        }

        // Loại bỏ những magiohang đã chọn trước đó nhưng sản phẩm không còn
        // trong giỏ nữa (ví dụ vừa bị xoá), tránh selectedCartIds "rác".
        Set<Integer> selectedIds = getSelectedIds(session, listCart);

        Set<Integer> stillInCart = new HashSet<>();
        for (GioHang item : listCart) {
            stillInCart.add(item.getMagiohang());
        }
        selectedIds.retainAll(stillInCart);
        session.setAttribute("selectedCartIds", selectedIds);

        // Map để JSP dễ kiểm tra 1 dòng có đang được tích chọn hay không:
        // ${selectedMap[item.magiohang]}
        Map<Integer, Boolean> selectedMap = new HashMap<>();
        for (GioHang item : listCart) {
            selectedMap.put(item.getMagiohang(), selectedIds.contains(item.getMagiohang()));
        }
        request.setAttribute("selectedMap", selectedMap);

        boolean allSelected = !listCart.isEmpty() && selectedIds.size() == listCart.size();
        request.setAttribute("allSelected", allSelected);

        // FIX: tổng tiền hàng / giảm giá / thành tiền chỉ tính trên các sản
        // phẩm ĐANG ĐƯỢC CHỌN, không phải toàn bộ giỏ hàng.
        int totalCartPrice = 0;
        int selectedQuantity = 0;

        for (GioHang item : listCart) {
            if (selectedIds.contains(item.getMagiohang())) {
                totalCartPrice += item.getGiaban() * item.getSoluong();
                if (!maPhuKien.contains(item.getMasanpham())) selectedQuantity += item.getSoluong();
            }
        }
        request.setAttribute("quaTangDuocNhan", quaTangDAO.layQuaTangApDung(selectedQuantity, totalCartPrice));

        String maGiamGia = (String) session.getAttribute("maGiamGia");

        PhieuGiamGia voucher = null;
        int tienGiam = 0;

        if (maGiamGia != null && !maGiamGia.trim().isEmpty()) {

            voucher = pggDAO.kiemTraMa(maGiamGia);

            if (voucher != null) {
                tienGiam = pggDAO.tinhTienGiam(voucher, totalCartPrice);
            }
        }

        int thanhTien = totalCartPrice - tienGiam;

        if (thanhTien < 0) {
            thanhTien = 0;
        }

        // ===== BẢNG CHỌN VOUCHER (giống Shopee): mã giảm giá sản phẩm + mã giảm giá vận chuyển =====
        // Mã đang dùng được xếp lên trước (giảm nhiều nhất trước); mã chưa đủ điều kiện hiện mờ kèm "mua thêm ... để dùng".
        final int tongHangChon = totalCartPrice;
        ArrayList<PhieuGiamGia> dsMaSanPham = pggDAO.getDanhSachMaGiamGiaKhaDung();
        Map<String, Integer> giamSanPham = new HashMap<>();
        Map<String, Integer> thieuSanPham = new HashMap<>();
        for (PhieuGiamGia p : dsMaSanPham) {
            int thieu = Math.max(0, p.getDieukien() - tongHangChon);
            thieuSanPham.put(p.getMagiamgia(), thieu);
            giamSanPham.put(p.getMagiamgia(), thieu == 0 ? Math.min(pggDAO.tinhTienGiam(p, tongHangChon), tongHangChon) : 0);
        }
        dsMaSanPham.sort((a, b) -> {
            boolean oa = thieuSanPham.get(a.getMagiamgia()) == 0, ob = thieuSanPham.get(b.getMagiamgia()) == 0;
            if (oa != ob) {
                return oa ? -1 : 1;
            }
            return Integer.compare(giamSanPham.get(b.getMagiamgia()), giamSanPham.get(a.getMagiamgia()));
        });
        request.setAttribute("dsMaSanPham", dsMaSanPham);
        request.setAttribute("giamSanPham", giamSanPham);
        request.setAttribute("thieuSanPham", thieuSanPham);
        // Mã đang dùng nhưng đơn (các sản phẩm đang chọn) chưa đủ điều kiện -> báo còn thiếu bao nhiêu
        if (voucher != null && tongHangChon < voucher.getDieukien()) {
            request.setAttribute("voucherThieu", voucher.getDieukien() - tongHangChon);
        }

        // Mã vận chuyển: chỉ hiện khi database đã chạy migration_magiamgia_vanchuyen.sql
        if (mvDAO.coBang()) {
            request.setAttribute("choPhepMaVC", true);
            ArrayList<MaGiamGiaVanChuyen> dsMaVC = mvDAO.getKhaDung();
            Map<String, Integer> thieuVC = new HashMap<>();
            for (MaGiamGiaVanChuyen m : dsMaVC) {
                thieuVC.put(m.getMa(), Math.max(0, m.getDieukien() - thanhTien));
            }
            dsMaVC.sort((a, b) -> Integer.compare(thieuVC.get(a.getMa()) == 0 ? 0 : 1, thieuVC.get(b.getMa()) == 0 ? 0 : 1));
            request.setAttribute("dsMaVC", dsMaVC);
            request.setAttribute("thieuVC", thieuVC);

            // Mã vận chuyển khách đã chọn trước đó: kiểm tra lại với đơn hiện tại, hết phù hợp thì gỡ (kèm lý do)
            String maVCChon = trim((String) session.getAttribute("maVanChuyenChon"));
            if (!maVCChon.isEmpty()) {
                MaGiamGiaVanChuyen vcChon = mvDAO.layTheoMa(maVCChon);
                String loiVC = vcChon == null ? "Mã vận chuyển không còn tồn tại." : vcChon.kiemTraSoBo(thanhTien);
                if (loiVC == null) {
                    request.setAttribute("vcChon", vcChon);
                } else {
                    session.removeAttribute("maVanChuyenChon");
                    toastInfo(request, "Đã gỡ mã vận chuyển đang chọn. " + loiVC);
                }
            }
        }

        session.setAttribute("thanhTien", thanhTien);

        request.setAttribute("listCart", listCart);
        request.setAttribute("totalCartPrice", totalCartPrice);
        request.setAttribute("voucher", voucher);
        request.setAttribute("tienGiam", tienGiam);
        request.setAttribute("thanhTien", thanhTien);

        request.getRequestDispatcher("view/giohang.jsp").forward(request, response);
    }

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession();

        String makhachhang = (String) session.getAttribute("email");

        if (makhachhang == null || makhachhang.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/view/dangnhap.jsp");
            return;
        }

        String action = request.getParameter("action");

        try {

            if ("update".equals(action)) {

                int magiohang = Integer.parseInt(request.getParameter("magiohang"));
                int soluong = Integer.parseInt(request.getParameter("soluong"));
                String kichco = request.getParameter("kichco");

                // Không giới hạn cứng số lượng nữa: tồn kho có bao nhiêu thì
                // cho phép mua tối đa bấy nhiêu, chỉ kiểm tra tồn kho bên dưới.
                if (soluong > 0) {

                    // Tìm sản phẩm tương ứng trong giỏ hàng của khách
                    // để lấy tên sản phẩm, phục vụ tra lại mã sản phẩm
                    // (masanpham) đúng theo SIZE MỚI khách vừa chọn.
                    ArrayList<GioHang> listCart = ghDAO.getDanhSachGioHang(makhachhang);

                    String tensanpham = null;

                    for (GioHang item : listCart) {
                        if (item.getMagiohang() == magiohang) {
                            tensanpham = item.getTensanpham();
                            break;
                        }
                    }

                    // FIX: trước đây kiểm tra tồn kho + cập nhật giỏ hàng vẫn
                    // dùng masanpham CŨ (của size cũ), nên khi khách đổi size
                    // (VD từ L sang XXL) thì hệ thống lại kiểm tra/trừ tồn
                    // kho của size L thay vì XXL. Nay tra đúng masanpham của
                    // SIZE MỚI (kichco) trước khi kiểm tra tồn kho.
                    String masanphamMoi = (tensanpham != null)
                            ? ghDAO.layMaSanPhamTheoSize(tensanpham, kichco)
                            : null;

                    boolean conHang = true;

                    if (masanphamMoi != null) {
                        int tonKho = ghDAO.getTonKho(masanphamMoi);
                        int cacDongKhac = ghDAO.tongSoLuongTrongGio(makhachhang, masanphamMoi, magiohang);
                        if (soluong + cacDongKhac > tonKho) {
                            conHang = false;
                        }
                    } else {
                        // Không tìm thấy size này cho sản phẩm -> chặn luôn,
                        // tránh lưu vào giỏ 1 size không tồn tại.
                        conHang = false;
                    }

                    if (!conHang) {
                        toastError(request, "Cập nhật giỏ hàng thất bại! Size đã chọn không đủ hàng.");
                    } else {

                        boolean capNhatOk = ghDAO.updateGioHang(magiohang, soluong, kichco, masanphamMoi);

                        if (capNhatOk) {
                            toastSuccess(request, "Cập nhật giỏ hàng thành công!");
                        } else {
                            toastError(request, "Cập nhật giỏ hàng thất bại!");
                        }
                    }

                } else {
                    toastError(request, "Cập nhật giỏ hàng thất bại! Số lượng không hợp lệ.");
                }

            } else if ("setPrint".equals(action)) {

                // IN ÁO THEO YÊU CẦU: khách chọn in cho 1 dòng trong giỏ (kiểu in/font + tên + số).
                // Mọi thứ đều được kiểm tra lại ở server, phí in lấy từ bảng kieuin chứ không tin dữ liệu từ form.
                int magiohang = Integer.parseInt(request.getParameter("magiohang"));
                String ten = modeldao.InAnDAO.chuanHoaTen(request.getParameter("tenin"));
                String so = modeldao.InAnDAO.chuanHoaSo(request.getParameter("soin"));

                model.KieuIn kieu = null;
                try {
                    kieu = new modeldao.InAnDAO().layKieu(Integer.parseInt(request.getParameter("mathietke").trim()));
                } catch (Exception ignore) {
                }

                Integer phiMauThietKe = null; // null = giữ phụ phí mẫu đang lưu trong giỏ
                String idMau = request.getParameter("thietKeClbId");
                String loiMau = null;
                if (idMau != null && !idMau.trim().isEmpty()) {
                    try {
                        int id = Integer.parseInt(idMau.trim());
                        if (id == 0) {
                            phiMauThietKe = 0; // khách chủ động bỏ phụ phí thiết kế CLB
                        } else if (id > 0) {
                            model.ThietKeIn mau = new modeldao.ThietKeInDAO().layTheoId(id);
                            if (mau == null || !mau.isDangBan()) {
                                loiMau = "Mẫu áo đã ngừng bán hoặc không còn tồn tại. Vui lòng chọn mẫu khác.";
                            } else {
                                phiMauThietKe = mau.getGiain();
                            }
                        } else {
                            loiMau = "Mẫu thiết kế không hợp lệ.";
                        }
                    } catch (NumberFormatException e) {
                        loiMau = "Mẫu thiết kế không hợp lệ.";
                    }
                }

                GioHang dongHienTai = ghDAO.layMotDong(magiohang, makhachhang);
                String loaiHienTai = dongHienTai == null ? null : dongHienTai.getLoaiao();

                if (ghDAO.laDongPhuKien(magiohang, makhachhang)) {
                    toastError(request, "Phụ kiện không hỗ trợ in tên / số!");
                } else if (model.LoaiAo.KHONG_IN.equals(loaiHienTai)) {
                    toastError(request, "Dòng này đang là \"Áo không in tên và số\". Hãy đổi loại áo trước nếu muốn in.");
                } else if (model.LoaiAo.BAN_HUAN_LUYEN.equals(loaiHienTai) && so != null && !so.isEmpty()) {
                    toastError(request, "Áo ban huấn luyện không in số áo. Hãy để trống ô số, chỉ in tên và chức danh.");
                } else if (ten == null) {
                    toastError(request, "Tên in không hợp lệ! Tối đa " + modeldao.InAnDAO.TEN_TOI_DA
                            + " ký tự, chỉ gồm chữ cái, khoảng trắng và dấu . ' -");
                } else if (so == null) {
                    toastError(request, "Số áo phải là số từ 0 đến 99!");
                } else if (ten.isEmpty() && so.isEmpty()) {
                    toastError(request, "Hãy nhập tên hoặc số áo muốn in!");
                } else if (kieu == null || !kieu.isTrangthai()) {
                    toastError(request, "Kiểu in đã chọn không còn được bán, vui lòng chọn kiểu khác!");
                } else if (loiMau != null) {
                    toastError(request, loiMau);
                } else if (ghDAO.datIn(magiohang, makhachhang, ten, so, kieu, phiMauThietKe)) {
                    toastSuccess(request, "Đã lưu yêu cầu in. Phụ phí được tính từ kiểu in và mẫu thiết kế CLB đã chọn.");
                } else {
                    toastError(request, "Không lưu được yêu cầu in, vui lòng thử lại!");
                }

            } else if ("setLoaiAo".equals(action)) {

                // LOẠI ÁO: khách chọn loại cho 1 dòng giỏ. Phụ thu lấy từ bảng loaiao, không tin dữ liệu form.
                int magiohang = Integer.parseInt(request.getParameter("magiohang"));
                String ma = request.getParameter("loaiao") == null ? "" : request.getParameter("loaiao").trim();
                String chucDanh = modeldao.LoaiAoDAO.chuanHoaChucDanh(request.getParameter("chucdanh"));
                modeldao.LoaiAoDAO loaiDAO = new modeldao.LoaiAoDAO();
                model.LoaiAo loai = ma.isEmpty() ? null : loaiDAO.layTheoMa(ma);
                GioHang dong = ghDAO.layMotDong(magiohang, makhachhang);

                if (dong == null) {
                    toastError(request, "Không tìm thấy sản phẩm trong giỏ hàng!");
                } else if (ghDAO.laDongPhuKien(magiohang, makhachhang)) {
                    toastError(request, "Phụ kiện không có loại áo!");
                } else if (!ma.isEmpty() && (loai == null || !loai.isTrangthai())) {
                    toastError(request, "Loại áo đã chọn không còn được bán, vui lòng chọn loại khác!");
                } else if (chucDanh == null) {
                    toastError(request, "Chức danh không hợp lệ! Tối đa " + modeldao.LoaiAoDAO.CHUC_DANH_TOI_DA
                            + " ký tự, chỉ gồm chữ cái, khoảng trắng và dấu . ' -");
                } else if (loai != null && model.LoaiAo.BAN_HUAN_LUYEN.equals(loai.getMa()) && chucDanh.isEmpty()) {
                    toastError(request, "Áo ban huấn luyện cần nhập chức danh (VD: HLV trưởng, Trợ lý HLV).");
                } else if (loai != null && model.LoaiAo.BAN_HUAN_LUYEN.equals(loai.getMa())
                        && dong.getSoin() != null && !dong.getSoin().isEmpty()) {
                    toastError(request, "Áo ban huấn luyện không in số áo. Hãy bỏ in rồi in lại chỉ tên và chức danh.");
                } else if (ghDAO.datLoaiAo(magiohang, makhachhang, loai, chucDanh)) {
                    toastSuccess(request, loai == null
                            ? "Đã bỏ loại áo, dòng này về áo cầu thủ thường."
                            : "Đã chọn loại \"" + loai.getTen() + "\" cho dòng này."
                              + (loai.getPhuthu() > 0 ? " Phụ thu " + String.format("%,d", loai.getPhuthu()) + "đ/áo đã được cộng vào đơn giá." : "")
                              + (model.LoaiAo.KHONG_IN.equals(loai.getMa()) ? " Nội dung in (nếu có) đã được bỏ." : ""));
                } else {
                    toastError(request, "Không lưu được loại áo, vui lòng thử lại!");
                }

            } else if ("duPhong".equals(action)) {

                // LOẠI ÁO: thêm áo DỰ PHÒNG = tạo dòng mới sao chép sản phẩm / size / nội dung in của dòng đang chọn.
                int magiohang = Integer.parseInt(request.getParameter("magiohang"));
                int soLuong;
                try {
                    soLuong = Integer.parseInt(request.getParameter("soluong").trim());
                } catch (Exception e) {
                    soLuong = 0;
                }
                model.LoaiAo duPhong = new modeldao.LoaiAoDAO().layTheoMa(model.LoaiAo.DU_BI);
                GioHang dong = ghDAO.layMotDong(magiohang, makhachhang);

                if (dong == null) {
                    toastError(request, "Không tìm thấy sản phẩm trong giỏ hàng!");
                } else if (ghDAO.laDongPhuKien(magiohang, makhachhang)) {
                    toastError(request, "Phụ kiện không có áo dự phòng!");
                } else if (soLuong < 1 || soLuong > 50) {
                    toastError(request, "Số áo dự phòng phải từ 1 đến 50!");
                } else if (duPhong == null || !duPhong.isTrangthai()) {
                    toastError(request, "Loại \"Áo dự phòng\" hiện không được bán.");
                } else if (dong.isCoLoai() && !model.LoaiAo.DU_BI.equals(dong.getLoaiao())) {
                    toastError(request, "Chỉ thêm áo dự phòng từ dòng áo thường hoặc dòng đã là áo dự phòng.");
                } else if (ghDAO.tongSoLuongTrongGio(makhachhang, dong.getMasanpham(), -1) + soLuong
                           > ghDAO.getTonKho(dong.getMasanpham())) {
                    toastError(request, "Không đủ tồn kho để thêm áo dự phòng! Tổng số lượng trong giỏ đã vượt tồn kho.");
                } else if (ghDAO.nhanBanDuPhong(magiohang, makhachhang, duPhong.getPhuthu(), soLuong)) {
                    toastSuccess(request, "Đã thêm " + soLuong + " áo dự phòng (giống dòng đang chọn) vào giỏ hàng.");
                } else {
                    toastError(request, "Không thêm được áo dự phòng, vui lòng thử lại!");
                }

            } else if ("clearPrint".equals(action)) {

                int magiohang = Integer.parseInt(request.getParameter("magiohang"));

                if (ghDAO.boIn(magiohang, makhachhang)) {
                    toastSuccess(request, "Đã bỏ in cho sản phẩm này.");
                } else {
                    toastError(request, "Không bỏ được yêu cầu in, vui lòng thử lại!");
                }


            } else if ("delete".equals(action)) {

                int magiohang = Integer.parseInt(request.getParameter("magiohang"));

                // FIX: chỉ xóa dòng giỏ hàng CỦA CHÍNH khách đang đăng nhập (trước đây chỉ cần biết
                // magiohang là xóa được giỏ của người khác).
                ghDAO.deleteSanPhamKhoiGio(magiohang, makhachhang);

                // Sản phẩm đã bị xoá thì cũng bỏ khỏi danh sách đang chọn
                // (nếu có) để tránh selectedCartIds giữ id không còn tồn tại.
                @SuppressWarnings("unchecked")
                Set<Integer> selectedIds = (Set<Integer>) session.getAttribute("selectedCartIds");
                if (selectedIds != null) {
                    selectedIds.remove(magiohang);
                }

                toastSuccess(request, "Xóa sản phẩm thành công!");

            } else if ("deleteSelected".equals(action)) {

                // FIX MỚI: xoá HÀNG LOẠT các sản phẩm khách đang tích chọn
                // (checkbox ở cột đầu bảng giỏ hàng), để tiện dùng chung với
                // nút "Chọn tất cả" khi khách lỡ tích nhầm/không muốn mua nữa
                // mà không cần xoá từng dòng một. Nút xoá từng dòng riêng lẻ
                // ở cột "Hành động" vẫn được giữ nguyên như cũ.
                String[] dsMaGioHang = request.getParameterValues("magiohang");

                int soLuongDaXoa = 0;

                @SuppressWarnings("unchecked")
                Set<Integer> selectedIdsXoa = (Set<Integer>) session.getAttribute("selectedCartIds");

                if (dsMaGioHang != null) {
                    for (String s : dsMaGioHang) {
                        try {
                            int id = Integer.parseInt(s);
                            if (ghDAO.deleteSanPhamKhoiGio(id, makhachhang)) {
                                soLuongDaXoa++;
                            }
                            if (selectedIdsXoa != null) {
                                selectedIdsXoa.remove(id);
                            }
                        } catch (NumberFormatException ignore) {
                        }
                    }
                }

                if (soLuongDaXoa > 0) {
                    toastSuccess(request, "Đã xóa " + soLuongDaXoa + " sản phẩm đã chọn khỏi giỏ hàng!");
                } else {
                    toastError(request, "Bạn chưa chọn sản phẩm nào để xóa!");
                }

            } else if ("selectItems".equals(action)) {

                // FIX MỚI: nhận danh sách magiohang đang được tích chọn ở
                // giỏ hàng (checkbox), lưu vào session để dùng khi áp mã
                // giảm giá và khi thanh toán, KHÔNG tính/áp dụng trên toàn
                // bộ giỏ hàng nữa.
                String[] chkItems = request.getParameterValues("chkItem");

                Set<Integer> selectedIds = new HashSet<>();

                if (chkItems != null) {
                    for (String s : chkItems) {
                        try {
                            selectedIds.add(Integer.parseInt(s));
                        } catch (NumberFormatException ignore) {
                        }
                    }
                }

                session.setAttribute("selectedCartIds", selectedIds);

            } else if ("applyVoucher".equals(action)) {

                String maGiamGia = request.getParameter("magiamgia");

                if (maGiamGia == null || maGiamGia.trim().isEmpty()) {

                    toastError(request, "Vui lòng nhập mã giảm giá!");
                    response.sendRedirect(request.getContextPath() + "/giohangservlet");
                    return;
                }

                PhieuGiamGia voucher = pggDAO.kiemTraMa(maGiamGia.trim());

                if (voucher != null) {

                    // KHÔNG trừ lượt ở đây nữa: khách áp mã rồi đổi ý (vào thanh toán rồi quay lại, hoặc bỏ đi) thì mã không bị mất lượt.
                    // Lượt chỉ bị trừ khi đặt hàng THÀNH CÔNG (DonHangServlet, cùng transaction tạo đơn).

                    session.setAttribute("maGiamGia", maGiamGia.trim());

                    // FIX: mã giảm giá được áp dụng và tính tiền giảm dựa
                    // trên tổng tiền của các sản phẩm ĐANG ĐƯỢC CHỌN (xem
                    // doGet ở trên), không phải toàn bộ giỏ hàng.
                    toastSuccess(request, "Áp dụng mã giảm giá thành công! Mã chỉ áp dụng cho các sản phẩm đang được chọn.");

                } else {
                    // Không phải mã sản phẩm -> thử mã giảm giá vận chuyển (ô nhập mã dùng chung cho cả hai loại mã)
                    MaGiamGiaVanChuyen vc = mvDAO.coBang() ? mvDAO.layTheoMa(maGiamGia.trim()) : null;
                    if (vc == null) {
                        toastError(request, "Mã giảm giá không tồn tại!");
                    } else {
                        PhieuGiamGia dangDung = pggDAO.kiemTraMa(trim((String) session.getAttribute("maGiamGia")));
                        int tienHang = tienSauPhieu(tongTienDaChon(makhachhang, session), dangDung);
                        String loiVC = vc.kiemTraSoBo(tienHang);
                        if (loiVC != null) {
                            toastError(request, loiVC);
                        } else {
                            session.setAttribute("maVanChuyenChon", vc.getMa());
                            toastSuccess(request, "Đã chọn mã vận chuyển " + vc.getMa() + ": " + vc.getMoTaUuDai()
                                    + ". Số tiền giảm được tính ở bước thanh toán theo địa chỉ và phương thức giao hàng.");
                        }
                    }
                }

            } else if ("chonVoucher".equals(action)) {

                // BẢNG CHỌN VOUCHER trong giỏ: khách tích tối đa 1 mã sản phẩm + 1 mã vận chuyển rồi bấm OK.
                // Server kiểm tra lại TOÀN BỘ (không tin trình duyệt) và chỉ lưu khi cả hai hợp lệ (hoặc để trống = bỏ mã).
                String maSP = trim(request.getParameter("magiamgia"));
                String maVC = trim(request.getParameter("mavanchuyen"));

                int tong = tongTienDaChon(makhachhang, session);
                String loi = null;

                PhieuGiamGia pgg = null;
                if (!maSP.isEmpty()) {
                    pgg = pggDAO.kiemTraMa(maSP);
                    if (pgg == null) {
                        loi = "Mã giảm giá sản phẩm đã chọn không còn dùng được (hết hạn, hết lượt hoặc bị tắt).";
                    } else if (tong < pgg.getDieukien()) {
                        loi = "Mã " + pgg.getMagiamgia() + " áp dụng cho đơn từ " + vnd(pgg.getDieukien())
                                + "; các sản phẩm đang chọn hiện là " + vnd(tong) + ".";
                    }
                }

                MaGiamGiaVanChuyen vc = null;
                if (loi == null && !maVC.isEmpty()) {
                    if (!mvDAO.coBang()) {
                        loi = "Mã giảm giá vận chuyển chưa sẵn sàng (cửa hàng chưa cập nhật cơ sở dữ liệu).";
                    } else {
                        vc = mvDAO.layTheoMa(maVC);
                        // Đơn tối thiểu của mã vận chuyển tính trên tiền hàng SAU mã giảm giá sản phẩm (giống bước thanh toán)
                        loi = vc == null ? "Mã vận chuyển đã chọn không tồn tại." : vc.kiemTraSoBo(tienSauPhieu(tong, pgg));
                    }
                }

                if (loi != null) {
                    toastError(request, loi);   // không lưu gì: giữ nguyên lựa chọn cũ
                } else {
                    if (pgg != null) {
                        session.setAttribute("maGiamGia", pgg.getMagiamgia());
                    } else {
                        session.removeAttribute("maGiamGia");
                    }
                    if (vc != null) {
                        session.setAttribute("maVanChuyenChon", vc.getMa());
                    } else {
                        session.removeAttribute("maVanChuyenChon");
                    }

                    StringBuilder tb = new StringBuilder();
                    if (pgg != null) {
                        tb.append("mã giảm giá ").append(pgg.getMagiamgia())
                                .append(" (giảm ").append(vnd(Math.min(pggDAO.tinhTienGiam(pgg, tong), tong))).append(")");
                    }
                    if (vc != null) {
                        if (tb.length() > 0) {
                            tb.append(", ");
                        }
                        tb.append("mã vận chuyển ").append(vc.getMa()).append(" (").append(vc.getMoTaUuDai()).append(")");
                    }
                    if (tb.length() == 0) {
                        toastSuccess(request, "Đã bỏ voucher.");
                    } else {
                        toastSuccess(request, "Đã áp dụng " + tb + "."
                                + (vc != null ? " Số tiền giảm phí vận chuyển được tính ở bước thanh toán." : ""));
                    }
                }

            } else if ("checkout".equals(action)) {

                flashDAO.dongBoGiaGioHang(makhachhang);   // FLASH SALE: chốt đúng giá hiện tại trước khi thanh toán

                ArrayList<GioHang> listCart = ghDAO.getDanhSachGioHang(makhachhang);

                if (listCart == null || listCart.isEmpty()) {

                    toastError(request, "Giỏ hàng đang trống!");
                    response.sendRedirect(request.getContextPath() + "/giohangservlet");
                    return;
                }

                // FIX: chỉ lấy ra những sản phẩm ĐANG ĐƯỢC TÍCH CHỌN để
                // thanh toán, các sản phẩm còn lại vẫn giữ nguyên trong giỏ.
                Set<Integer> selectedIds = getSelectedIds(session, listCart);

                ArrayList<GioHang> selectedCart = new ArrayList<>();

                for (GioHang item : listCart) {
                    if (selectedIds.contains(item.getMagiohang())) {
                        selectedCart.add(item);
                    }
                }

                if (selectedCart.isEmpty()) {

                    toastError(request, "Vui lòng chọn ít nhất 1 sản phẩm để thanh toán!");
                    response.sendRedirect(request.getContextPath() + "/giohangservlet");
                    return;
                }

                // Kiểm tra tồn kho trước khi thanh toán (chỉ với sp đã chọn).
                // Gộp theo mã sản phẩm: áo thường + áo dự phòng cùng sản phẩm/size phải cộng dồn.
                java.util.Map<String, Integer> tongTheoSP = new java.util.LinkedHashMap<>();
                for (GioHang item : selectedCart) {
                    tongTheoSP.merge(item.getMasanpham(), item.getSoluong(), Integer::sum);
                }
                for (java.util.Map.Entry<String, Integer> e : tongTheoSP.entrySet()) {
                    if (e.getValue() > ghDAO.getTonKho(e.getKey())) {
                        toastError(request, "Sản phẩm " + e.getKey() + " không đủ số lượng! (đã chọn " + e.getValue() + ", tồn kho " + ghDAO.getTonKho(e.getKey()) + ")");
                        response.sendRedirect(request.getContextPath() + "/giohangservlet");
                        return;
                    }
                }

                // FIX: lưu đúng danh sách sản phẩm ĐÃ CHỌN vào session để
                // DonHangServlet dùng khi tạo đơn (trước đây "listCart" lưu
                // ở đây bị bỏ quên, DonHangServlet tự query lại TOÀN BỘ giỏ
                // hàng nên không thể lọc theo lựa chọn của khách).
                session.setAttribute("listCart", selectedCart);

                String maGiamGia = (String) session.getAttribute("maGiamGia");

                int totalCartPrice = 0;

                for (GioHang item : selectedCart) {
                    totalCartPrice += item.getGiaban() * item.getSoluong();
                }

                int tienGiam = 0;

                if (maGiamGia != null && !maGiamGia.trim().isEmpty()) {

                    PhieuGiamGia voucher = pggDAO.kiemTraMa(maGiamGia);

                    if (voucher != null) {
                        tienGiam = pggDAO.tinhTienGiam(voucher, totalCartPrice);
                    }
                }

                int thanhTien = totalCartPrice - tienGiam;

                if (thanhTien < 0) {
                    thanhTien = 0;
                }

                session.setAttribute("totalCartPrice", totalCartPrice);
                session.setAttribute("tienGiam", tienGiam);
                session.setAttribute("thanhTien", thanhTien);

                // Chuyển sang bước nhập thông tin đơn hàng
                response.sendRedirect(request.getContextPath() + "/donhangservlet");
                return;
            }

        } catch (Exception e) {

            e.printStackTrace();
            toastError(request, "Có lỗi xảy ra!");
        }

        response.sendRedirect(request.getContextPath() + "/giohangservlet");
    }

    private void toastSuccess(HttpServletRequest request, String message) {
        request.getSession().setAttribute("toastType", "success");
        request.getSession().setAttribute("toastMessage", message);
    }

    private void toastError(HttpServletRequest request, String message) {
        request.getSession().setAttribute("toastType", "error");
        request.getSession().setAttribute("toastMessage", message);
    }

    private void toastInfo(HttpServletRequest request, String message) {
        request.getSession().setAttribute("toastType", "info");
        request.getSession().setAttribute("toastMessage", message);
    }

    @Override
    public String getServletInfo() {
        return "Gio Hang Servlet";
    }

}
