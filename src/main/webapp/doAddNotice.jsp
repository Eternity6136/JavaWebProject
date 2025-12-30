<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="util.DBUtil" %>
<%
    // 设置请求编码
    request.setCharacterEncoding("UTF-8");

    // 验证登录状态（仅管理员可操作）
    if (session.getAttribute("username") == null || !"admin".equals(session.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }

    // 获取表单参数
    String title = request.getParameter("title");
    String content = request.getParameter("content");
    Integer adminId = (Integer) session.getAttribute("userId"); // 从Session获取管理员ID

    // 参数验证
    if (title == null || title.trim().isEmpty() || content == null || content.trim().isEmpty()) {
        request.setAttribute("errorMsg", "公告标题和内容不能为空");
        request.getRequestDispatcher("addNotice.jsp").forward(request, response);
        return;
    }

    if (title.length() > 100) {
        request.setAttribute("errorMsg", "公告标题不能超过100字");
        request.getRequestDispatcher("addNotice.jsp").forward(request, response);
        return;
    }

    try {
        // 插入公告数据到notice表
        String sql = "INSERT INTO notice (title, content, admin_id, publish_time, status) " +
                     "VALUES (?, ?, ?, NOW(), 1)";
        int affectedRows = DBUtil.execute(sql, title, content, adminId);

        if (affectedRows > 0) {
            request.setAttribute("successMsg", "公告发布成功！");
            request.getRequestDispatcher("addNotice.jsp").forward(request, response);
        } else {
            request.setAttribute("errorMsg", "公告发布失败，请稍后重试");
            request.getRequestDispatcher("addNotice.jsp").forward(request, response);
        }
    } catch (Exception e) {
        e.printStackTrace();
        request.setAttribute("errorMsg", "数据库错误：" + e.getMessage());
        request.getRequestDispatcher("addNotice.jsp").forward(request, response);
    }
%>