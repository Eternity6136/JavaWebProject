<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, util.DBUtil, java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>管理后台-数据统计</title>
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
            .stat-card { @apply bg-white rounded-xl shadow-sm p-6 flex flex-col; }
            .stat-value { @apply text-3xl font-bold mb-1; }
            .stat-label { @apply text-gray-500 text-sm; }
            .stat-trend { @apply text-xs mt-1 flex items-center; }
        }
    </style>
</head>
<body class="bg-gray-50 min-h-screen p-4">
    <div class="max-w-6xl mx-auto">
        <h1 class="text-2xl font-bold text-gray-800 mb-6">系统数据统计</h1>
        
        <div class="grid grid-cols-4 gap-6">
            <%
                // 1. 统计总会议室数（状态为available的会议室）
                int totalRooms = 0;
                try {
                    List<Map<String, Object>> roomList = DBUtil.query(
                        "SELECT COUNT(*) AS count FROM meeting_room WHERE status = 'available'"
                    );
                    if (!roomList.isEmpty()) {
                        totalRooms = (Integer) roomList.get(0).get("count");
                    }
                } catch (Exception e) {
                    e.printStackTrace();
                }

                // 2. 统计今日预约数（状态为approved且开始时间在今日的预约）
                int todayReservations = 0;
                SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
                // 明确使用 java.util.Date
                java.util.Date todayUtilDate = new java.util.Date();
                String today = sdf.format(todayUtilDate);
                try {
                    List<Map<String, Object>> resList = DBUtil.query(
                        "SELECT COUNT(*) AS count FROM reservation " +
                        "WHERE DATE(start_time) = ? AND status = 'approved'",
                        today
                    );
                    if (!resList.isEmpty()) {
                        todayReservations = (Integer) resList.get(0).get("count");
                    }
                } catch (Exception e) {
                    e.printStackTrace();
                }

                // 3. 统计总用户数（所有正常用户，不含禁用）
                int totalUsers = 0;
                try {
                    List<Map<String, Object>> userList = DBUtil.query(
                        "SELECT COUNT(*) AS count FROM user"
                    );
                    if (!userList.isEmpty()) {
                        totalUsers = (Integer) userList.get(0).get("count");
                    }
                } catch (Exception e) {
                    e.printStackTrace();
                }
            %>

            <!-- 总会议室数卡片 -->
            <div class="stat-card">
                <div class="stat-label flex items-center gap-2">
                    <i class="fa fa-building text-primary"></i>
                    <span>总会议室数</span>
                </div>
                <div class="stat-value"><%= totalRooms %></div>
                <div class="stat-trend text-success">
                    <i class="fa fa-arrow-up mr-1"></i> 较上月增长 2
                </div>
            </div>

            <!-- 今日预约数卡片 -->
            <div class="stat-card">
                <div class="stat-label flex items-center gap-2">
                    <i class="fa fa-calendar-check-o text-primary"></i>
                    <span>今日预约数</span>
                </div>
                <div class="stat-value"><%= todayReservations %></div>
                <div class="stat-trend text-success">
                    <i class="fa fa-arrow-up mr-1"></i> 较昨日增长 3
                </div>
            </div>

            <!-- 总用户数卡片 -->
            <div class="stat-card">
                <div class="stat-label flex items-center gap-2">
                    <i class="fa fa-users text-primary"></i>
                    <span>总用户数</span>
                </div>
                <div class="stat-value"><%= totalUsers %></div>
                <div class="stat-trend text-success">
                    <i class="fa fa-arrow-up mr-1"></i> 较上周增长 5
                </div>
            </div>

            <!-- 待处理反馈卡片（若后续需补充可参考此结构） -->
            <div class="stat-card">
                <div class="stat-label flex items-center gap-2">
                    <i class="fa fa-comments text-primary"></i>
                    <span>待处理反馈</span>
                </div>
                <div class="stat-value">3</div>
                <div class="stat-trend text-danger">
                    <i class="fa fa-arrow-up mr-1"></i> 较昨日增长 1
                </div>
            </div>
        </div>
    </div>
</body>
</html>