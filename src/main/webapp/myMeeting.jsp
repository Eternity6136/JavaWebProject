<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="util.DBUtil" %>
<%@ page import="java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>我的会议</title>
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
        
        // 返回首页
        function goBack() {
            window.location.href = 'user_main.jsp?content=home';
        }
    </script>
    <style type="text/tailwindcss">
        @layer utilities {
            .meeting-card { 
                @apply bg-white rounded-lg p-4 border-l-4 border-success shadow-sm hover:shadow-md transition-all cursor-pointer;
                transition: all 0.3s ease;
            }
            .meeting-card:hover {
                transform: translateY(-2px);
                border-left-color: #165DFF;
            }
            .empty-state { @apply bg-white rounded-lg p-8 text-center col-span-full; }
            .page-transition { animation: fadeIn 0.3s ease; }
        }
        @keyframes fadeIn {
            from { opacity: 0; }
            to { opacity: 1; }
        }
    </style>
</head>
<body class="bg-gray-50 min-h-screen p-4">
    <div class="max-w-6xl mx-auto page-transition">
        <!-- 顶部导航 -->
        <div class="flex justify-between items-center mb-6">
            <div class="flex items-center">
                <button onclick="goBack()" 
                        class="flex items-center text-gray-600 hover:text-primary mr-4 transition-colors group">
                    <i class="fa fa-arrow-left mr-2 group-hover:-translate-x-1 transition-transform"></i>
                    <span>返回首页</span>
                </button>
                <h1 class="text-2xl font-bold text-gray-800 flex items-center">
                    <i class="fa fa-users text-primary mr-2"></i>我的会议
                </h1>
            </div>
            <div class="text-sm text-gray-500">
                共 <span class="font-semibold text-primary" id="meetingCount">0</span> 个会议
            </div>
        </div>

        <%-- 原有的JSP代码保持不変 --%>
        <%
            // 登录验证（仅普通用户可访问）
            if (session.getAttribute("username") == null || !"user".equals(session.getAttribute("role"))) {
                response.sendRedirect("login.jsp");
                return;
            }
            Integer userId = (Integer) session.getAttribute("userId");
            List<Map<String, Object>> meetings = new ArrayList<>();
            SimpleDateFormat dateSdf = new SimpleDateFormat("yyyy-MM-dd");
            SimpleDateFormat timeSdf = new SimpleDateFormat("HH:mm");

            try {
                // 查询会议
                meetings = DBUtil.query(
                    "SELECT m.id, m.title, m.start_time, m.end_time, " +
                    "COALESCE(r.name, '未知会议室') as room_name, " +
                    "COALESCE(r.location, '未知位置') as location, " +
                    "COALESCE(u.username, '未知创建人') as creator_name " +
                    "FROM meeting m " +
                    "JOIN meeting_room r ON m.room_id = r.id " +
                    "JOIN meeting_participant p ON m.id = p.meeting_id " +
                    "JOIN user u ON m.user_id = u.id " +
                    "WHERE p.user_id = ? AND m.status = 'approved' " +
                    "ORDER BY m.start_time DESC",
                    userId
                );
                
            } catch (Exception e) {
                e.printStackTrace();
        %>
                <div class="empty-state">
                    <i class="fa fa-exclamation-circle text-4xl text-red-300 mb-4"></i>
                    <p class="text-gray-500">会议数据加载失败，请稍后重试</p>
                    <button onclick="window.location.reload()" 
                            class="mt-4 px-4 py-2 bg-primary text-white rounded hover:bg-primary/90">
                        重新加载
                    </button>
                </div>
        <%
                return;
            }
        %>

        <script>
            // 更新会议数量
            document.getElementById('meetingCount').textContent = '<%= meetings.size() %>';
        </script>

        <div class="grid gap-4 md:grid-cols-2 lg:grid-cols-3">
            <% if (meetings.isEmpty()) { %>
                <div class="empty-state">
                    <i class="fa fa-calendar-o text-4xl text-gray-300 mb-4"></i>
                    <p class="text-gray-500">暂无已通过的会议</p>
                    <p class="text-sm mt-1 text-gray-400">可等待他人邀请或预约会议室创建会议（需审核通过）</p>
                    <div class="mt-4 space-x-3">
                        <a href="user_main.jsp?content=roomReserve" 
                           class="inline-block px-4 py-2 bg-primary text-white rounded hover:bg-primary/90">
                            去预约会议室
                        </a>
                        <a href="user_main.jsp?content=myReservation" 
                           class="inline-block px-4 py-2 border border-gray-300 text-gray-700 rounded hover:bg-gray-50">
                            查看预约记录
                        </a>
                    </div>
                </div>
            <% } else { %>
                <% for (Map<String, Object> meet : meetings) { 
                    java.sql.Timestamp startTs;
                    java.sql.Timestamp endTs;
                    try {
                        startTs = meet.get("start_time") instanceof java.sql.Timestamp 
                            ? (java.sql.Timestamp) meet.get("start_time") 
                            : new java.sql.Timestamp(System.currentTimeMillis());
                        endTs = meet.get("end_time") instanceof java.sql.Timestamp 
                            ? (java.sql.Timestamp) meet.get("end_time") 
                            : new java.sql.Timestamp(System.currentTimeMillis() + 3600000);
                    } catch (Exception e) {
                        startTs = new java.sql.Timestamp(System.currentTimeMillis());
                        endTs = new java.sql.Timestamp(System.currentTimeMillis() + 3600000);
                    }
                    String dateStr = dateSdf.format(startTs);
                    String timeRange = timeSdf.format(startTs) + " - " + timeSdf.format(endTs);
                    
                    String roomName = meet.get("room_name").toString();
                    String location = meet.get("location").toString();
                    String creatorName = meet.get("creator_name").toString();
                %>
                    <div class="meeting-card" onclick="window.location.href='meetingDetail.jsp?id=<%= meet.get("id") %>'">
                        <!-- 会议主题与创建人 -->
                        <div class="flex justify-between items-start mb-2">
                            <h3 class="font-semibold text-gray-800 line-clamp-1"><%= meet.get("title") %></h3>
                            <span class="text-xs text-gray-500">创建人：<%= creatorName %></span>
                        </div>
                        <!-- 会议室信息 -->
                        <p class="text-gray-600 text-sm mb-1 flex items-center">
                            <i class="fa fa-building-o w-4 text-gray-400 mr-1"></i>
                            <%= roomName %>（<%= location %>）
                        </p>
                        <!-- 时间信息 -->
                        <p class="text-gray-500 text-sm flex items-center">
                            <i class="fa fa-calendar w-4 text-gray-400 mr-1"></i>
                            <%= dateStr %>
                        </p>
                        <p class="text-gray-500 text-sm flex items-center mt-0.5">
                            <i class="fa fa-clock-o w-4 text-gray-400 mr-1"></i>
                            <%= timeRange %>
                        </p>
                        <!-- 查看详情按钮 -->
                        <div class="mt-3 flex justify-between items-center">
                            <span class="text-xs text-gray-400">
                                <i class="fa fa-angle-right mr-1"></i>点击查看详情
                            </span>
                            <a href="meetingDetail.jsp?id=<%= meet.get("id") %>" 
                               class="text-primary text-sm hover:underline transition-colors">
                                详细信息 <i class="fa fa-external-link ml-1"></i>
                            </a>
                        </div>
                    </div>
                <% } %>
            <% } %>
        </div>
    </div>
    
    <script>
        // 卡片点击效果
        document.querySelectorAll('.meeting-card').forEach(card => {
            card.addEventListener('click', function() {
                this.style.transform = 'scale(0.98)';
                setTimeout(() => {
                    this.style.transform = '';
                }, 150);
            });
        });
    </script>
</body>
</html>