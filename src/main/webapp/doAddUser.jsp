<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="util.DBUtil" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.List" %>
<%
    // 设置请求编码
    request.setCharacterEncoding("UTF-8");

    // 验证管理员登录状态
    if (session.getAttribute("username") == null || !"admin".equals(session.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }

    // 获取表单参数
    String username = request.getParameter("username");
    String password = request.getParameter("password");
    String role = request.getParameter("role");

    // 参数验证
    if (username == null || username.trim().isEmpty() || password == null || password.trim().isEmpty() || role == null) {
        request.setAttribute("errorMsg", "用户名、密码和角色不能为空");
        request.getRequestDispatcher("adminAddUser.jsp").forward(request, response);
        return;
    }

    if (username.length() > 50 || password.length() > 50) {
        request.setAttribute("errorMsg", "用户名或密码长度不能超过50字");
        request.getRequestDispatcher("adminAddUser.jsp").forward(request, response);
        return;
    }

    try {
        // 检查用户名是否已存在
        List<Map<String, Object>> existUser = DBUtil.query(
            "SELECT id FROM user WHERE username = ?",
            username
        );
        if (!existUser.isEmpty()) {
            request.setAttribute("errorMsg", "用户名已存在，请更换");
            request.getRequestDispatcher("adminAddUser.jsp").forward(request, response);
            return;
        }

        // 插入用户数据到user表
        String sql = "INSERT INTO user (username, password, role) VALUES (?, ?, ?)";
        int affectedRows = DBUtil.execute(sql, username, password, role);

        if (affectedRows > 0) {
            String from = request.getParameter("from");
            String backUrl = "adminUserManage.jsp";
            if ("home".equals(from)) {
                backUrl = "admin_main.jsp";
            }
            request.setAttribute("successMsg", "用户添加成功！");
            // 携带from参数跳转回添加用户页，保持返回按钮逻辑一致
            request.getRequestDispatcher("adminAddUser.jsp?from=" + from).forward(request, response);
        } else {
            request.setAttribute("errorMsg", "用户添加失败，请稍后重试");
            request.getRequestDispatcher("adminAddUser.jsp").forward(request, response);
        }
    } catch (Exception e) {
        e.printStackTrace();
        request.setAttribute("errorMsg", "数据库错误：" + e.getMessage());
        request.getRequestDispatcher("adminAddUser.jsp").forward(request, response);
    }
%>