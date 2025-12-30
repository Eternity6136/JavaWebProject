<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="util.DBUtil" %>
<%@ page import="java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>公告列表 - 会议室管理系统</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://cdn.jsdelivr.net/npm/font-awesome@4.7.0/css/font-awesome.min.css" rel="stylesheet">
    <script>
        tailwind.config = {
            theme: {
                extend: {
                    colors: {
                        primary: '#165DFF',
                        secondary: '#36CFC9',
                    },
                }
            }
        }
    </script>
    <style type="text/tailwindcss">
        @layer utilities {
            .notice-card { @apply bg-white rounded-xl shadow-sm p-6 mb-4 hover:shadow-md transition-shadow cursor-pointer; }
            .notice-meta { @apply text-sm text-gray-500 flex items-center gap-4; }
        }
    </style>
</head>
<body class="bg-gray-50 min-h-screen p-4">
    <!-- 页面头部 -->
    <div class="max-w-5xl mx-auto mb-8">
        <div class="flex items-center gap-3 mb-2">
            <i class="fa fa-bullhorn text-2xl text-primary"></i>
            <h1 class="text-2xl font-bold text-gray-800">公告列表</h1>
        </div>
        <p class="text-gray-500">查看系统最新公告信息</p>
    </div>

    <!-- 公告列表内容 -->
    <div class="max-w-5xl mx-auto">
        <%
            // 验证普通用户登录状态（未登录跳转登录页）
            if (session.getAttribute("username") == null || !"user".equals(session.getAttribute("role"))) {
                response.sendRedirect("login.jsp");
                return;
            }

            // 从notice表查询“显示状态”的公告，按发布时间倒序
            List<Map<String, Object>> noticeList = new ArrayList<>();
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm"); // 时间格式化
            try {
                noticeList = DBUtil.query(
                    "SELECT n.id, n.title, n.content, n.publish_time, u.username " +
                    "FROM notice n " +
                    "JOIN user u ON n.admin_id = u.id " + // 关联user表获取发布管理员姓名
                    "WHERE n.status = 1 " + // 只显示状态为“1（显示）”的公告
                    "ORDER BY n.publish_time DESC" // 最新发布的公告在前
                );
            } catch (Exception e) {
                e.printStackTrace();
        %>
                <!-- 数据库查询错误提示 -->
                <div class="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded text-center">
                    <i class="fa fa-exclamation-circle mr-2"></i>公告加载失败，请稍后重试
                </div>
        <%
                return;
            }

            // 无公告时显示提示
            if (noticeList.isEmpty()) {
        %>
                <div class="bg-white rounded-xl shadow-sm p-8 text-center">
                    <i class="fa fa-inbox text-4xl text-gray-300 mb-4"></i>
                    <p class="text-gray-500">暂无公告信息</p>
                </div>
        <%
            } else {
                // 循环展示公告列表
                for (Map<String, Object> notice : noticeList) {
                    // 关键修复：1. 先接收为 java.sql.Timestamp（匹配数据库字段类型）
                    java.sql.Timestamp publishTimestamp = (java.sql.Timestamp) notice.get("publish_time");
                    // 2. 直接转换为 java.util.Date（Timestamp 继承自 Date，可直接赋值）
                    java.util.Date utilPublishTime = publishTimestamp;
                    // 3. 格式化时间（SimpleDateFormat 支持 util.Date，包含 Timestamp 信息）
                    String formatTime = sdf.format(utilPublishTime);
        %>
                    <!-- 公告卡片（点击跳转详情页） -->
                    <div class="notice-card" onclick="window.location.href='userNoticeDetail.jsp?id=<%= notice.get("id") %>'">
                        <h2 class="text-lg font-semibold text-gray-800 mb-2"><%= notice.get("title") %></h2>
                        <!-- 公告摘要（截取前100字，超出显示“...”） -->
                        <p class="text-gray-600 mb-4 line-clamp-2"><%= notice.get("content").toString().length() > 100 ? 
                            notice.get("content").toString().substring(0, 100) + "..." : notice.get("content") %></p>
                        <!-- 公告元信息（发布人、发布时间） -->
                        <div class="notice-meta">
                            <span><i class="fa fa-user mr-1"></i> 发布人：<%= notice.get("username") %></span>
                            <span><i class="fa fa-clock-o mr-1"></i> <%= formatTime %></span>
                            <span class="ml-auto text-primary"><i class="fa fa-angle-right"></i> 查看详情</span>
                        </div>
                    </div>
        <%
                }
            }
        %>
    </div>
</body>
</html>