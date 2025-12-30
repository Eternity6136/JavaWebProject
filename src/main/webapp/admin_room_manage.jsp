<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*"%>
<%@ page import="java.util.ArrayList"%>
<%@ page import="java.util.List"%>
<%
// 1. 登录验证：仅管理员可访问
if (session.getAttribute("username") == null || !"admin".equals(session.getAttribute("role"))) {
    response.sendRedirect("login.jsp");
    return;
}
// 2. 数据库连接配置：保留 UTF-8 编码参数
String dbUrl = "jdbc:mysql://localhost:3306/meeting_room_db?useSSL=false&serverTimezone=UTC&characterEncoding=utf8&useUnicode=true";
String dbUser = "root";
String dbPwd = "123456"; // 替换为实际数据库密码
List<List<String>> roomList = new ArrayList<>(); // 存储会议室数据
String queryError = ""; // 异常提示

// 3. 处理删除操作（原有逻辑不变）
String deleteId = request.getParameter("deleteId");
if (deleteId != null && !deleteId.isEmpty()) {
    Connection deleteConn = null;
    PreparedStatement deletePstmt = null;
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        deleteConn = DriverManager.getConnection(dbUrl, dbUser, dbPwd);
        // 检查关联预约（避免外键约束报错）
        String checkReservationSql = "SELECT COUNT(*) FROM reservation WHERE room_id = ?";
        PreparedStatement checkPstmt = deleteConn.prepareStatement(checkReservationSql);
        checkPstmt.setInt(1, Integer.parseInt(deleteId));
        ResultSet checkRs = checkPstmt.executeQuery();
        if (checkRs.next() && checkRs.getInt(1) > 0) {
            response.sendRedirect("admin_main.jsp?content=roomManage&deleteError=1");
            return;
        }
        // 执行删除
        String deleteSql = "DELETE FROM meeting_room WHERE id = ?";
        deletePstmt = deleteConn.prepareStatement(deleteSql);
        deletePstmt.setInt(1, Integer.parseInt(deleteId));
        deletePstmt.executeUpdate();
        response.sendRedirect("admin_main.jsp?content=roomManage&deleteSuccess=1");
        return;
    } catch (ClassNotFoundException | SQLException e) {
        e.printStackTrace();
        response.sendRedirect("admin_main.jsp?content=roomManage&deleteError=1");
    } finally {
        // 关闭删除操作的资源
        try {
            if (deletePstmt != null) deletePstmt.close();
            if (deleteConn != null) deleteConn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}

// 4. 核心：查询会议室数据（修复变量名错误：conn → queryConn）
Connection queryConn = null; // 查询专属连接变量
PreparedStatement queryPstmt = null;
ResultSet queryRs = null;
try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    queryConn = DriverManager.getConnection(dbUrl, dbUser, dbPwd); // 初始化查询连接
    String querySql = "SELECT id, name, capacity, location, equipment, status, create_time " +
                      "FROM meeting_room ORDER BY create_time DESC";
    // 修复点：用 queryConn（已定义的查询连接）创建 PreparedStatement，而非未定义的 conn
    queryPstmt = queryConn.prepareStatement(querySql); 
    queryRs = queryPstmt.executeQuery();
    
    // 遍历结果集封装数据
    while (queryRs.next()) {
        List<String> room = new ArrayList<>();
        room.add(queryRs.getString("id")); // 0: 会议室ID
        room.add(queryRs.getString("name")); // 1: 名称
        room.add(queryRs.getString("capacity")); // 2: 容纳人数
        room.add(queryRs.getString("location")); // 3: 位置
        // 处理设备字段（避免 null 显示异常）
        String equipment = queryRs.getString("equipment");
        room.add(equipment != null && !equipment.isEmpty() ? equipment : "无特殊设备"); // 4: 设备
        // 处理状态字段（枚举值转中文）
        String status = queryRs.getString("status");
        String statusText = "available".equals(status) ? "可用" : 
                           "maintenance".equals(status) ? "维护中" : "占用中";
        room.add(statusText); // 5: 状态
        // 处理创建时间（只保留日期）
        String createTime = queryRs.getString("create_time").split(" ")[0];
        room.add(createTime); // 6: 创建时间
        roomList.add(room);
    }
} catch (ClassNotFoundException e) {
    queryError = "数据库驱动加载失败，请检查驱动包！";
    e.printStackTrace();
} catch (SQLException e) {
    queryError = "数据库查询异常：" + e.getMessage();
    e.printStackTrace();
} finally {
    // 关闭查询操作的资源（避免泄漏）
    try {
        if (queryRs != null) queryRs.close();
        if (queryPstmt != null) queryPstmt.close();
        if (queryConn != null) queryConn.close();
    } catch (SQLException e) {
        e.printStackTrace();
    }
}

// 5. 操作结果提示（原有逻辑不变）
String successMsg = request.getParameter("success") != null ? "会议室添加成功！" : "";
String deleteSuccess = request.getParameter("deleteSuccess") != null ? "会议室删除成功！" : "";
String deleteError = request.getParameter("deleteError") != null ? "会议室删除失败，请先删除关联预约！" : "";
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>会议室管理 - 管理员后台</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://cdn.jsdelivr.net/npm/font-awesome@4.7.0/css/font-awesome.min.css" rel="stylesheet">
    <script>
        tailwind.config = {
            theme: {
                extend: {
                    colors: {
                        primary: '#165DFF',
                        secondary: '#36CFC9',
                        danger: '#F53F3F',
                        success: '#00B42A'
                    },
                }
            }
        }
    </script>
    <style type="text/tailwindcss">
        @layer utilities {
            .table-cell { @apply px-4 py-3 border-b border-gray-200 text-sm; }
            .table-header { @apply px-4 py-3 border-b border-gray-200 text-sm font-medium text-gray-700 bg-gray-50; }
            .btn-sm { @apply px-3 py-1 rounded text-sm transition-colors; }
            .btn-primary-sm { @apply bg-primary/10 text-primary hover:bg-primary/20; }
            .btn-danger-sm { @apply bg-danger/10 text-danger hover:bg-danger/20; }
            .alert-box { @apply px-4 py-3 rounded-lg flex items-center mb-4 text-sm; }
        }
    </style>
