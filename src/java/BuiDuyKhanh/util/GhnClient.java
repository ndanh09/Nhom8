package util;

import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Gọi API Giao Hàng Nhanh (GHN) - MÔI TRƯỜNG TEST (staging) để demo, không tạo đơn thật.
 *
 * Cấu hình (đặt 1 trong 2 cách, ưu tiên cách 1):
 *   1) VM Options của Tomcat:  -DGHN_TOKEN=xxxx -DGHN_SHOP_ID=12345
 *   2) Biến môi trường Windows: GHN_TOKEN, GHN_SHOP_ID
 * Token / ShopId lấy ở https://5sao.ghn.dev (Tài khoản > Bảo mật > Token API).
 * Không ghi token vào code và không đưa lên Git.
 *
 * Muốn chuyển sang hãng thật: đổi BASE sang https://online-gateway.ghn.vn/shiip/public-api
 * và dùng token của tài khoản thật (đơn thật sẽ tính phí).
 *
 * Không cần thư viện JSON: lớp này trả về nguyên văn JSON của GHN để trình duyệt tự đọc.
 */
public class GhnClient {

    public static final String BASE = "https://dev-online-gateway.ghn.vn/shiip/public-api";

    private static final HttpClient HTTP = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(8)).build();

    private static String cauHinh(String ten) {
        String v = System.getProperty(ten);
        if (v == null || v.trim().isEmpty()) {
            v = System.getenv(ten);
        }
        return v == null ? "" : v.trim();
    }

    /**
     * Nơi lấy hàng gửi kèm khi tính phí (KHÔNG bắt buộc). Chỉ dùng khi shop trên GHN chưa có địa chỉ lấy hàng
     * (GHN báo "Vui lòng cập nhật thông tin địa chỉ cửa hàng"). Cấu hình giống GHN_TOKEN:
     *   -DGHN_FROM_DISTRICT_ID=1442 -DGHN_FROM_WARD_CODE=20308   (mã quận/phường lấy từ trang /ghnphi hoặc API master-data của GHN)
     * Không cấu hình thì GHN dùng địa chỉ cửa hàng đã đăng ký như cũ.
     */
    private static String diemLayHang() {
        String q = cauHinh("GHN_FROM_DISTRICT_ID"), w = cauHinh("GHN_FROM_WARD_CODE");
        if (q.matches("\\d{1,9}") && w.matches("[0-9A-Za-z]{1,12}")) {
            return ",\"from_district_id\":" + q + ",\"from_ward_code\":\"" + w + "\"";
        }
        return "";
    }

    public static boolean daCauHinh() {
        return !cauHinh("GHN_TOKEN").isEmpty() && !cauHinh("GHN_SHOP_ID").isEmpty();
    }

    /** Gọi API GHN bằng POST (body JSON) hoặc GET (body = null). Trả về nguyên văn JSON phản hồi. */
    private static String goi(String duongDan, String bodyJson) throws IOException, InterruptedException {
        if (!daCauHinh()) {
            throw new IOException("Chưa cấu hình GHN_TOKEN / GHN_SHOP_ID (xem HUONG_DAN_GHN.md).");
        }
        HttpRequest.Builder b = HttpRequest.newBuilder(URI.create(BASE + duongDan))
                .timeout(Duration.ofSeconds(15))
                .header("Token", cauHinh("GHN_TOKEN"))
                .header("ShopId", cauHinh("GHN_SHOP_ID"))
                .header("Content-Type", "application/json");
        if (bodyJson == null) {
            b.GET();
        } else {
            b.POST(HttpRequest.BodyPublishers.ofString(bodyJson));
        }
        HttpResponse<String> res = HTTP.send(b.build(), HttpResponse.BodyHandlers.ofString());
        return res.body();
    }

    /** Danh sách tỉnh / thành. */
    public static String layTinh() throws IOException, InterruptedException {
        return goi("/master-data/province", null);
    }

    /** Danh sách quận / huyện của 1 tỉnh. */
    public static String layQuan(int provinceId) throws IOException, InterruptedException {
        return goi("/master-data/district", "{\"province_id\":" + provinceId + "}");
    }

    /** Danh sách phường / xã của 1 quận. */
    public static String layPhuong(int districtId) throws IOException, InterruptedException {
        return goi("/master-data/ward", "{\"district_id\":" + districtId + "}");
    }

    /**
     * Tính phí vận chuyển (chỉ báo giá, KHÔNG tạo đơn).
     * Nơi lấy hàng mặc định là địa chỉ cửa hàng đã đăng ký trên GHN.
     *
     * @param trongLuongGram phải &gt; 0; hàng dưới 20kg dùng service_type_id = 2.
     */
    public static String tinhPhi(int quanId, String maPhuong, int trongLuongGram)
            throws IOException, InterruptedException {
        if (quanId <= 0 || maPhuong == null || !maPhuong.matches("[0-9A-Za-z]{1,12}")) {
            throw new IOException("Quận hoặc phường không hợp lệ.");
        }
        if (trongLuongGram <= 0 || trongLuongGram > 19999) {
            throw new IOException("Khối lượng phải từ 1 đến 19.999 gram.");
        }
        String body = "{\"to_district_id\":" + quanId
                + ",\"to_ward_code\":\"" + maPhuong + "\""
                + diemLayHang()
                + ",\"service_type_id\":2"
                + ",\"weight\":" + trongLuongGram
                + ",\"length\":30,\"width\":25,\"height\":5}";
        return goi("/v2/shipping-order/fee", body);
    }

    /** Khối lượng tối đa GHN nhận cho 1 kiện (gram). */
    public static final int GRAM_TOI_DA_MOI_KIEN = 19999;

    /**
     * Như {@link #tinhPhi} nhưng KHÔNG giới hạn khối lượng: nặng hơn 19.999 gram thì tách thành nhiều kiện
     * (các kiện đầy + 1 kiện phần dư) rồi cộng phí. Trả về JSON cùng dạng GHN ({"code":200,"data":{"total":...}})
     * kèm "so_kien" để trang demo hiển thị.
     */
    public static String tinhPhiNhieuKien(int quanId, String maPhuong, int trongLuongGram)
            throws IOException, InterruptedException {
        if (trongLuongGram <= 0) {
            throw new IOException("Khối lượng phải lớn hơn 0 gram.");
        }
        if (trongLuongGram <= GRAM_TOI_DA_MOI_KIEN) {
            return tinhPhi(quanId, maPhuong, trongLuongGram);   // 1 kiện: trả nguyên văn phản hồi GHN như cũ
        }
        int kienDay = trongLuongGram / GRAM_TOI_DA_MOI_KIEN;
        int du = trongLuongGram % GRAM_TOI_DA_MOI_KIEN;
        long tong = (long) kienDay * tinhPhiSo(quanId, maPhuong, GRAM_TOI_DA_MOI_KIEN, 5);
        if (du > 0) {
            tong += tinhPhiSo(quanId, maPhuong, du, 5);
        }
        int soKien = kienDay + (du > 0 ? 1 : 0);
        return "{\"code\":200,\"data\":{\"total\":" + tong + "},\"so_kien\":" + soKien
                + ",\"ghi_chu\":\"Khối lượng vượt 19.999 gram nên được tách thành " + soKien + " kiện, phí là tổng các kiện.\"}";
    }

    private static final Pattern MA_200 = Pattern.compile("\"code\"\\s*:\\s*200");
    private static final Pattern TONG_TIEN = Pattern.compile("\"total\"\\s*:\\s*(\\d+)");
    private static final Pattern THONG_BAO = Pattern.compile("\"(?:code_message_value|message)\"\\s*:\\s*\"([^\"]*)\"");

    /**
     * Tính phí vận chuyển và trả về SỐ TIỀN (đồng) để server dùng trực tiếp khi đặt hàng.
     * Không cần thư viện JSON: chỉ đọc "code":200 và "total" trong phản hồi của GHN.
     * Lỗi từ GHN (thiếu địa chỉ lấy hàng, tuyến không hỗ trợ...) được ném thành IOException kèm nội dung GHN báo.
     */
    public static int tinhPhiSo(int quanId, String maPhuong, int trongLuongGram, int caoCm)
            throws IOException, InterruptedException {
        if (quanId <= 0 || maPhuong == null || !maPhuong.matches("[0-9A-Za-z]{1,12}")) {
            throw new IOException("Quận hoặc phường không hợp lệ.");
        }
        if (trongLuongGram <= 0 || trongLuongGram > 19999) {
            throw new IOException("Khối lượng đơn hàng vượt giới hạn của gói giao hàng (tối đa 19.999 gram).");
        }
        int cao = Math.max(1, Math.min(caoCm, 60));
        String body = "{\"to_district_id\":" + quanId
                + ",\"to_ward_code\":\"" + maPhuong + "\""
                + diemLayHang()
                + ",\"service_type_id\":2"
                + ",\"weight\":" + trongLuongGram
                + ",\"length\":30,\"width\":25,\"height\":" + cao + "}";
        String kq = goi("/v2/shipping-order/fee", body);
        if (kq != null && MA_200.matcher(kq).find()) {
            Matcher m = TONG_TIEN.matcher(kq);
            if (m.find()) {
                return Integer.parseInt(m.group(1));
            }
        }
        Matcher tb = kq == null ? null : THONG_BAO.matcher(kq);
        throw new IOException(tb != null && tb.find()
                ? "GHN báo: " + tb.group(1)
                : "Không đọc được phí vận chuyển từ GHN.");
    }

    // ---- Bộ nhớ đệm danh mục tỉnh/quận/phường (dữ liệu gần như không đổi) để khách chọn địa chỉ nhanh, đỡ gọi GHN ----
    private static final long HAN_CACHE_MS = 12L * 60 * 60 * 1000;
    private static final java.util.concurrent.ConcurrentHashMap<String, Object[]> CACHE
            = new java.util.concurrent.ConcurrentHashMap<>();

    private static String tuCache(String khoa, int id) throws IOException, InterruptedException {
        Object[] c = CACHE.get(khoa + id);
        if (c != null && System.currentTimeMillis() - (Long) c[0] < HAN_CACHE_MS) {
            return (String) c[1];
        }
        String kq;
        switch (khoa) {
            case "tinh": kq = layTinh(); break;
            case "quan": kq = layQuan(id); break;
            default: kq = layPhuong(id); break;
        }
        if (kq != null && MA_200.matcher(kq).find()) {   // chỉ lưu khi GHN trả thành công
            CACHE.put(khoa + id, new Object[]{System.currentTimeMillis(), kq});
        }
        return kq;
    }

    public static String layTinhCache() throws IOException, InterruptedException { return tuCache("tinh", 0); }
    public static String layQuanCache(int tinhId) throws IOException, InterruptedException { return tuCache("quan", tinhId); }
    public static String layPhuongCache(int quanId) throws IOException, InterruptedException { return tuCache("phuong", quanId); }

    /** Escape chuỗi để nhúng vào JSON tự tạo (dùng cho thông báo lỗi). */
    public static String escapeJson(String s) {
        if (s == null) {
            return "";
        }
        StringBuilder sb = new StringBuilder();
        for (char c : s.toCharArray()) {
            switch (c) {
                case '"': sb.append("\\\""); break;
                case '\\': sb.append("\\\\"); break;
                case '\n': sb.append("\\n"); break;
                case '\r': break;
                default: sb.append(c);
            }
        }
        return sb.toString();
    }

    private static final Pattern SO_NGUYEN = Pattern.compile("\\d+");

    /** Chỉ cho số nguyên dương (tránh đưa chuỗi lạ vào lệnh gọi). */
    public static int docInt(String s, int macDinh) {
        if (s == null) {
            return macDinh;
        }
        Matcher m = SO_NGUYEN.matcher(s.trim());
        return m.matches() && s.trim().length() < 10 ? Integer.parseInt(s.trim()) : macDinh;
    }
}
