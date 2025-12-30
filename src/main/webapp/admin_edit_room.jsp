<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*"%>
<%
// 登录验证（仅管理员可访问）
if (session.getAttribute("username") == null || !"admin".equals(session.getAttribute("role"))) {
    response.sendRedirect("login.jsp");
    return;
}
// 接收会议室ID
String roomId = request.getParameter("roomId");
if (roomId == null || roomId.isEmpty()) {
    response.sendRedirect("admin_main.jsp?content=roomManage&error=1");
    return;
}
// 数据库连接配置：保留 characterEncoding 和 useUnicode
String dbUrl = "jdbc:mysql://localhost:3306/meeting_room_db?useSSL=false&serverTimezone=UTC&characterEncoding=utf8&useUnicode=true";
String dbUser = "root";
String dbPwd = "123456"; // 替换为实际数据库密码
// 查询会议室详情
Connection conn = null;
PreparedStatement pstmt = null;
ResultSet rs = null;
String name = "";
String capacity = "";
String location = "";
String equipment = "";
String status = "";
try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    conn = DriverManager.getConnection(dbUrl, dbUser, dbPwd);
    String sql = "SELECT name, capacity, location, equipment, status FROM meeting_room WHERE id = ?";
    pstmt = conn.prepareStatement(sql);
    pstmt.setInt(1, Integer.parseInt(roomId));
    rs = pstmt.executeQuery();
    if (rs.next()) {
        name = rs.getString("name");
        capacity = rs.getString("capacity");
        location = rs.getString("location");
        equipment = rs.getString("equipment");
        status = rs.getString("status");
    } else {
        response.sendRedirect("admin_main.jsp?content=roomManage&error=2");
        return;
    }
} catch (ClassNotFoundException | SQLException e) {
    e.printStackTrace();
    response.sendRedirect("admin_main.jsp?content=roomManage&error=3");
} finally {
    try {
        if (rs != null) rs.close();
        if (pstmt != null) pstmt.close();
        if (conn != null) conn.close();
    } catch (SQLException e) {
        e.printStackTrace();
    }
}
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>编辑会议室 - 管理员后台</title>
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
            .form-label { @apply block text-sm font-medium text-gray-700 mb-1; }
            .form-input { @apply w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-primary focus:border-primary; }
            .btn-primary { @apply bg-primary text-white px-4 py-2 rounded-md hover:bg-primary/90 transition-colors; }
        }
    </style>
</head>
<body class="bg-gray-50">
    <div class="max-w-2xl mx-auto bg-white rounded-xl shadow-sm p-6 mt-8">
        <h2 class="text-xl font-bold text-gray-800 flex items-center mb-6">
            <i class="fa fa-edit text-primary mr-2"></i>编辑会议室
        </h2>
        <!-- 关键修复：添加 enctype="application/x-www-form-urlencoded;charset=UTF-8" 强制表单提交编码 -->
        <form action="admin_update_room.jsp" method="post" enctype="application/x-www-form-urlencoded;charset=UTF-8">
            <input type="hidden" name="roomId" value="<%=roomId%>">
            <div class="mb-4">
                <label for="name" class="form-label">会议室名称</label>
                <input type="text" id="name" name="name" value="<%=name%>" class="form-input" required>
            </div>
            <div class="mb-4">
                <label for="capacity" class="form-label">容纳人数</label>
                <input type="number" id="capacity" name="capacity" value="<%=capacity%>" class="form-input" required>
            </div>
            <div class="mb-4">
                <label for="location" class="form-label">所在位置</label>
                <input type="text" id="location" name="location" value="<%=location%>" class="form-input" required>
            </div>
            <div class="mb-4">
                <label for="equipment" class="form-label">配备设备（多个设备用逗号分隔）</label>
                <input type="text" id="equipment" name="equipment" value="<%=equipment%>" class="form-input">
            </div>
            <div class="mb-6">
                <label class="form-label">状态</label>
                <div class="flex space-x-4">
                    <div class="flex items-center">
                        <input type="radio" id="available" name="status" value="available" <%=status.equals("available") ? "checked" : ""%> class="mr-2">
                        <label for="available">可用</label>
                    </div>
                    <div class="flex items-center">
                        <input type="radio" id="maintenance" name="status" value="maintenance" <%=status.equals("maintenance") ? "checked" : ""%> class="mr-2">
                        <label for="maintenance">维护中</label>
                    </div>
                </div>
            </div>
            <div class="flex justify-end gap-3">
                <a href="admin_main.jsp?content=roomManage" class="px-4 py-2 border border-gray-300 rounded-md hover:bg-gray-50 transition-colors">取消</a>
                <button type="submit" class="btn-primary">保存修改</button>
            </div>
        </form>
    </div>
</body>
</html>