</head>
<body>
    <div class="bg-white rounded-xl shadow-sm p-6">
        <!-- 标题与添加按钮 -->
        <div class="flex flex-col md:flex-row md:justify-between md:items-center mb-6 gap-4">
            <h2 class="text-xl font-bold text-gray-800 flex items-center">
                <i class="fa fa-building-o text-primary mr-2"></i>会议室管理
            </h2>
            <a href="admin_add_room.jsp" class="bg-primary text-white px-4 py-2 rounded-lg hover:bg-primary/90 transition-colors flex items-center justify-center gap-2 w-full md:w-auto">
                <i class="fa fa-plus"></i> 添加新会议室
            </a>
        </div>

        <!-- 提示框（按优先级显示） -->
        <% if (!queryError.isEmpty()) { %>
        <div class="alert-box bg-danger/5 border border-danger/20 text-danger">
            <i class="fa fa-exclamation-circle mr-2"></i>
            <span><%=queryError%></span>
        </div>
        <% } else if (!successMsg.isEmpty()) { %>
        <div class="alert-box bg-success/5 border border-success/20 text-success">
            <i class="fa fa-check-circle mr-2"></i>
            <span><%=successMsg%></span>
        </div>
        <% } else if (!deleteSuccess.isEmpty()) { %>
        <div class="alert-box bg-success/5 border border-success/20 text-success">
            <i class="fa fa-check-circle mr-2"></i>
            <span><%=deleteSuccess%></span>
        </div>
        <% } else if (!deleteError.isEmpty()) { %>
        <div class="alert-box bg-danger/5 border border-danger/20 text-danger">
            <i class="fa fa-exclamation-circle mr-2"></i>
            <span><%=deleteError%></span>
        </div>
        <% } %>

        <!-- 会议室列表表格 -->
        <div class="overflow-x-auto">
            <table class="w-full min-w-[800px]">
                <thead>
                    <tr>
                        <th class="table-header w-12 text-center">#</th>
                        <th class="table-header">会议室名称</th>
                        <th class="table-header text-center">容纳人数</th>
                        <th class="table-header">所在位置</th>
                        <th class="table-header">配备设备</th>
                        <th class="table-header text-center">状态</th>
                        <th class="table-header text-center">创建时间</th>
                        <th class="table-header text-center w-24">操作</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (roomList.isEmpty() && queryError.isEmpty()) { %>
                    <!-- 无数据时显示 -->
                    <tr>
                        <td class="table-cell text-center" colspan="8">
                            <div class="flex flex-col items-center py-8 text-gray-500">
                                <i class="fa fa-folder-open-o text-4xl mb-2"></i>
                                <span>暂无会议室数据，请点击"添加新会议室"创建</span>
                            </div>
                        </td>
                    </tr>
                    <% } else if (!roomList.isEmpty()) { %>
                    <!-- 有数据时循环渲染 -->
                    <% for (int i = 0; i < roomList.size(); i++) { %>
                    <tr class="hover:bg-gray-50 transition-colors">
                        <td class="table-cell text-center"><%=i + 1%></td>
                        <td class="table-cell font-medium"><%=roomList.get(i).get(1)%></td>
                        <td class="table-cell text-center"><%=roomList.get(i).get(2)%>人</td>
                        <td class="table-cell"><%=roomList.get(i).get(3)%></td>
                        <td class="table-cell"><%=roomList.get(i).get(4)%></td>
                        <td class="table-cell text-center">
                            <span class="px-2 py-0.5 rounded-full text-xs 
                                <%=roomList.get(i).get(5).equals("可用") ? "bg-success/10 text-success" : 
                                   roomList.get(i).get(5).equals("维护中") ? "bg-gray-100 text-gray-600" : "bg-primary/10 text-primary"%>">
                                <%=roomList.get(i).get(5)%>
                            </span>
                        </td>
                        <td class="table-cell text-center"><%=roomList.get(i).get(6)%></td>
                        <td class="table-cell text-center">
                            <div class="flex justify-center gap-2">
                                <!-- 编辑按钮：跳转至编辑页并携带 roomId -->
                                <a href="admin_edit_room.jsp?roomId=<%=roomList.get(i).get(0)%>" class="btn-sm btn-primary-sm" title="编辑">
                                    <i class="fa fa-pencil"></i>
                                </a>
                                <!-- 删除按钮：调用确认函数 -->
                                <button onclick="confirmDelete(<%=roomList.get(i).get(0)%>)" class="btn-sm btn-danger-sm" title="删除">
                                    <i class="fa fa-trash"></i>
                                </button>
                            </div>
                        </td>
                    </tr>
                    <% } %>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>

    <!-- 删除确认脚本 -->
    <script>
        function confirmDelete(id) {
            if (window.confirm('确定要删除该会议室吗？删除后关联的预约数据将失效！')) {
                window.location.href = 'admin_main.jsp?content=roomManage&deleteId=' + id;
            }
        }
    </script>
</body>
</html>