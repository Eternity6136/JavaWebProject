<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="util.DBUtil" %>
<%
    // 设置响应编码
    response.setCharacterEncoding("UTF-8");
    
    // 验证管理员权限
    if (session.getAttribute("username") == null || !"admin".equals(session.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>预约审核</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://cdn.jsdelivr.net/npm/font-awesome@4.7.0/css/font-awesome.min.css" rel="stylesheet">
</head>
<body class="bg-gray-50 min-h-screen">
    <div class="container mx-auto p-6">
        <div class="flex justify-between items-center mb-6">
            <h1 class="text-2xl font-bold text-gray-800">预约审核</h1>
            <div class="text-sm text-gray-500">
                <i class="fa fa-user-shield mr-1"></i>管理员视图
            </div>
        </div>
        
        <%
            String msg = request.getParameter("msg");
            String msgType = request.getParameter("msgType");
        %>
        
        <!-- 消息提示 -->
        <% if (msg != null) { 
            String alertClass = "success".equals(msgType) ? 
                "bg-green-50 border border-green-200 text-green-700" : 
                "bg-red-50 border border-red-200 text-red-700";
            String iconClass = "success".equals(msgType) ? 
                "fa-check-circle" : "fa-exclamation-circle";
        %>
            <div class="<%= alertClass %> px-4 py-3 rounded mb-6 flex items-center justify-between">
                <div class="flex items-center">
                    <i class="fa <%= iconClass %> mr-3 text-lg"></i>
                    <span class="font-medium"><%= msg %></span>
                </div>
                <button onclick="this.parentElement.remove()" class="text-gray-500 hover:text-gray-700">
                    <i class="fa fa-times"></i>
                </button>
            </div>
        <% } %>
        
        <!-- 待审核预约 -->
        <div class="bg-white rounded-lg shadow-sm overflow-hidden mb-6">
            <div class="border-b border-gray-200 px-6 py-4">
                <h2 class="text-lg font-semibold text-gray-800 flex items-center">
                    <i class="fa fa-clock-o text-yellow-500 mr-2"></i>
                    待审核预约
                    <%
                        long pendingCount = 0;
                        try {
                            List<Map<String, Object>> countResult = DBUtil.query("SELECT COUNT(*) as count FROM reservation WHERE status = 'pending'");
                            if (!countResult.isEmpty()) {
                                pendingCount = ((Number) countResult.get(0).get("count")).longValue();
                            }
                        } catch (Exception e) {
                            e.printStackTrace();
                        }
                    %>
                    <span class="ml-2 bg-yellow-100 text-yellow-800 text-xs px-2 py-1 rounded-full">
                        <%= pendingCount %>
                    </span>
                </h2>
            </div>
            
            <%
                List<Map<String, Object>> pendingReservations = new ArrayList<>();
                try {
                	// 待审核预约查询（替换原有SQL）
                	pendingReservations = DBUtil.query(
                	    "SELECT r.*, COALESCE(m.name, '未分配会议室') as room_name, COALESCE(m.location, '未知位置') as location, u.username " +
                	    "FROM reservation r " +
                	    "JOIN meeting_room m ON r.room_id = m.id " + // 改为JOIN，确保只查询有对应会议室的预约
                	    "JOIN user u ON r.user_id = u.id " +
                	    "WHERE r.status = 'pending' " +
                	    "ORDER BY r.create_time ASC"
                	);

                } catch (Exception e) {
                    e.printStackTrace();
                }
            %>
            
            <div class="overflow-x-auto">
                <table class="min-w-full">
                    <thead class="bg-gray-50">
                        <tr>
                            <th class="py-3 px-4 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">用户</th>
                            <th class="py-3 px-4 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">会议室</th>
                            <th class="py-3 px-4 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">预约时间</th>
                            <th class="py-3 px-4 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">用途</th>
                            <th class="py-3 px-4 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">操作</th>
                        </tr>
                    </thead>
                    <tbody class="bg-white divide-y divide-gray-200">
                        <% if (pendingReservations.isEmpty()) { %>
                            <tr>
                                <td colspan="5" class="py-8 px-4 text-center text-gray-500">
                                    <i class="fa fa-check-circle text-3xl mb-2 text-green-500"></i>
                                    <p>暂无待审核预约</p>
                                </td>
                            </tr>
                        <% } else { %>
                            <% for (Map<String, Object> res : pendingReservations) { 
                                // 格式化时间
                                String startTime = "";
                                String endTime = "";
                                try {
                                    if (res.get("start_time") != null) {
                                        java.sql.Timestamp startTimestamp = (java.sql.Timestamp) res.get("start_time");
                                        SimpleDateFormat sdf = new SimpleDateFormat("MM-dd HH:mm");
                                        startTime = sdf.format(new java.util.Date(startTimestamp.getTime()));
                                    }
                                    if (res.get("end_time") != null) {
                                        java.sql.Timestamp endTimestamp = (java.sql.Timestamp) res.get("end_time");
                                        SimpleDateFormat sdf = new SimpleDateFormat("MM-dd HH:mm");
                                        endTime = sdf.format(new java.util.Date(endTimestamp.getTime()));
                                    }
                                } catch (Exception e) {
                                    startTime = res.get("start_time").toString();
                                    endTime = res.get("end_time").toString();
                                }
                            %>
                                <tr class="hover:bg-gray-50 transition-colors">
                                    <td class="py-4 px-4">
                                        <div class="font-medium text-gray-900"><%= res.get("username") %></div>
                                        <div class="text-sm text-gray-500">ID: <%= res.get("user_id") %></div>
                                    </td>
                                    <td class="py-4 px-4">
                                        <div class="font-medium text-gray-900">
                                            <%= res.get("room_name") %>
                                        </div>
                                        <div class="text-sm text-gray-500">
                                            <%= res.get("location") %>
                                        </div>
                                    </td>
                                    <td class="py-4 px-4">
                                        <div class="text-sm text-gray-900">开始: <%= startTime %></div>
                                        <div class="text-sm text-gray-500">结束: <%= endTime %></div>
                                    </td>
                                    <td class="py-4 px-4 text-sm text-gray-900 max-w-xs">
                                        <%= res.get("purpose") %>
                                    </td>
                                    <td class="py-4 px-4">
                                        <div class="flex space-x-2">
                                            <button onclick="approveReservation(<%= res.get("id") %>)" 
                                                    class="bg-green-600 text-white px-3 py-1 rounded text-sm hover:bg-green-700 transition-colors">
                                                <i class="fa fa-check mr-1"></i>通过
                                            </button>
                                            <button onclick="rejectReservation(<%= res.get("id") %>)" 
                                                    class="bg-red-600 text-white px-3 py-1 rounded text-sm hover:bg-red-700 transition-colors">
                                                <i class="fa fa-times mr-1"></i>拒绝
                                            </button>
                                            <button onclick="viewDetails(<%= res.get("id") %>)" 
                                                    class="bg-blue-600 text-white px-3 py-1 rounded text-sm hover:bg-blue-700 transition-colors">
                                                <i class="fa fa-eye mr-1"></i>详情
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
        
        <!-- 所有预约记录 -->
        <div class="bg-white rounded-lg shadow-sm overflow-hidden">
            <div class="border-b border-gray-200 px-6 py-4">
                <h2 class="text-lg font-semibold text-gray-800 flex items-center">
                    <i class="fa fa-list-alt text-blue-500 mr-2"></i>
                    所有预约记录
                </h2>
            </div>
            
            <%
                List<Map<String, Object>> allReservations = new ArrayList<>();
                try {
                	// 所有预约记录查询（替换原有SQL）
                	allReservations = DBUtil.query(
                	    "SELECT r.*, COALESCE(m.name, '未分配会议室') as room_name, COALESCE(m.location, '未知位置') as location, u.username " +
                	    "FROM reservation r " +
                	    "LEFT JOIN meeting_room m ON r.room_id = m.id " + // 改为JOIN，确保关联有效
                	    "JOIN user u ON r.user_id = u.id " +
                	    "ORDER BY r.create_time DESC LIMIT 50"
                	);

                } catch (Exception e) {
                    e.printStackTrace();
                }
            %>
            
            <div class="overflow-x-auto">
                <table class="min-w-full">
                    <thead class="bg-gray-50">
                        <tr>
                            <th class="py-3 px-4 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">状态</th>
                            <th class="py-3 px-4 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">用户</th>
                            <th class="py-3 px-4 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">会议室</th>
                            <th class="py-3 px-4 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">开始时间</th>
                            <th class="py-3 px-4 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">结束时间</th>
                        </tr>
                    </thead>
                    <tbody class="bg-white divide-y divide-gray-200">
                        <% if (allReservations.isEmpty()) { %>
                            <tr>
                                <td colspan="5" class="py-8 px-4 text-center text-gray-500">
                                    <i class="fa fa-calendar-times-o text-3xl mb-2 opacity-50"></i>
                                    <p>暂无预约记录</p>
                                </td>
                            </tr>
                        <% } else { %>
                            <% for (Map<String, Object> res : allReservations) { 
                                String status = res.get("status").toString();
                                String statusText = "";
                                String statusColor = "";
                                String statusIcon = "";
                                
                                if ("pending".equals(status)) {
                                    statusText = "待审核";
                                    statusColor = "bg-yellow-100 text-yellow-800";
                                    statusIcon = "fa-clock-o";
                                } else if ("approved".equals(status)) {
                                    statusText = "已通过";
                                    statusColor = "bg-green-100 text-green-800";
                                    statusIcon = "fa-check-circle";
                                } else if ("cancelled".equals(status)) {
                                    statusText = "已取消";
                                    statusColor = "bg-gray-100 text-gray-800";
                                    statusIcon = "fa-times-circle";
                                }
                                
                                // 格式化时间
                                String startTime = "";
                                String endTime = "";
                                try {
                                    if (res.get("start_time") != null) {
                                        java.sql.Timestamp startTimestamp = (java.sql.Timestamp) res.get("start_time");
                                        SimpleDateFormat sdf = new SimpleDateFormat("MM-dd HH:mm");
                                        startTime = sdf.format(new java.util.Date(startTimestamp.getTime()));
                                    }
                                    if (res.get("end_time") != null) {
                                        java.sql.Timestamp endTimestamp = (java.sql.Timestamp) res.get("end_time");
                                        SimpleDateFormat sdf = new SimpleDateFormat("MM-dd HH:mm");
                                        endTime = sdf.format(new java.util.Date(endTimestamp.getTime()));
                                    }
                                } catch (Exception e) {
                                    startTime = res.get("start_time").toString();
                                    endTime = res.get("end_time").toString();
                                }
                            %>
                                <tr class="hover:bg-gray-50 transition-colors">
                                    <td class="py-3 px-4">
                                        <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium <%= statusColor %>">
                                            <i class="fa <%= statusIcon %> mr-1"></i>
                                            <%= statusText %>
                                        </span>
                                    </td>
                                    <td class="py-3 px-4 text-sm text-gray-900"><%= res.get("username") %></td>
                                    <td class="py-3 px-4 text-sm text-gray-900">
                                        <%= res.get("room_name") %>
                                    </td>
                                    <td class="py-3 px-4 text-sm text-gray-500"><%= startTime %></td>
                                    <td class="py-3 px-4 text-sm text-gray-500"><%= endTime %></td>
                                </tr>
                            <% } %>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
    
    <!-- 预约详情模态框 -->
<div id="detailModal" class="fixed inset-0 bg-gray-600 bg-opacity-50 overflow-y-auto h-full w-full hidden z-50">
    <div class="relative top-5 mx-auto p-2 w-11/12 md:w-3/4 lg:w-1/2">
        <div class="bg-white rounded-lg shadow-lg border border-gray-200">
            <!-- 模态框头部 -->
            <div class="flex justify-between items-center px-6 py-4 border-b border-gray-200 bg-gray-50 rounded-t-lg">
                <h3 class="text-lg font-bold text-gray-800">
                    <i class="fa fa-info-circle text-blue-500 mr-2"></i>
                    预约详情
                </h3>
                <button onclick="closeDetailModal()" class="text-gray-400 hover:text-gray-600 transition-colors">
                    <i class="fa fa-times text-xl"></i>
                </button>
            </div>
            
            <!-- 模态框内容 -->
            <div class="p-6 max-h-[60vh] overflow-y-auto" id="modalContent">
                <!-- 内容将通过JavaScript动态填充 -->
            </div>
            
            <!-- 模态框底部 - 根据图片样式修改 -->
            <div class="px-6 py-4 border-t border-gray-200 bg-pink-50 rounded-b-lg">
                <!-- 审核操作标题 -->
                <div class="flex items-center mb-3">
                    <i class="fa fa-cog text-red-500 mr-2"></i>
                    <span class="font-semibold text-red-700">审核操作</span>
                </div>
                
                <!-- 操作按钮区域 -->
                <div class="flex justify-between items-center">
                    <!-- 左侧：审核操作按钮 -->
                    <div class="flex space-x-3" id="auditButtons">
                        <!-- 按钮将通过JavaScript动态生成 -->
                    </div>
                    
                    <!-- 右侧：关闭按钮 -->
                    <button onclick="closeDetailModal()" 
                            class="px-6 py-2 bg-gray-300 text-gray-700 rounded-lg hover:bg-gray-400 transition-colors font-medium">
                        关闭
                    </button>
                </div>
            </div>
        </div>
    </div>
</div>
    
    <script>
        function approveReservation(id) {
            if (confirm('确定要通过这个预约吗？')) {
                window.location.href = 'admin_handle_reservation.jsp?action=approve&id=' + id;
            }
        }
        
        function rejectReservation(id) {
            if (confirm('确定要拒绝这个预约吗？')) {
                window.location.href = 'admin_handle_reservation.jsp?action=reject&id=' + id;
            }
        }
        
        function viewDetails(id) {
        	document.getElementById('modalContent').innerHTML = `
                <div class="flex justify-center items-center py-8">
                    <i class="fa fa-spinner fa-spin text-2xl text-blue-500 mr-2"></i>
                    <span>加载中...</span>
                </div>
            `;
            
            // 显示模态框
            document.getElementById('detailModal').classList.remove('hidden');
            
            // 发送AJAX请求获取详细信息
            fetch('get_reservation_detail.jsp?id=' + id)
                .then(response => response.text())
                .then(html => {
                    document.getElementById('modalContent').innerHTML = html;
                })
                .catch(error => {
                    document.getElementById('modalContent').innerHTML = `
                        <div class="text-red-500 text-center py-4">
                            <i class="fa fa-exclamation-triangle mr-2"></i>
                            加载失败，请稍后重试
                        </div>
                    `;
                    console.error('Error:', error);
                });
        }
        
        function closeDetailModal() {
            document.getElementById('detailModal').classList.add('hidden');
        }
        
        

        // 点击模态框外部关闭
        document.addEventListener('DOMContentLoaded', function() {
            const modal = document.getElementById('detailModal');
            modal.addEventListener('click', function(e) {
                if (e.target === modal) {
                    closeDetailModal();
                }
            });
        });
        
        // 自动隐藏消息提示
        setTimeout(function() {
            const messageDiv = document.querySelector('.bg-green-50, .bg-red-50');
            if (messageDiv) {
                messageDiv.style.transition = 'opacity 0.5s ease';
                messageDiv.style.opacity = '0';
                setTimeout(() => messageDiv.remove(), 500);
            }
        }, 3000);
        
    </script>
</body>
</html>