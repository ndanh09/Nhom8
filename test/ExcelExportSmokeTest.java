package servlet;

import java.io.ByteArrayInputStream;
import java.util.Date;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import model.LichSuDonHangExcel;
import org.apache.poi.ss.usermodel.CellType;
import org.apache.poi.xssf.usermodel.XSSFSheet;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;

public final class ExcelExportSmokeTest {

    public static void main(String[] args) throws Exception {
        List<LichSuDonHangExcel> lichSu = List.of(
                new LichSuDonHangExcel(42, 101, new Date(1760000000000L),
                        "=SKU", "=1+1", "M", 1, 100, 250, "COD", "@SUM(A1:A2)", 0),
                new LichSuDonHangExcel(42, 102, new Date(1760000000000L),
                        "SKU-2", "Sản phẩm 2", "L", 3, 50, 250, "COD", "Địa chỉ", 1));

        try (XSSFWorkbook workbook = workbook(XuatLichSuDonHangExcelServlet
                .taoNoiDungExcel(lichSu, Optional.of(Map.of(42, "Đã thanh toán"))))) {
            XSSFSheet sheet = workbook.getSheetAt(0);
            require(sheet.getRow(0).getLastCellNum() == 13, "Excel must contain every required column.");
            require(sheet.getRow(1).getCell(2).getCellType() == CellType.STRING,
                    "Formula-like product text must remain a string.");
            require("=1+1".equals(sheet.getRow(1).getCell(2).getStringCellValue()),
                    "Product text must not be changed.");
            require("@SUM(A1:A2)".equals(sheet.getRow(1).getCell(11).getStringCellValue()),
                    "Formula-like address text must remain unchanged.");
            require("Đã thanh toán".equals(sheet.getRow(1).getCell(9).getStringCellValue()),
                    "Payment status must be exported.");
            require(sheet.getRow(1).getCell(12).getNumericCellValue() == 250
                    && sheet.getRow(2).getCell(12).getNumericCellValue() == 250,
                    "Order total must be repeated for each item row.");
            require(sheet.getPaneInformation().getHorizontalSplitPosition() == 1,
                    "The header row must remain frozen.");
            require("A1:M3".equals(sheet.getCTWorksheet().getAutoFilter().getRef()),
                    "The filter must cover the header and product rows only.");
        }

        try (XSSFWorkbook workbook = workbook(XuatLichSuDonHangExcelServlet
                .taoNoiDungExcel(List.of(), Optional.of(Map.of())))) {
            XSSFSheet sheet = workbook.getSheetAt(0);
            require(sheet.getRow(0).getLastCellNum() == 13,
                    "An empty history must still contain all column headers.");
            require(sheet.getRow(1).getCell(0).getStringCellValue().contains("chưa có"),
                    "An empty history must have a helpful message.");
            require("A1:M1".equals(sheet.getCTWorksheet().getAutoFilter().getRef()),
                    "The empty-history message must not be included in the filter.");
        }

        System.out.println("Excel export smoke test passed.");
    }

    private static XSSFWorkbook workbook(byte[] bytes) throws Exception {
        return new XSSFWorkbook(new ByteArrayInputStream(bytes));
    }

    private static void require(boolean condition, String message) {
        if (!condition) {
            throw new IllegalStateException(message);
        }
    }
}
