package NguyenXuanLoc.model;

import java.math.BigDecimal;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.Map;

/** Bảng giá được cung cấp trong đặc tả vận chuyển phiên bản 1.1. */
public final class ShippingFeeCalculator {
    public static final String STANDARD = "STANDARD";
    public static final String EXPRESS = "EXPRESS";
    private static final BigDecimal EXPRESS_MULTIPLIER = new BigDecimal("1.5");
    private static final Map<String, BigDecimal> BASE_FEES;

    static {
        Map<String, BigDecimal> fees = new LinkedHashMap<>();
        add(fees, "Hà Nội,Phú Thọ,Thái Nguyên,Bắc Ninh,Hưng Yên,Ninh Bình", 0);
        add(fees, "Hải Phòng,Quảng Ninh,Lạng Sơn,Tuyên Quang", 25000);
        add(fees, "Lào Cai,Cao Bằng,Sơn La,Thanh Hóa,Nghệ An,Hà Tĩnh", 30000);
        add(fees, "Lai Châu,Điện Biên,Quảng Trị,Huế,Đà Nẵng", 35000);
        add(fees, "Quảng Ngãi,Gia Lai,Đắk Lắk,Khánh Hòa,Lâm Đồng", 40000);
        add(fees, "Đồng Nai,TP. Hồ Chí Minh,Tây Ninh,Đồng Tháp,Vĩnh Long,Cần Thơ,An Giang,Cà Mau", 45000);
        BASE_FEES = Collections.unmodifiableMap(fees);
    }

    private ShippingFeeCalculator() { }

    private static void add(Map<String, BigDecimal> fees, String provinces, long amount) {
        for (String province : provinces.split(",")) {
            fees.put(province, BigDecimal.valueOf(amount));
        }
    }

    public static BigDecimal getBaseFee(String province) {
        BigDecimal fee = BASE_FEES.get(province);
        if (fee == null) throw new IllegalArgumentException("Tỉnh/thành chưa có trong bảng phí vận chuyển.");
        return fee;
    }

    public static BigDecimal calculate(String province, String method) {
        BigDecimal base = getBaseFee(province);
        if (STANDARD.equals(method)) return base;
        if (EXPRESS.equals(method)) return base.multiply(EXPRESS_MULTIPLIER);
        throw new IllegalArgumentException("Phương thức vận chuyển không hợp lệ.");
    }

    public static Map<String, BigDecimal> getBaseFees() { return BASE_FEES; }
}
