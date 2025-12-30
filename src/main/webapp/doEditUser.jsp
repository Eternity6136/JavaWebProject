<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="util.DBUtil" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%
    // 设置请求编码
    request.setCharacterEncoding("UTF-8");

    // 1. 验证管理员登录状态
    if (session.getAttribute("username") == null || !"admin".equals(session.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }

    // 2. 获取用户ID和表单参数
    String userIdStr = request.getParameter("id");
    String username = request.getParameter("username"); // 只读字段，仅用于验证
    String password = request.getParameter("password"); // 可为空（空则不修改）
    String role = request.getParameter("role");

    // 3. 验证基础参数
    if (userIdStr == null || userIdStr.trim().isEmpty() || username == null || role == null) {
        request.setAttribute("errorMsg", "参数不完整，无法修改");
        request.getRequestDispatcher("adminEditUser.jsp?id=" + userIdStr).forward(request, response);
        return;
    }

    int userId;
    try {
        userId = Integer.parseInt(userIdStr);
    } catch (NumberFormatException e) {
        request.setAttribute("errorMsg", "用户ID格式错误");
        request.getRequestDispatcher("adminUserManage.jsp").forward(request, response);
        return;
    }

    try {
        // 4. 构建SQL：根据密码是否为空，决定是否更新密码
        String sql;
        Object[] params;

        if (password == null || password.trim().isEmpty()) {
            // 密码为空 → 仅更新角色
            sql = "UPDATE user SET role = ? WHERE id = ?";
            params = new Object[]{role, userId};
        } else {
            // 密码不为空 → 同时更新密码和角色（密码长度验证）
            if (password.length() > 50) {
                request.setAttribute("errorMsg", "密码长度不能超过50字");
                request.getRequestDispatcher("adminEditUser.jsp?id=" + userId).forward(request, response);
                return;
            }
            sql = "UPDATE user SET password = ?, role = ? WHERE id = ?";
            params = new Object[]{password, role, userId};
        }

        // 5. 执行更新操作
        int affectedRows = DBUtil.execute(sql, params);

        if (affectedRows > 0) {
            // 更新成功 → 提示并返回用户管理列表
            request.setAttribute("successMsg", "用户修改成功！");
            request.getRequestDispatcher("adminUserManage.jsp").forward(request, response);
        } else {
            // 更新失败（用户不存在或未修改内容）
            request.setAttribute("errorMsg", "用户修改失败（用户不存在或未修改内容）");
            request.getRequestDispatcher("adminEditUser.jsp?id=" + userId).forward(request, response);
        }
    } catch (Exception e) {
        e.printStackTrace();
        // 数据库错误 → 回显编辑页并提示
        request.setAttribute("errorMsg", "数据库错误：" + e.getMessage());
        request.getRequestDispatcher("adminEditUser.jsp?id=" + userId).forward(request, response);
    }
%>