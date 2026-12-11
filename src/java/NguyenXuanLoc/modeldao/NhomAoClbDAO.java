package modeldao;

import java.text.Normalizer;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;

import model.NhomAoClb;
import model.ThietKeIn;
import model.nguoidung;

/** Gom áo CLB (danh mục có chữ "CLB") theo tên sản phẩm, mỗi mẫu gồm nhiều size. */
public class NhomAoClbDAO {

    private static final List<String> THU_TU_SIZE =
            Arrays.asList("XS", "S", "M", "L", "XL", "XXL", "2XL", "3XL", "XXXL", "4XL");

    /** Bỏ dấu + chữ thường để so khớp tên CLB trong tên sản phẩm. */
    public static String chuanHoa(String s) {
        if (s == null) {
            return "";
        }
        String n = Normalizer.normalize(s, Normalizer.Form.NFD)
                .replaceAll("\\p{M}+", "")
                .replace('đ', 'd').replace('Đ', 'D')
                .toLowerCase();
        return n.replaceAll("\\s+", " ").trim();
    }

    private static int hangSize(String size) {
        int i = THU_TU_SIZE.indexOf(size == null ? "" : size.trim().toUpperCase());
        return i < 0 ? 99 : i;
    }

    public static boolean laDanhMucClb(String danhmuc) {
        return chuanHoa(danhmuc).contains("clb");
    }

    /**
     * @param dsMau các mẫu in đang bán (lấy tên CLB để nhận diện CLB của từng áo)
     */
    public ArrayList<NhomAoClb> layDanhSach(List<ThietKeIn> dsMau) {

        List<String> dsClb = new ArrayList<>();
        if (dsMau != null) {
            for (ThietKeIn m : dsMau) {
                if (m.getClb() != null && !m.getClb().trim().isEmpty() && !dsClb.contains(m.getClb().trim())) {
                    dsClb.add(m.getClb().trim());
                }
            }
        }

        LinkedHashMap<String, NhomAoClb> nhom = new LinkedHashMap<>();

        for (nguoidung sp : new nguoidungdao().sp()) {

            if (!laDanhMucClb(sp.getDanhmuc()) || "0".equals(sp.getTrangthai())) {
                continue; // không phải áo CLB hoặc đã ngừng bán
            }

            NhomAoClb g = nhom.get(sp.getTensanpham());
            if (g == null) {
                g = new NhomAoClb();
                g.setTensanpham(sp.getTensanpham());
                g.setHinhanh(sp.getHinhanh());
                g.setDanhmuc(sp.getDanhmuc());
                String ten = chuanHoa(sp.getTensanpham());
                String khop = "";
                for (String clb : dsClb) { // ưu tiên tên CLB dài nhất khớp được
                    if (ten.contains(chuanHoa(clb)) && clb.length() > khop.length()) {
                        khop = clb;
                    }
                }
                g.setClb(khop);
                nhom.put(sp.getTensanpham(), g);
            }

            boolean banDuoc = "1".equals(sp.getTrangthai()) && sp.getSoluongsanpham() > 0;
            g.getSizes().add(new NhomAoClb.SizeAo(sp.getMasanpham(), sp.getKichco(),
                    sp.getSoluongsanpham(), sp.getGiasanpham(), banDuoc));
        }

        ArrayList<NhomAoClb> kq = new ArrayList<>();
        for (NhomAoClb g : nhom.values()) {
            g.getSizes().sort(new Comparator<NhomAoClb.SizeAo>() {
                @Override
                public int compare(NhomAoClb.SizeAo a, NhomAoClb.SizeAo b) {
                    int c = Integer.compare(hangSize(a.getKichco()), hangSize(b.getKichco()));
                    return c != 0 ? c : String.valueOf(a.getKichco()).compareTo(String.valueOf(b.getKichco()));
                }
            });
            kq.add(g);
        }
        return kq;
    }
}
