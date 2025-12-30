<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="util.DBUtil" %>
<%@ page import="java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>会议管理</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://cdn.jsdelivr.net/npm/font-awesome@4.7.0/css/font-awesome.min.css" rel="stylesheet">
    <script>
        tailwind.config = {
            theme: {
                extend: {
                    colors: {
                        primary: '#165DFF',
                        success: '#00B42A',
                        danger: '#F53F3F',
                    },
                }
            }
        }
    </script>
    <style type="text/tailwindcss">
        @layer utilities {
            .table-container { @apply bg-white rounded-xl shadow-sm p-6 overflow-x-auto; }
            .operate-btn { @apply px-2 py-1 rounded text-sm hover:shadow-sm transition-shadow; }
        }
    </style>
</head>
<body class="bg-gray-50 min-h-screen p-4">
    <div class="max-w-6xl mx-auto">
        <div class="flex justify-between items-center mb-6">
            <h1 class="text-2xl font-bold text-gray-800 flex items-center">
                <i class="fa fa-calendar-check-o text-primary mr-2"></i>会议管理
            </h1>
            <a href="user_main.jsp" class="px-4 py-2 border border-gray-300 text-gray-700 rounded-lg hover:bg-gray-50 transition-colors">
                <i class="fa fa-arrow-left mr-1"></i>返回首页
            </a>
        </div>

        <%
            Integer userId = (Integer) session.getAttribute("userId");
            List<Map<String, Object>> meetings = new ArrayList<>();
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");
            try {
                // 关联会议、会议室表，查询当前用户创建的会议
                meetings = DBUtil.query(
                    "SELECT m.id, m.title, r.name AS room_name, m.start_time, m.end_time, m.status " +
                    "FROM meeting m " +
                    "JOIN meeting_room r ON m.room_id = r.id " +
                    "WHERE m.user_id = ? " +
                    "ORDER BY m.start_time DESC",
                    userId
                );
            } catch (Exception e) {
                e.printStackTrace();
        %>
                <div class="text-center py-8 text-gray-500">
                    <i class="fa fa-exclamation-circle mr-2"></i>会议数据加载失败，请稍后重试
                </div>
        <%
                return;
            }
        %>

        <div class="table-container">
            <table class="min-w-full">
                <thead>
                    <tr class="bg-gray-50 border-b">
                        <th class="py-3 px-4 text-left text-sm font-semibold text-gray-700">会议主题</th>
                        <th class="py-3 px-4 text-left text-sm font-semibold text-gray-700">会议室</th>
                        <th class="py-3 px-4 text-left text-sm font-semibold text-gray-700">时间</th>
                        <th class="py-3 px-4 text-left text-sm font-semibold text-gray-700">状态</th>
                        <th class="py-3 px-4 text-left text-sm font-semibold text-gray-700">操作</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (meetings.isEmpty()) { %>
                        <tr class="bg-white">
                            <td colspan="5" class="py-8 px-4 border text-center text-gray-500">
                                <i class="fa fa-calendar-o text-4xl mb-2 opacity-50"></i>
                                <p>暂无创建的会议</p>
                                <p class="text-sm mt-1">可通过预约会议室创建会议</p>
                            </td>
                        </tr>
                    <% } else { %>
                        <% for (Map<String, Object> meet : meetings) { 
                            String status = meet.get("status").toString();
                            String statusText = "";
                            String statusColor = "";
                            
                            if ("pending".equals(status)) {
                                statusText = "待审核";
                                statusColor = "bg-yellow-100 text-yellow-800";
                            } else if ("approved".equals(status)) {
                                statusText = "已通过";
                                statusColor = "bg-green-100 text-green-800";
                            } else if ("cancelled".equals(status)) {
                                statusText = "已取消";
                                statusColor = "bg-gray-100 text-gray-800";
                            }
                            
                            String startTime = sdf.format((java.sql.Timestamp) meet.get("start_time"));
                            String endTime = sdf.format((java.sql.Timestamp) meet.get("end_time"));
                        %>
                            <tr class="border-b hover:bg-gray-50 transition-colors">
                                <td class="py-3 px-4 text-sm text-gray-700"><%= meet.get("title") %></td>
                                <td class="py-3 px-4 text-sm text-gray-700"><%= meet.get("room_name") %></td>
                                <td class="py-3 px-4 text-sm text-gray-700"><%= startTime %> - <%= endTime %></td>
                                <td class="py-3 px-4">
                                    <span class="px-2 py-1 rounded text-xs font-medium <%= statusColor %>"><%= statusText %></span>
                                </td>
                                <td class="py-3 px-4">
                                    <a href="editMeeting.jsp?id=<%= meet.get("id") %>" class="operate-btn bg-primary/10 text-primary mr-2">
                                        <i class="fa fa-pencil mr-1"></i>编辑
                                    </a>
                                    <a href="cancelMeeting.jsp?id=<%= meet.get("id") %>" class="operate-btn bg-danger/10 text-danger" onclick="return confirm('确定取消该会议吗？')">
                                        <i class="fa fa-trash mr-1"></i>取消
                                    </a>
                                </td>
                            </tr>
                        <% } %>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>
</body>
</html>