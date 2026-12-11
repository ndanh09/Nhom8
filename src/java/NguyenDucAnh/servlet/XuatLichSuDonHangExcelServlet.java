package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import model.LichSuDonHangExcel;
import modeldao.LichSuDonHangExcelDAO;
import org.apache.poi.ss.usermodel.BorderStyle;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellStyle;
import org.apache.poi.ss.usermodel.FillPatternType;
import org.apache.poi.ss.usermodel.Font;
import org.apache.poi.ss.usermodel.IndexedColors;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.util.CellRangeAddress;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;

@WebServlet(name = "XuatLichSuDonHangExcelServlet", urlPatterns = {"/xuatlichsudonhang"})
public class XuatLichSuDonHangExcelServlet extends HttpServlet {

    private static final String[] TIEU_DE = {
        "Mã đơn hàng", "Ngày đặt hàng", "Tên sản phẩm", "Mã sản phẩm",
        "Size / Phân loại", "Số lượng", "Đơn giá", "Thành tiền",
        "Phương thức thanh toán", "Trạng thái thanh toán", "Trạng thái đơn hàng",
        "Địa chỉ giao hàng", "Tổng tiền đơn hàng"
    };

    private final LichSuDonHangExcelDAO donHangDAO = new LichSuDonHangExcelDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null
                || Boolean.TRUE.equals(session.getAttribute("isAdmin"))) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        Object emailTrongSession = session.getAttribute("email");
        if (!(emailTrongSession instanceof String) || ((String) emailTrongSession).trim().isEmpty()) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }
        String emailKhachHang = ((String) emailTrongSession).trim();

        byte[] noiDung;
        try {
            List<LichSuDonHangExcel> lichSu = donHangDAO.layLichSuDonHang(emailKhachHang);
            Optional<Map<Integer, String>> thanhToanTheoDon
                    = donHangDAO.layTrangThaiThanhToan(emailKhachHang);
            noiDung = taoNoiDungExcel(lichSu, thanhToanTheoDon);
        } catch (SQLException | IOException e) {
            getServletContext().log("Không thể xuất lịch sử đơn hàng cho khách hàng.", e);
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Không thể tạo file Excel lúc này. Vui lòng thử lại sau.");
            return;
        }

        String tenFile = "LichSuDonHang_" + tenTaiKhoanAnToan(emailKhachHang) + ".xlsx";
        String tenFileMaHoa = URLEncoder.encode(tenFile, StandardCharsets.UTF_8).replace("+", "%20");
        response.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
        response.setHeader("Content-Disposition",
                "attachment; filename=\"" + tenFile + "\"; filename*=UTF-8''" + tenFileMaHoa);
        response.setHeader("Cache-Control", "no-store");
        response.setHeader("X-Content-Type-Options", "nosniff");
        response.setContentLength(noiDung.length);
        response.getOutputStream().write(noiDung);
    }

    static byte[] taoNoiDungExcel(List<LichSuDonHangExcel> lichSu,
            Optional<Map<Integer, String>> thanhToanTheoDon) throws IOException {
        try (XSSFWorkbook workbook = new XSSFWorkbook();
                ByteArrayOutputStream output = new ByteArrayOutputStream()) {
            Sheet sheet = workbook.createSheet("Lịch sử đơn hàng");
            CellStyle tieuDeStyle = taoTieuDeStyle(workbook);
            CellStyle ngayStyle = workbook.createCellStyle();
            ngayStyle.setDataFormat(workbook.createDataFormat().getFormat("dd/mm/yyyy hh:mm"));
            CellStyle tienStyle = workbook.createCellStyle();
            tienStyle.setDataFormat(workbook.createDataFormat().getFormat("#,##0 \"₫\""));
            CellStyle ghiChuStyle = workbook.createCellStyle();
            Font ghiChuFont = workbook.createFont();
            ghiChuFont.setItalic(true);
            ghiChuFont.setColor(IndexedColors.GREY_80_PERCENT.getIndex());
            ghiChuStyle.setFont(ghiChuFont);
            ghiChuStyle.setWrapText(true);

            Row header = sheet.createRow(0);
            for (int i = 0; i < TIEU_DE.length; i++) {
                Cell cell = header.createCell(i);
                cell.setCellValue(TIEU_DE[i]);
                cell.setCellStyle(tieuDeStyle);
            }

            int dongKeTiep = 1;
            if (lichSu.isEmpty()) {
                ghiChu(sheet, dongKeTiep++, "Bạn chưa có đơn hàng nào.", ghiChuStyle);
            } else {
                for (LichSuDonHangExcel donHang : lichSu) {
                    Row row = sheet.createRow(dongKeTiep++);
                    int maDonHienThi = donHang.getMaDonHang() > 0
                            ? donHang.getMaDonHang() : donHang.getMaTrangThai();
                    ghiChu(row.createCell(0), "#ORD-" + maDonHienThi);

                    Cell ngayDat = row.createCell(1);
                    if (donHang.getNgayDat() != null) {
                        ngayDat.setCellValue(donHang.getNgayDat());
                        ngayDat.setCellStyle(ngayStyle);
                    } else {
                        ghiChu(ngayDat, "");
                    }

                    ghiChu(row.createCell(2), donHang.getTenSanPham());
                    ghiChu(row.createCell(3), donHang.getMaSanPham());
                    ghiChu(row.createCell(4), donHang.getKichCo());
                    row.createCell(5).setCellValue(donHang.getSoLuong());
                    Cell donGia = row.createCell(6);
                    donGia.setCellValue(donHang.getDonGia());
                    donGia.setCellStyle(tienStyle);
                    Cell thanhTien = row.createCell(7);
                    thanhTien.setCellValue(donHang.getDonGia() * donHang.getSoLuong());
                    thanhTien.setCellStyle(tienStyle);
                    ghiChu(row.createCell(8), donHang.getPhuongThucThanhToan());
                    ghiChu(row.createCell(9), trangThaiThanhToan(donHang, thanhToanTheoDon));
                    ghiChu(row.createCell(10), trangThaiDonHang(donHang));
                    ghiChu(row.createCell(11), donHang.getDiaChiGiaoHang());
                    Cell tongDon = row.createCell(12);
                    tongDon.setCellValue(donHang.getTongTienDonHang());
                    tongDon.setCellStyle(tienStyle);
                }
            }

            sheet.setAutoFilter(new CellRangeAddress(0, Math.max(0, lichSu.size()),
                    0, TIEU_DE.length - 1));
            sheet.createFreezePane(0, 1);
            ghiChu(sheet, dongKeTiep,
                    "Lưu ý: Tổng tiền đơn hàng được lặp lại trên từng sản phẩm; không cộng cột này trực tiếp vì sẽ bị trùng.",
                    ghiChuStyle);
            sheet.setColumnWidth(0, 18 * 256);
            sheet.setColumnWidth(1, 22 * 256);
            sheet.setColumnWidth(2, 36 * 256);
            sheet.setColumnWidth(3, 22 * 256);
            sheet.setColumnWidth(4, 18 * 256);
            sheet.setColumnWidth(5, 12 * 256);
            sheet.setColumnWidth(6, 18 * 256);
            sheet.setColumnWidth(7, 18 * 256);
            sheet.setColumnWidth(8, 28 * 256);
            sheet.setColumnWidth(9, 28 * 256);
            sheet.setColumnWidth(10, 32 * 256);
            sheet.setColumnWidth(11, 42 * 256);
            sheet.setColumnWidth(12, 22 * 256);
            workbook.write(output);
            return output.toByteArray();
        }
    }

    private static CellStyle taoTieuDeStyle(XSSFWorkbook workbook) {
        CellStyle style = workbook.createCellStyle();
        Font font = workbook.createFont();
        font.setBold(true);
        font.setColor(IndexedColors.WHITE.getIndex());
        style.setFont(font);
        style.setFillForegroundColor(IndexedColors.DARK_BLUE.getIndex());
        style.setFillPattern(FillPatternType.SOLID_FOREGROUND);
        style.setBorderBottom(BorderStyle.THIN);
        style.setWrapText(true);
        return style;
    }

    private static void ghiChu(Sheet sheet, int soDong, String noiDung, CellStyle style) {
        Row row = sheet.createRow(soDong);
        ghiChu(row.createCell(0), noiDung);
        row.getCell(0).setCellStyle(style);
        sheet.addMergedRegion(new CellRangeAddress(soDong, soDong, 0, TIEU_DE.length - 1));
    }

    private static void ghiChu(Cell cell, String noiDung) {
        cell.setCellValue(noiDung == null ? "" : noiDung);
    }

    private static String trangThaiThanhToan(LichSuDonHangExcel donHang,
            Optional<Map<Integer, String>> thanhToanTheoDon) {
        if (!thanhToanTheoDon.isPresent()) {
            return "Chưa cấu hình theo dõi thanh toán";
        }
        String trangThai = thanhToanTheoDon.get().get(donHang.getMaDonHang());
        if (trangThai != null) {
            return trangThai;
        }
        if (donHang.getMaDonHang() <= 0) {
            return "Không có dữ liệu thanh toán";
        }
        String phuongThuc = donHang.getPhuongThucThanhToan();
        if (phuongThuc != null
                && (phuongThuc.toLowerCase(Locale.ROOT).contains("giao hàng")
                || phuongThuc.toLowerCase(Locale.ROOT).contains("cod"))) {
            return "Không lưu trạng thái thu tiền trong hệ thống (COD)";
        }
        return "Chưa có thông tin giao dịch";
    }

    private static String trangThaiDonHang(LichSuDonHangExcel donHang) {
        if (donHang.getMaTrangThai() <= 0) {
            return "Không có chi tiết sản phẩm";
        }
        switch (donHang.getTinhTrangDonHang()) {
            case 0:
                return "Chờ xác nhận";
            case 1:
                return "Đang giao";
            case 2:
                return "Đã nhận";
            case 3:
                return "Đã hủy";
            case 4:
                return "Đã giao - chờ xác nhận";
            default:
                return "Không xác định";
        }
    }

    private static String tenTaiKhoanAnToan(String email) {
        String ten = email.replaceAll("[^A-Za-z0-9._-]", "_");
        if (ten.length() > 80) {
            ten = ten.substring(0, 80);
        }
        return ten.isEmpty() ? "khachhang" : ten;
    }
}
