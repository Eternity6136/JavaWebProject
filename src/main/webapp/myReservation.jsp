<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="util.DBUtil" %>
<%
    // 验证登录状态
    if (session.getAttribute("username") == null || !"user".equals(session.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>我的预约</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://cdn.jsdelivr.net/npm/font-awesome@4.7.0/css/font-awesome.min.css" rel="stylesheet">
    <script>
        // 自动隐藏消息提示
        setTimeout(function() {
            const messageDiv = document.getElementById('messageAlert');
            if (messageDiv) {
                messageDiv.style.transition = 'opacity 0.5s ease';
                messageDiv.style.opacity = '0';
                setTimeout(() => messageDiv.remove(), 500);
            }
        }, 3000); // 3秒后自动隐藏
    </script>
</head>
<body class="bg-gray-50 min-h-screen">
    <div class="container mx-auto p-6">
        <h1 class="text-2xl font-bold mb-6 text-gray-800">我的预约记录</h1>
        
        <%
            Integer userId = (Integer) session.getAttribute("userId");
            List<Map<String, Object>> reservations = new ArrayList<>();
            try {
            	reservations = DBUtil.query(
            		    "SELECT r.*, COALESCE(m.name, '未分配会议室') as room_name, COALESCE(m.location, '未知位置') as location " +
            		    "FROM reservation r " +
            		    "JOIN meeting_room m ON r.room_id = m.id " + // 改为JOIN，排除无对应会议室的异常数据
            		    "WHERE r.user_id = ? " +
            		    "ORDER BY r.start_time DESC", 
            		    userId
            		);

            } catch (Exception e) {
                e.printStackTrace();
            }
            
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
            <div id="messageAlert" class="<%= alertClass %> px-4 py-3 rounded mb-6 flex items-center justify-between">
                <div class="flex items-center">
                    <i class="fa <%= iconClass %> mr-3 text-lg"></i>
                    <span class="font-medium"><%= msg %></span>
                </div>
                <button onclick="this.parentElement.remove()" class="text-gray-500 hover:text-gray-700">
                    <i class="fa fa-times"></i>
                </button>
            </div>
        <% } %>
        
        <div class="bg-white rounded-lg shadow-sm overflow-hidden">
            <div class="overflow-x-auto">
                <table class="min-w-full">
                    <thead class="bg-gray-50">
                        <tr>
                            <th class="py-3 px-4 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">会议室</th>
                            <th class="py-3 px-4 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">时间</th>
                            <th class="py-3 px-4 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">用途</th>
                            <th class="py-3 px-4 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">状态</th>
                            <th class="py-3 px-4 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">操作</th>
                        </tr>
                    </thead>
                    <tbody class="bg-white divide-y divide-gray-200">
                        <% if (reservations.isEmpty()) { %>
                            <tr>
                                <td colspan="5" class="py-8 px-4 text-center text-gray-500">
                                    <i class="fa fa-calendar-times-o text-3xl mb-2 opacity-50"></i>
                                    <p>暂无预约记录</p>
                                    <p class="text-sm mt-1">快去预约一个会议室吧！</p>
                                </td>
                            </tr>
                        <% } else { %>
                            <% for (Map<String, Object> res : reservations) { 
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
                                
                                // 修复时间显示问题
                                String startTime = "";
                                String endTime = "";
                                try {
                                    if (res.get("start_time") != null) {
                                        java.sql.Timestamp startTimestamp = (java.sql.Timestamp) res.get("start_time");
                                        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");
                                        startTime = sdf.format(new java.util.Date(startTimestamp.getTime()));
                                    }
                                    if (res.get("end_time") != null) {
                                        java.sql.Timestamp endTimestamp = (java.sql.Timestamp) res.get("end_time");
                                        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");
                                        endTime = sdf.format(new java.util.Date(endTimestamp.getTime()));
                                    }
                                } catch (Exception e) {
                                    startTime = res.get("start_time").toString();
                                    endTime = res.get("end_time").toString();
                                    if (startTime.length() > 16) startTime = startTime.substring(0, 16);
                                    if (endTime.length() > 16) endTime = endTime.substring(0, 16);
                                }
                            %>
                                <tr class="hover:bg-gray-50 transition-colors">
                                    <td class="py-4 px-4">
                                        <div class="font-medium text-gray-900">
                                            <%= res.get("room_name") != null ? res.get("room_name") : "未知会议室" %>
                                        </div>
                                        <div class="text-sm text-gray-500">
                                            <%= res.get("location") != null ? res.get("location") : "" %>
                                        </div>
                                    </td>
                                    <td class="py-4 px-4">
                                        <div class="text-sm text-gray-900"><%= startTime %></div>
                                        <div class="text-sm text-gray-500">至 <%= endTime %></div>
                                    </td>
                                    <td class="py-4 px-4 text-sm text-gray-900">
                                        <%= res.get("purpose") != null ? res.get("purpose") : "" %>
                                    </td>
                                    <td class="py-4 px-4">
                                        <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium <%= statusColor %>">
                                            <i class="fa <%= statusIcon %> mr-1"></i>
                                            <%= statusText %>
                                        </span>
                                    </td>
                                    <td class="py-4 px-4 text-sm">
                                        <% if ("pending".equals(status)) { %>
                                            <a href="cancelReservation.jsp?id=<%= res.get("id") %>" 
                                               class="text-red-600 hover:text-red-900 font-medium inline-flex items-center"
                                               onclick="return confirm('确定要取消这个预约吗？')">
                                                <i class="fa fa-times mr-1"></i>取消
                                            </a>
                                        <% } else { %>
                                            <span class="text-gray-400">-</span>
                                        <% } %>
                                    </td>
                                </tr>
                            <% } %>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
        
        <!-- 统计信息 -->
        <% if (!reservations.isEmpty()) { 
            long pendingCount = reservations.stream().filter(r -> "pending".equals(r.get("status"))).count();
            long approvedCount = reservations.stream().filter(r -> "approved".equals(r.get("status"))).count();
            long cancelledCount = reservations.stream().filter(r -> "cancelled".equals(r.get("status"))).count();
        %>
            <div class="mt-6 grid grid-cols-1 md:grid-cols-3 gap-4">
                <div class="bg-white rounded-lg p-4 border border-gray-200">
                    <div class="flex items-center">
                        <div class="w-10 h-10 bg-yellow-100 rounded-full flex items-center justify-center mr-3">
                            <i class="fa fa-clock-o text-yellow-600"></i>
                        </div>
                        <div>
                            <p class="text-sm text-gray-500">待审核</p>
                            <p class="text-xl font-semibold"><%= pendingCount %></p>
                        </div>
                    </div>
                </div>
                <div class="bg-white rounded-lg p-4 border border-gray-200">
                    <div class="flex items-center">
                        <div class="w-10 h-10 bg-green-100 rounded-full flex items-center justify-center mr-3">
                            <i class="fa fa-check-circle text-green-600"></i>
                        </div>
                        <div>
                            <p class="text-sm text-gray-500">已通过</p>
                            <p class="text-xl font-semibold"><%= approvedCount %></p>
                        </div>
                    </div>
                </div>
                <div class="bg-white rounded-lg p-4 border border-gray-200">
                    <div class="flex items-center">
                        <div class="w-10 h-10 bg-gray-100 rounded-full flex items-center justify-center mr-3">
                            <i class="fa fa-times-circle text-gray-600"></i>
                        </div>
                        <div>
                            <p class="text-sm text-gray-500">已取消</p>
                            <p class="text-xl font-semibold"><%= cancelledCount %></p>
                        </div>
                    </div>
                </div>
            </div>
        <% } %>
    </div>
</body>
</html>