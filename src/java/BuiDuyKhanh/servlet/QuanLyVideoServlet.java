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
import java.util.ArrayList;
import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.Set;
import model.VideoGioiThieu;
import modeldao.VideoGioiThieuDAO;
import util.AdminGuard;
import util.ImageStorage;
import util.VideoStorage;

/**
 * Trang admin: quản lý VIDEO GIỚI THIỆU SẢN PHẨM.
 * Nguồn video: link YouTube hoặc tải file mp4 / webm / ogv. Mỗi video tùy chọn hiện ở trang chủ / trang sản phẩm /
 * gắn vào sản phẩm cụ thể / lưu nháp. Thêm / sửa / đăng - gỡ (nháp) / xóa. Chỉ vai trò ADMIN được vào.
 */
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024 * 2,      // 2MB
        maxFileSize = 1024L * 1024 * 200,         // 200MB / file video
        maxRequestSize = 1024L * 1024 * 210
)
@WebServlet(name = "QuanLyVideoServlet", urlPatterns = {"/quanlyvideo"})
public class QuanLyVideoServlet extends HttpServlet {

    private static final int MAX_TIEUDE = 200;
    private static final int MAX_MOTA = 500;
    private static final long MAX_ANH = 10L * 1024 * 1024;

    private final VideoGioiThieuDAO dao = new VideoGioiThieuDAO();

    private static String locHopLe(String loc) {
        if ("TRANGCHU".equals(loc) || "SANPHAM".equals(loc) || "GANSP".equals(loc) || "NHAP".equals(loc)) {
            return loc;
        }
        return "";
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdmin(request, response)) {
            return;
        }
        HttpSession session = request.getSession();
        String loc = locHopLe(request.getParameter("loc"));

        Object nhap = session.getAttribute("videoNhap");     // lần lưu trước lỗi -> giữ lại chữ đã nhập
        if (nhap != null) {
            session.removeAttribute("videoNhap");
            request.setAttribute("vdSua", nhap);
        } else if ("edit".equals(request.getParameter("action"))) {
            try {
                request.setAttribute("vdSua", dao.getVideo(Integer.parseInt(request.getParameter("id"))));
            } catch (NumberFormatException e) {
                // bỏ qua: hiện form thêm mới
            }
        }
        request.setAttribute("dsVideo", dao.getDanhSach(loc));
        request.setAttribute("locVd", loc);
        request.setAttribute("dsTenSanPham", dao.getTenSanPhamCoTheGan());
        request.getRequestDispatcher("/view/quanlyvideo.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdmin(request, response)) {
            return;
        }
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        String action = request.getParameter("action");
        String quayLai = "";
        VideoGioiThieu dangNhap = null;
        String fileMoiDaLuu = null;       // file video vừa tải lên: nếu lưu DB lỗi thì xóa đi cho khỏi rác

