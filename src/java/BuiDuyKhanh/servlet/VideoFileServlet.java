package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.io.RandomAccessFile;
import modeldao.VideoGioiThieuDAO;
import util.AdminGuard;
import util.VideoStorage;

/**
 * Phát file video đã tải lên: /videofile/ten_file.mp4
 *  - Hỗ trợ HTTP Range (khách tua video được, trình duyệt phát ngay không phải tải hết).
 *  - Chỉ phát file thuộc video ĐÃ ĐĂNG; ADMIN đang đăng nhập xem được cả video nháp (xem trước).
 *  - Tên file chỉ gồm chữ / số / _ - . và đuôi mp4 / webm / ogv (chặn đường dẫn lạ).
 */
@WebServlet(name = "VideoFileServlet", urlPatterns = {"/videofile/*"})
public class VideoFileServlet extends HttpServlet {

    private final VideoGioiThieuDAO dao = new VideoGioiThieuDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String path = request.getPathInfo();
        String ten = path == null ? null : path.substring(1);
        if (!VideoStorage.tenFileHopLe(ten)) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        boolean duocPhep = dao.coFileDaDang(ten) || (AdminGuard.laAdmin(request) && dao.coFileTrongHeThong(ten));
        File f = new File(VideoStorage.getThuMuc(), ten);
        if (!duocPhep || !f.isFile()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        long dai = f.length();
        String duoi = ten.substring(ten.lastIndexOf('.') + 1).toLowerCase();
        response.setContentType("webm".equals(duoi) ? "video/webm" : "ogv".equals(duoi) ? "video/ogg" : "video/mp4");
        response.setHeader("Accept-Ranges", "bytes");
        response.setHeader("X-Content-Type-Options", "nosniff");
        response.setHeader("Cache-Control", "private, max-age=3600");

        long tu = 0;
        long den = dai - 1;
        String range = request.getHeader("Range");
        boolean coRange = false;
        if (range != null && range.startsWith("bytes=") && !range.contains(",")) {
            try {
                String[] p = range.substring(6).trim().split("-", -1);
                if (p[0].isEmpty()) {                       // bytes=-N : N byte cuối
                    long n = Long.parseLong(p[1]);
                    tu = Math.max(0, dai - n);
                } else {
                    tu = Long.parseLong(p[0]);
                    if (p.length > 1 && !p[1].isEmpty()) {
                        den = Math.min(Long.parseLong(p[1]), dai - 1);
                    }
                }
                if (tu > den || tu >= dai) {
                    response.setHeader("Content-Range", "bytes */" + dai);
                    response.sendError(HttpServletResponse.SC_REQUESTED_RANGE_NOT_SATISFIABLE);
                    return;
                }
                coRange = true;
            } catch (NumberFormatException e) {
                tu = 0;
                den = dai - 1;
            }
        }

        long soByte = den - tu + 1;
        if (coRange) {
            response.setStatus(HttpServletResponse.SC_PARTIAL_CONTENT);
            response.setHeader("Content-Range", "bytes " + tu + "-" + den + "/" + dai);
        }
        response.setHeader("Content-Length", String.valueOf(soByte));

        try (RandomAccessFile raf = new RandomAccessFile(f, "r"); OutputStream out = response.getOutputStream()) {
            raf.seek(tu);
            byte[] buf = new byte[64 * 1024];
            long conLai = soByte;
            while (conLai > 0) {
                int doc = raf.read(buf, 0, (int) Math.min(buf.length, conLai));
                if (doc < 0) {
                    break;
                }
                out.write(buf, 0, doc);
                conLai -= doc;
            }
        } catch (IOException e) {
            // khách tua / đóng trang giữa chừng: bỏ qua
        }
    }
}
