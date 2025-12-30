<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    // 设置请求编码
    request.setCharacterEncoding("UTF-8");
    
    // 获取表单参数
    String username = request.getParameter("username");
    String password = request.getParameter("password");
    String role = request.getParameter("role");
    
    // 数据库连接信息（替换为你的配置）
    String driver = "com.mysql.cj.jdbc.Driver";
    String url = "jdbc:mysql://localhost:3306/meeting_room_db?useUnicode=true&characterEncoding=utf8&serverTimezone=UTC";
    String dbUser = "root";      // 你的数据库用户名
    String dbPassword = "123456"; // 你的数据库密码
    
    // 数据库连接对象
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    
    try {
        // 加载驱动并建立连接
        Class.forName(driver);
        conn = DriverManager.getConnection(url, dbUser, dbPassword);
        
        // 查询用户（仅验证4个核心字段）
        String sql = "SELECT id, username, role FROM user WHERE username = ? AND password = ? AND role = ?";
        pstmt = conn.prepareStatement(sql);
        pstmt.setString(1, username);
        pstmt.setString(2, password);
        pstmt.setString(3, role);
        rs = pstmt.executeQuery();
        
        // 验证结果
        if (rs.next()) {
            // 登录成功，存储用户信息到Session
            session.setAttribute("userId", rs.getInt("id"));
            session.setAttribute("username", rs.getString("username"));
            session.setAttribute("role", rs.getString("role"));
            
            // 跳转对应页面
            if ("admin".equals(role)) {
                response.sendRedirect("admin_main.jsp");
            } else {
                response.sendRedirect("user_main.jsp");
            }
        } else {
            // 登录失败
            request.setAttribute("errorMsg", "用户名/密码错误或角色不匹配");
            request.getRequestDispatcher("login.jsp").forward(request, response);
        }
    } catch (ClassNotFoundException e) {
        request.setAttribute("errorMsg", "数据库驱动未找到: " + e.getMessage());
        request.getRequestDispatcher("login.jsp").forward(request, response);
    } catch (SQLException e) {
        request.setAttribute("errorMsg", "数据库错误: " + e.getMessage());
        request.getRequestDispatcher("login.jsp").forward(request, response);
    } finally {
        // 关闭资源
        try {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
            if (conn != null) conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
%>