        try {
            switch (action == null ? "" : action) {
                case "them":
                case "sua": {
                    boolean laSua = "sua".equals(action);
                    VideoGioiThieu v = new VideoGioiThieu();
                    dangNhap = v;
                    VideoGioiThieu cu = null;
                    if (laSua) {
                        v.setId(Integer.parseInt(request.getParameter("id")));
                        cu = dao.getVideo(v.getId());
                        if (cu == null) {
                            session.setAttribute("error", "Không tìm thấy video.");
                            break;
                        }
                        v.setHinhanh(cu.getHinhanh());
                        v.setLoai(cu.getLoai());
                        v.setNguon(cu.getNguon());
                        quayLai = "?action=edit&id=" + v.getId();
                    }
                    v.setTieude(cat(request.getParameter("tieude"), MAX_TIEUDE));
                    v.setMota(cat(request.getParameter("mota"), MAX_MOTA));
                    v.setDang(request.getParameter("dang") != null);
                    v.setHienTrangChu(request.getParameter("hienTrangChu") != null);
                    v.setHienSanPham(request.getParameter("hienSanPham") != null);
                    String thutu = request.getParameter("thutu");
                    v.setThutu(thutu == null || thutu.trim().isEmpty() ? 0 : Integer.parseInt(thutu.trim()));

                    Set<String> hopLe = new HashSet<>(dao.getTenSanPhamCoTheGan());
                    Set<String> chon = new LinkedHashSet<>();
                    String[] ten = request.getParameterValues("sanpham");
                    if (ten != null) {
                        for (String t : ten) {
                            if (t != null && hopLe.contains(t)) {
                                chon.add(t);
                            }
                        }
                    }
                    v.setDsSanPham(new ArrayList<>(chon));

                    if (v.getTieude() == null) {
                        session.setAttribute("error", "Vui lòng nhập tiêu đề video.");
                        break;
                    }

                    // ---- nguồn video ----
                    String loai = "file".equals(request.getParameter("loai")) ? VideoGioiThieu.FILE : VideoGioiThieu.YOUTUBE;
                    String fileCuCanXoa = null;
                    if (VideoGioiThieu.YOUTUBE.equals(loai)) {
                        String id = VideoGioiThieu.trichYoutubeId(request.getParameter("youtube"));
                        if (id == null) {
                            session.setAttribute("error", "Link YouTube không hợp lệ. Dán link dạng https://www.youtube.com/watch?v=... hoặc https://youtu.be/...");
                            break;
                        }
                        if (cu != null && cu.isFile()) {
                            fileCuCanXoa = cu.getNguon();
                        }
                        v.setLoai(VideoGioiThieu.YOUTUBE);
                        v.setNguon(id);
                    } else {
                        Part partVideo = request.getPart("videofile");
                        boolean coFile = partVideo != null && partVideo.getSize() > 0;
                        if (coFile) {
                            fileMoiDaLuu = VideoStorage.luu(partVideo);
                            if (cu != null && cu.isFile()) {
                                fileCuCanXoa = cu.getNguon();
                            }
                            v.setLoai(VideoGioiThieu.FILE);
                            v.setNguon(fileMoiDaLuu);
                        } else if (cu != null && cu.isFile()) {
                            v.setLoai(VideoGioiThieu.FILE);      // giữ file cũ
                            v.setNguon(cu.getNguon());
                        } else {
                            session.setAttribute("error", "Vui lòng chọn file video (mp4, webm hoặc ogv) để tải lên.");
                            break;
                        }
                    }

                    // ---- ảnh bìa (không bắt buộc) ----
                    Part partAnh = request.getPart("hinhanh");
                    boolean coAnh = partAnh != null && partAnh.getSize() > 0;
                    boolean xoaAnh = request.getParameter("xoaanh") != null;
                    if (coAnh && partAnh.getSize() > MAX_ANH) {
                        session.setAttribute("error", "Ảnh bìa quá lớn (tối đa 10MB).");
                        break;
                    }
                    if (xoaAnh) {
                        v.setHinhanh(null);
                    }
                    if (coAnh) {
                        v.setHinhanh(ImageStorage.luuAnh(partAnh, "video_"));
                    }

                    if (laSua) {
                        boolean ok = dao.sua(v, coAnh || xoaAnh);
                        session.setAttribute(ok ? "success" : "error",
                                ok ? "Đã cập nhật video." : "Không cập nhật được video (không tìm thấy hoặc lỗi cơ sở dữ liệu).");
                        if (ok) {
                            quayLai = "";
                            dangNhap = null;
                            VideoStorage.xoa(fileCuCanXoa);
                            fileMoiDaLuu = null;
                        }
                    } else {
                        boolean ok = dao.them(v) > 0;
                        session.setAttribute(ok ? "success" : "error",
                                ok ? "Đã thêm video mới." : "Thêm video thất bại. Kiểm tra đã chạy migration_video.sql chưa.");
                        if (ok) {
                            dangNhap = null;
                            fileMoiDaLuu = null;
                        }
                    }
                    break;
                }
                case "dang":
                case "go": {
                    int id = Integer.parseInt(request.getParameter("id"));
                    boolean dang = "dang".equals(action);
                    boolean ok = dao.capNhatDang(id, dang);
                    session.setAttribute(ok ? "success" : "error",
                            ok ? (dang ? "Đã đăng video." : "Đã gỡ video về nháp (khách không còn thấy).") : "Không tìm thấy video.");
                    break;
                }
                case "xoa": {
                    int id = Integer.parseInt(request.getParameter("id"));
                    VideoGioiThieu cu = dao.getVideo(id);
                    boolean ok = dao.xoa(id);
                    if (ok && cu != null && cu.isFile()) {
                        VideoStorage.xoa(cu.getNguon());
                    }
                    session.setAttribute(ok ? "success" : "error", ok ? "Đã xóa video." : "Không tìm thấy video.");
                    break;
                }
                default:
                    break;
            }
        } catch (NumberFormatException e) {
            session.setAttribute("error", "Dữ liệu nhập vào không hợp lệ.");
        } catch (IllegalArgumentException e) {
            session.setAttribute("error", e.getMessage());          // sai định dạng file: thông báo viết sẵn trong Storage
        } catch (IllegalStateException e) {
            session.setAttribute("error", "File quá lớn (video tối đa 200MB, ảnh bìa tối đa 10MB).");
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("error", "Có lỗi xảy ra khi xử lý yêu cầu.");
        }
        if (fileMoiDaLuu != null && session.getAttribute("error") != null) {
            VideoStorage.xoa(fileMoiDaLuu);                         // lưu DB lỗi -> không để file mồ côi
        }
        if (dangNhap != null && session.getAttribute("error") != null) {
            session.setAttribute("videoNhap", dangNhap);
        }
        response.sendRedirect(request.getContextPath() + "/quanlyvideo" + quayLai);
    }

    private static String cat(String s, int max) {
        if (s == null) {
            return null;
        }
        s = s.trim();
        if (s.isEmpty()) {
            return null;
        }
        return s.length() > max ? s.substring(0, max) : s;
    }
}
