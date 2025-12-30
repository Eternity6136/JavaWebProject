<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="util.DBUtil" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>编辑用户 - 会议室管理系统（管理员）</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://cdn.jsdelivr.net/npm/font-awesome@4.7.0/css/font-awesome.min.css" rel="stylesheet">
    <script>
        tailwind.config = {
            theme: {
                extend: {
                    colors: {
                        primary: '#165DFF',
                    },
                }
            }
        }
    </script>
    <style type="text/tailwindcss">
        @layer utilities {
            .form-card { @apply bg-white rounded-2xl shadow-md p-8 w-full max-w-2xl mx-auto; }
            .input-field { @apply w-full px-4 py-3 rounded-lg border border-gray-300 focus:border-primary focus:ring-2 focus:ring-primary/20 outline-none transition-all; }
            .btn-primary { @apply bg-primary text-white py-3 px-6 rounded-lg font-medium hover:bg-primary/90 transition-all; }
            .btn-cancel { @apply border border-gray-300 text-gray-700 py-3 px-6 rounded-lg font-medium hover:bg-gray-50 transition-all; }
        }
    </style>
</head>
<body class="bg-gray-50 min-h-screen p-4">
    <div class="form-card">
        <div class="flex items-center gap-3 mb-6">
            <i class="fa fa-pencil text-2xl text-primary"></i>
            <h1 class="text-xl font-bold text-gray-800">编辑用户</h1>
        </div>

        <!-- 提示信息 -->
        <% 
            String successMsg = (String) request.getAttribute("successMsg");
            String errorMsg = (String) request.getAttribute("errorMsg");
            if (successMsg != null && !successMsg.isEmpty()) {
        %>
            <div class="bg-green-50 border border-green-200 text-green-700 px-4 py-3 rounded mb-6">
                <i class="fa fa-check-circle mr-2"></i><%= successMsg %>
            </div>
        <% } %>
        <% if (errorMsg != null && !errorMsg.isEmpty()) { %>
            <div class="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded mb-6">
                <i class="fa fa-exclamation-circle mr-2"></i><%= errorMsg %>
            </div>
        <% } %>

        <%
            // 1. 验证管理员登录状态
            if (session.getAttribute("username") == null || !"admin".equals(session.getAttribute("role"))) {
                response.sendRedirect("login.jsp");
                return;
            }

            // 2. 获取要编辑的用户ID（从列表页跳转携带）
            String userIdStr = request.getParameter("id");
            if (userIdStr == null || userIdStr.trim().isEmpty()) {
        %>
                <div class="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded text-center">
                    <i class="fa fa-exclamation-circle mr-2"></i>用户ID不存在，请从用户列表进入
                </div>
                <div class="text-center mt-4">
                    <a href="adminUserManage.jsp" class="text-primary hover:underline">返回用户管理</a>
                </div>
        <%
                return;
            }

            // 3. 查询当前用户信息（用于回显到表单）
            Map<String, Object> user = null;
            try {
                user = DBUtil.queryOne(
                    "SELECT id, username, role FROM user WHERE id = ?",
                    Integer.parseInt(userIdStr)
                );
            } catch (NumberFormatException e) {
        %>
                <div class="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded text-center">
                    <i class="fa fa-exclamation-circle mr-2"></i>用户ID格式错误
                </div>
        <%
                return;
            } catch (Exception e) {
                e.printStackTrace();
        %>
                <div class="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded text-center">
                    <i class="fa fa-exclamation-circle mr-2"></i>用户数据加载失败，请稍后重试
                </div>
        <%
                return;
            }

            // 4. 若用户不存在，提示并跳转
            if (user == null) {
        %>
                <div class="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded text-center">
                    <i class="fa fa-exclamation-circle mr-2"></i>该用户不存在或已被删除
                </div>
                <div class="text-center mt-4">
                    <a href="adminUserManage.jsp" class="text-primary hover:underline">返回用户管理</a>
                </div>
        <%
                return;
            }
        %>

        <!-- 5. 编辑表单：提交至处理逻辑页，携带用户ID -->
        <form action="doEditUser.jsp?id=<%= user.get("id") %>" method="post">
            <div class="mb-6">
                <label for="username" class="block text-gray-700 mb-2">用户名（不可修改）</label>
                <!-- 用户名设为只读，避免修改导致唯一性问题 -->
                <input type="text" id="username" name="username" class="input-field" 
                       value="<%= user.get("username") %>" readonly>
            </div>

            <div class="mb-6">
                <label for="password" class="block text-gray-700 mb-2">密码（为空则不修改）</label>
                <input type="password" id="password" name="password" class="input-field" 
                       placeholder="如需修改密码，请输入新密码（不超过50字）" maxlength="50">
            </div>

            <div class="mb-6">
                <label for="role" class="block text-gray-700 mb-2">用户角色</label>
                <select id="role" name="role" class="input-field" required>
                    <!-- 回显当前角色（选中状态） -->
                    <option value="user" <%= "user".equals(user.get("role")) ? "selected" : "" %>>普通用户</option>
                    <option value="admin" <%= "admin".equals(user.get("role")) ? "selected" : "" %>>管理员</option>
                </select>
            </div>

            <div class="flex gap-4 justify-end">
                <a href="adminUserManage.jsp" class="btn-cancel">返回</a>
                <button type="submit" class="btn-primary">保存修改</button>
            </div>
        </form>
    </div>
</body>
</html>