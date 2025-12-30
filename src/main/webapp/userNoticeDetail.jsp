<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="util.DBUtil" %>
<%@ page import="java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>公告详情 - 会议室管理系统</title>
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
            .notice-detail { @apply bg-white rounded-xl shadow-sm p-8 max-w-3xl mx-auto; }
            .notice-header { @apply border-b pb-4 mb-6; }
            .notice-meta { @apply text-sm text-gray-500 flex items-center gap-4 mt-2; }
            .notice-content { @apply text-gray-600 leading-relaxed; }
        }
    </style>
</head>
<body class="bg-gray-50 min-h-screen p-4">
    <div class="notice-detail">
        <!-- 返回列表按钮 -->
        <a href="user_main.jsp?content=announcement" class="inline-block mb-4 text-primary hover:underline">
            <i class="fa fa-angle-left mr-1"></i> 返回公告列表
        </a>

        <%
            // 验证普通用户登录状态
            if (session.getAttribute("username") == null || !"user".equals(session.getAttribute("role"))) {
                response.sendRedirect("login.jsp");
                return;
            }

            // 获取公告ID（从列表页跳转时携带）
            String noticeIdStr = request.getParameter("id");
            if (noticeIdStr == null || noticeIdStr.trim().isEmpty()) {
        %>
                <div class="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded text-center">
                    <i class="fa fa-exclamation-circle mr-2"></i>公告ID不存在，请从公告列表进入
                </div>
                <div class="text-center mt-4">
                    <a href="userNoticeList.jsp" class="text-primary hover:underline">返回公告列表</a>
                </div>
        <%
                return;
            }

            // 从notice表查询单条公告详情
            Map<String, Object> notice = null;
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
            try {
                notice = DBUtil.queryOne(
                    "SELECT n.id, n.title, n.content, n.publish_time, u.username " +
                    "FROM notice n " +
                    "JOIN user u ON n.admin_id = u.id " +
                    "WHERE n.id = ? AND n.status = 1", // 只查询“显示状态”的公告
                    Integer.parseInt(noticeIdStr)
                );
            } catch (NumberFormatException e) {
        %>
                <div class="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded text-center">
                    <i class="fa fa-exclamation-circle mr-2"></i>公告ID格式错误
                </div>
        <%
                return;
            } catch (Exception e) {
                e.printStackTrace();
        %>
                <div class="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded text-center">
                    <i class="fa fa-exclamation-circle mr-2"></i>公告加载失败，请稍后重试
                </div>
        <%
                return;
            }

            // 公告不存在或已隐藏时提示
            if (notice == null) {
        %>
                <div class="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded text-center">
                    <i class="fa fa-exclamation-circle mr-2"></i>该公告不存在或已隐藏
                </div>
                <div class="text-center mt-4">
                    <a href="userNoticeList.jsp" class="text-primary hover:underline">返回公告列表</a>
                </div>
        <%
                return;
            }

            // 关键修复：明确区分 Date 类并完成类型转换
            // 1. 数据库返回的 publish_time 是 java.sql.Date 类型，需明确标注
            java.sql.Timestamp publishTimestamp = (java.sql.Timestamp) notice.get("publish_time");
            // 2. 将 java.sql.Date 转换为 java.util.Date（SimpleDateFormat 仅支持 util.Date）
            java.util.Date utilPublishTime = publishTimestamp;
            // 3. 格式化时间
            String formatTime = sdf.format(utilPublishTime);
        %>

        <!-- 公告详情内容 -->
        <div class="notice-header">
            <h1 class="text-2xl font-bold text-gray-800"><%= notice.get("title") %></h1>
            <div class="notice-meta">
                <span><i class="fa fa-user mr-1"></i> 发布人：<%= notice.get("username") %></span>
                <span><i class="fa fa-clock-o mr-1"></i> 发布时间：<%= formatTime %></span>
            </div>
        </div>

        <div class="notice-content">
            <%
                // 公告内容按原格式展示（处理换行：将数据库中可能的\n替换为HTML的<br>）
                String content = notice.get("content").toString().replace("\n", "<br>");
                out.print(content);
            %>
        </div>
    </div>
</body>
</html>