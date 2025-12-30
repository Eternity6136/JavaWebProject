<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*"%>
<%@ page import="java.util.ArrayList"%>
<%@ page import="java.util.List"%>
<%@ page import="java.util.Map"%>
<%@ page import="java.util.HashMap"%>
<%
if (session.getAttribute("username") == null || !"admin".equals(session.getAttribute("role"))) {
    response.sendRedirect("login.jsp");
    return;
}

String dbUrl = "jdbc:mysql://localhost:3306/meeting_room_db?useSSL=false&serverTimezone=UTC";
String dbUser = "root";
String dbPwd = "123456";
Connection conn = null;
PreparedStatement pstmt = null;
ResultSet rs = null;
List<Map<String, String>> adminList = new ArrayList<>();

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    conn = DriverManager.getConnection(dbUrl, dbUser, dbPwd);
    String sql = "SELECT id, username FROM user WHERE role = 'admin'";
    pstmt = conn.prepareStatement(sql);
    rs = pstmt.executeQuery();
    
    while (rs.next()) {
        Map<String, String> admin = new HashMap<>();
        admin.put("id", rs.getString("id"));
        admin.put("username", rs.getString("username"));
        adminList.add(admin);
    }
} catch (Exception e) {
    e.printStackTrace();
} finally {
    if (rs != null) try { rs.close(); } catch (SQLException e) {}
    if (pstmt != null) try { pstmt.close(); } catch (SQLException e) {}
    if (conn != null) try { conn.close(); } catch (SQLException e) {}
}
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>管理员信息管理</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://cdn.jsdelivr.net/npm/font-awesome@4.7.0/css/font-awesome.min.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/jquery@3.6.4/dist/jquery.min.js"></script>
</head>
<body class="bg-gray-50">
    <div class="container mx-auto p-6">
        <div class="flex justify-between items-center mb-6">
            <h2 class="text-xl font-bold text-gray-800">管理员信息列表</h2>
        </div>
        
        <!-- 提示消息 -->
        <% if (request.getParameter("msg") != null) { %>
            <div class="mb-4 p-3 rounded-lg bg-red-100 text-red-700">
                <%=request.getParameter("msg")%>
            </div>
        <% } %>
        
        <div class="bg-white rounded-xl shadow-sm overflow-hidden">
            <table class="min-w-full divide-y divide-gray-200">
                <thead class="bg-gray-50">
                    <tr>
                        <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">ID</th>
                        <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">用户名</th>
                        <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">操作</th>
                    </tr>
                </thead>
                <tbody class="bg-white divide-y divide-gray-200">
                    <% if (adminList.isEmpty()) { %>
                        <tr>
                            <td colspan="3" class="px-6 py-4 text-center text-gray-500">暂无管理员数据</td>
                        </tr>
                    <% } else { %>
                        <% for (Map<String, String> admin : adminList) { %>
                            <tr>
                                <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900"><%=admin.get("id")%></td>
                                <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900"><%=admin.get("username")%></td>
                                <td class="px-6 py-4 whitespace-nowrap text-sm font-medium">
                                    <!-- 编辑按钮-触发弹窗 -->
                                    <button class="text-primary hover:text-primary/80 mr-4 edit-btn" 
                                            data-id="<%=admin.get("id")%>" 
                                            data-username="<%=admin.get("username")%>">
                                        <i class="fa fa-pencil"></i> 编辑
                                    </button>
                                    <!-- 删除按钮 -->
                                    <a href="adminDeleteUser.jsp?id=<%=admin.get("id")%>" 
                                       class="text-red-500 hover:text-red-700" 
                                       onclick="return confirm('确定删除该管理员吗？')">
                                        <i class="fa fa-trash"></i> 删除
                                    </a>
                                </td>
                            </tr>
                        <% } %>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>

    <!-- 编辑弹窗（默认隐藏） -->
    <div id="editModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 hidden">
        <div class="bg-white rounded-xl shadow-lg w-full max-w-md p-6">
            <div class="flex justify-between items-center mb-4">
                <h3 class="text-lg font-bold text-gray-800">编辑管理员密码</h3>
                <button id="closeModal" class="text-gray-500 hover:text-gray-700">
                    <i class="fa fa-times"></i>
                </button>
            </div>
            <form id="editForm" method="POST" action="adminEditUser.jsp">
                <!-- 隐藏字段-传递用户ID和角色 -->
                <input type="hidden" name="id" id="editId">
                <input type="hidden" name="role" value="admin">
                
                <div class="mb-4">
                    <label class="block text-gray-700 text-sm font-bold mb-2" for="editUsername">
                        用户名（不可修改）
                    </label>
                    <input class="shadow appearance-none border rounded w-full py-2 px-3 text-gray-700 leading-tight bg-gray-100 cursor-not-allowed" 
                           id="editUsername" type="text" readonly>
                </div>
                <div class="mb-6">
                    <label class="block text-gray-700 text-sm font-bold mb-2" for="editPassword">
                        新密码
                    </label>
                    <input class="shadow appearance-none border rounded w-full py-2 px-3 text-gray-700 leading-tight focus:outline-none focus:shadow-outline" 
                           id="editPassword" type="password" name="password" required>
                </div>
                <div class="flex justify-end">
                    <button type="submit" class="bg-primary hover:bg-primary/90 text-white font-bold py-2 px-4 rounded focus:outline-none focus:shadow-outline">
                        保存修改
                    </button>
                </div>
            </form>
        </div>
    </div>

    <script>
        // 编辑按钮点击事件-显示弹窗并填充数据
        $('.edit-btn').click(function() {
            const id = $(this).data('id');
            const username = $(this).data('username');
            
            $('#editId').val(id);
            $('#editUsername').val(username);
            $('#editPassword').val(''); // 清空密码输入框
            $('#editModal').removeClass('hidden');
        });

        // 关闭弹窗
        $('#closeModal').click(function() {
            $('#editModal').addClass('hidden');
        });

        // 点击弹窗外部关闭
        $('#editModal').click(function(e) {
            if (e.target === this) {
                $(this).addClass('hidden');
            }
        });
    </script>
</body>
</html>