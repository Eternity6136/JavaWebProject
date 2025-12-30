<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="util.DBUtil" %>
<%@ page import="java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>会议详情</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://cdn.jsdelivr.net/npm/font-awesome@4.7.0/css/font-awesome.min.css" rel="stylesheet">
    <script>
        tailwind.config = {
            theme: {
                extend: {
                    colors: {
                        primary: '#165DFF',
                        success: '#00B42A',
                    },
                }
            }
        }
        
        // 返回我的会议
        function goBack() {
            window.location.href = 'user_main.jsp?content=myMeeting';
        }
    </script>
    <style>
        .page-transition { animation: slideIn 0.3s ease; }
        @keyframes slideIn {
            from { opacity: 0; transform: translateY(10px); }
            to { opacity: 1; transform: translateY(0); }
        }
        .info-card {
            transition: all 0.3s ease;
        }
        .info-card:hover {
            box-shadow: 0 4px 12px rgba(0,0,0,0.05);
        }
    </style>
</head>
<body class="bg-gray-50 min-h-screen p-4">
    <div class="max-w-3xl mx-auto">
        <!-- 顶部导航 -->
        <div class="mb-6">
            <button onclick="goBack()" 
                    class="flex items-center text-gray-600 hover:text-primary transition-colors group mb-4">
                <i class="fa fa-arrow-left mr-2 group-hover:-translate-x-1 transition-transform"></i>
                <span>返回我的会议</span>
            </button>
            
            <div class="flex justify-between items-center">
                <h1 class="text-2xl font-bold text-gray-800 flex items-center">
                    <i class="fa fa-file-text-o text-primary mr-3"></i>
                    会议详情
                </h1>
                <div class="text-sm text-gray-500">
                    <i class="fa fa-calendar-check-o mr-1"></i>
                    已通过
                </div>
            </div>
        </div>

        <%-- 原有的JSP代码保持不変 --%>
        <%
            // 登录验证与参数校验
            if (session.getAttribute("username") == null || !"user".equals(session.getAttribute("role"))) {
                response.sendRedirect("login.jsp");
                return;
            }
            String meetingIdStr = request.getParameter("id");
            if (meetingIdStr == null || meetingIdStr.trim().isEmpty()) {
        %>
                <div class="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded text-center">
                    <i class="fa fa-exclamation-circle mr-2"></i>无效的会议ID
                </div>
        <%
                return;
            }

            Map<String, Object> meeting = null;
            List<String> participants = new ArrayList<>();
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");

            try {
                meeting = DBUtil.queryOne(
                    "SELECT m.title, m.start_time, m.end_time, " +
                    "COALESCE(r.name, '未知会议室') AS room_name, " +
                    "COALESCE(r.location, '未知位置') AS location, " +
                    "r.capacity, " +
                    "COALESCE(r.equipment, '无特殊设备') AS equipment, " +
                    "COALESCE(u.username, '未知创建人') AS creator_name " +
                    "FROM meeting m " +
                    "JOIN meeting_room r ON m.room_id = r.id " +
                    "JOIN user u ON m.user_id = u.id " +
                    "WHERE m.id = ? AND m.status = 'approved'",
                    Integer.parseInt(meetingIdStr)
                );

                // 查询参会人列表
                List<Map<String, Object>> partList = DBUtil.query(
                    "SELECT COALESCE(u.username, '未知用户') as username " +
                    "FROM meeting_participant p " +
                    "JOIN user u ON p.user_id = u.id " +
                    "WHERE p.meeting_id = ?",
                    Integer.parseInt(meetingIdStr)
                );
                for (Map<String, Object> part : partList) {
                    participants.add(part.get("username").toString());
                }
                
            } catch (Exception e) {
                e.printStackTrace();
        %>
                <div class="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded text-center">
                    <i class="fa fa-exclamation-circle mr-2"></i>会议详情加载失败
                </div>
        <%
                return;
            }

            // 会议不存在处理
            if (meeting == null) {
        %>
                <div class="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded text-center">
                    <i class="fa fa-exclamation-circle mr-2"></i>该会议不存在或已取消
                </div>
        <%
                return;
            }

            // 时间字段处理
            java.sql.Timestamp startTs;
            java.sql.Timestamp endTs;
            try {
                startTs = meeting.get("start_time") instanceof java.sql.Timestamp 
                    ? (java.sql.Timestamp) meeting.get("start_time") 
                    : new java.sql.Timestamp(System.currentTimeMillis());
                endTs = meeting.get("end_time") instanceof java.sql.Timestamp 
                    ? (java.sql.Timestamp) meeting.get("end_time") 
                    : new java.sql.Timestamp(System.currentTimeMillis() + 3600000);
            } catch (Exception e) {
                startTs = new java.sql.Timestamp(System.currentTimeMillis());
                endTs = new java.sql.Timestamp(System.currentTimeMillis() + 3600000);
            }

            String startTime = sdf.format(startTs);
            String endTime = sdf.format(endTs);
            String equipment = meeting.get("equipment").toString();
            String capacity = meeting.get("capacity") != null ? meeting.get("capacity").toString() + "人" : "未知容量";
            String roomName = meeting.get("room_name").toString();
            String creatorName = meeting.get("creator_name").toString();
            String location = meeting.get("location").toString();
        %>

        <div class="bg-white rounded-xl shadow-sm p-6 page-transition">
            <!-- 会议标题 -->
            <div class="border-b pb-4 mb-6">
                <h2 class="text-xl font-bold text-gray-800 text-center mb-2"><%= meeting.get("title") %></h2>
                <p class="text-gray-500 text-center text-sm">会议详细信息</p>
            </div>

            <!-- 信息卡片 -->
            <div class="grid grid-cols-1 md:grid-cols-2 gap-6 mb-8">
                <!-- 基础信息 -->
                <div class="info-card bg-gray-50 rounded-lg p-5">
                    <h3 class="text-sm font-semibold text-gray-500 mb-3 flex items-center">
                        <i class="fa fa-info-circle text-primary mr-2"></i>
                        基础信息
                    </h3>
                    <ul class="space-y-3">
                        <li class="flex items-center">
                            <i class="fa fa-user w-5 text-gray-400"></i>
                            <span class="ml-3">
                                <span class="text-gray-600">创建人：</span>
                                <span class="font-medium text-gray-800"><%= creatorName %></span>
                            </span>
                        </li>
                        <li class="flex items-center">
                            <i class="fa fa-building-o w-5 text-gray-400"></i>
                            <span class="ml-3">
                                <span class="text-gray-600">会议室：</span>
                                <span class="font-medium text-gray-800"><%= roomName %></span>
                            </span>
                        </li>
                        <li class="flex items-center">
                            <i class="fa fa-map-marker w-5 text-gray-400"></i>
                            <span class="ml-3">
                                <span class="text-gray-600">位置：</span>
                                <span class="font-medium text-gray-800"><%= location %></span>
                            </span>
                        </li>
                        <li class="flex items-center">
                            <i class="fa fa-users w-5 text-gray-400"></i>
                            <span class="ml-3">
                                <span class="text-gray-600">容量：</span>
                                <span class="font-medium text-gray-800"><%= capacity %></span>
                            </span>
                        </li>
                    </ul>
                </div>

                <!-- 时间安排 -->
                <div class="info-card bg-gray-50 rounded-lg p-5">
                    <h3 class="text-sm font-semibold text-gray-500 mb-3 flex items-center">
                        <i class="fa fa-clock-o text-primary mr-2"></i>
                        时间安排
                    </h3>
                    <ul class="space-y-3">
                        <li class="flex items-center">
                            <i class="fa fa-play-circle w-5 text-gray-400"></i>
                            <span class="ml-3">
                                <span class="text-gray-600">开始时间：</span>
                                <span class="font-medium text-gray-800"><%= startTime %></span>
                            </span>
                        </li>
                        <li class="flex items-center">
                            <i class="fa fa-stop-circle w-5 text-gray-400"></i>
                            <span class="ml-3">
                                <span class="text-gray-600">结束时间：</span>
                                <span class="font-medium text-gray-800"><%= endTime %></span>
                            </span>
                        </li>
                        <li class="flex items-start">
                            <i class="fa fa-cogs w-5 text-gray-400 mt-1"></i>
                            <span class="ml-3">
                                <span class="text-gray-600">设备：</span>
                                <span class="font-medium text-gray-800"><%= equipment %></span>
                            </span>
                        </li>
                    </ul>
                </div>
            </div>

            <!-- 参会人列表 -->
            <div class="border-t pt-6">
                <h3 class="text-sm font-semibold text-gray-500 mb-3 flex items-center">
                    <i class="fa fa-users text-primary mr-2"></i>
                    参会人列表（共 <%= participants.size() %> 人）
                </h3>
                <div class="bg-gray-50 rounded-lg p-4">
                    <% if (participants.isEmpty()) { %>
                        <p class="text-gray-500 text-center py-2">暂无其他参会人</p>
                    <% } else { %>
                        <div class="flex flex-wrap gap-2">
                            <% for (String username : participants) { %>
                                <span class="bg-white border border-gray-200 text-gray-700 text-xs px-3 py-1 rounded-full">
                                    <i class="fa fa-user mr-1 text-gray-400"></i>
                                    <%= username %>
                                </span>
                            <% } %>
                        </div>
                    <% } %>
                </div>
            </div>
        </div>
    </div>
</body>
</html>