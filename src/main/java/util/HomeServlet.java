package util; // 可根据你的项目包结构调整，确保能引用 HomeDataService

import java.io.IOException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

// 首页请求 Servlet（访问路径：http://项目名/home）
@WebServlet("/home")
public class HomeServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    // 初始化 Service 类（复用你的 DBUtil）
    private HomeDataService homeService = new HomeDataService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // 1. 调用 Service 获取数据（全程复用你的 DBUtil，无改动）
        int todayReservation = homeService.getTodayReservation();
        int totalUser = homeService.getTotalUser();
        int pendingFeedback = homeService.getPendingFeedback();
        List<String> recentDates = homeService.getRecentDates();
        List<Integer> recentNums = homeService.getRecentNums();

        // 2. 将数据存入 request 域（传递给 JSP，仅做数据传递，不处理逻辑）
        request.setAttribute("todayReservation", todayReservation);
        request.setAttribute("totalUser", totalUser);
        request.setAttribute("pendingFeedback", pendingFeedback);
        request.setAttribute("recentDates", recentDates);
        request.setAttribute("recentNums", recentNums);

        // 3. 转发到 admin_main.jsp（JSP 仅负责渲染）
        request.getRequestDispatcher("/admin_main.jsp").forward(request, response);
    }
}