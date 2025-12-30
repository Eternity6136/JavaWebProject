<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="util.DBUtil" %>
<%@ page import="java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>公告管理 - 会议室管理系统（管理员）</title>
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
                        warning: '#FF7D00',
                    },
                }
            }
        }
    </script>
    <style type="text/tailwindcss">
        @layer utilities {
            .table-container { @apply bg-white rounded-xl shadow-sm p-6 overflow-x-auto; }
            .status-tag { @apply px-2 py-1 rounded text-xs font-medium; }
            .operate-btn { @apply px-2 py-1 rounded text-sm hover:shadow-sm transition-shadow; }
        }
    </style>
</head>
<body class="bg-gray-50 min-h-screen p-4">
    <!-- 页面头部 -->
    <div class="max-w-6xl mx-auto mb-6">
        <div class="flex justify-between items-center">
            <div class="flex items-center gap-3">
                <i class="fa fa-bullhorn text-2xl text-primary"></i>
                <h1 class="text-2xl font-bold text-gray-800">公告管理</h1>
            </div>
            <!-- 新增公告按钮 -->
            <a href="addNotice.jsp" class="bg-primary text-white px-4 py-2 rounded-lg hover:bg-primary/90 transition-colors">
                <i class="fa fa-plus mr-1"></i> 发布新公告
            </a>
        </div>
        <p class="text-gray-500 mt-1">管理所有公告（支持编辑、显示/隐藏、删除操作）</p>
    </div>

    <!-- 提示信息 -->
    <div class="max-w-6xl mx-auto mb-6">
        <% 
            String successMsg = (String) request.getAttribute("successMsg");
            String errorMsg = (String) request.getAttribute("errorMsg");
            if (successMsg != null && !successMsg.isEmpty()) {
        %>
            <div class="bg-green-50 border border-green-200 text-green-700 px-4 py-3 rounded">
                <i class="fa fa-check-circle mr-2"></i><%= successMsg %>
            </div>
        <% } %>
        <% if (errorMsg != null && !errorMsg.isEmpty()) { %>
            <div class="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded">
                <i class="fa fa-exclamation-circle mr-2"></i><%= errorMsg %>
            </div>
        <% } %>
    </div>

    <!-- 公告管理表格 -->
    <div class="max-w-6xl mx-auto">
        <div class="table-container">
            <%
                // 验证管理员登录状态（非管理员跳转登录页）
                if (session.getAttribute("username") == null || !"admin".equals(session.getAttribute("role"))) {
                    response.sendRedirect("login.jsp");
                    return;
                }

                // 从notice表查询所有公告（含显示/隐藏），按发布时间倒序
                List<Map<String, Object>> noticeList = new ArrayList<>();
                SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
                try {
                    noticeList = DBUtil.query(
                        "SELECT n.id, n.title, n.publish_time, n.status, u.username " +
                        "FROM notice n " +
                        "JOIN user u ON n.admin_id = u.id " + // 关联发布管理员姓名
                        "ORDER BY n.publish_time DESC"
                    );
                } catch (Exception e) {
                    e.printStackTrace();
            %>
                    <div class="text-center py-8 text-gray-500">
                        <i class="fa fa-exclamation-circle mr-2"></i>公告数据加载失败，请稍后重试
                    </div>
            <%
                    return;
                }

                // 无公告时显示提示
                if (noticeList.isEmpty()) {
            %>
                    <div class="text-center py-8">
                        <i class="fa fa-inbox text-4xl text-gray-300 mb-4"></i>
                        <p class="text-gray-500">暂无公告数据，点击「发布新公告」创建第一条公告</p>
                    </div>
            <%
                } else {
            %>
                    <table class="min-w-full">
                        <thead>
                            <tr class="bg-gray-50 border-b">
                                <th class="py-3 px-4 text-left text-sm font-semibold text-gray-700">ID</th>
                                <th class="py-3 px-4 text-left text-sm font-semibold text-gray-700">公告标题</th>
                                <th class="py-3 px-4 text-left text-sm font-semibold text-gray-700">发布人</th>
                                <th class="py-3 px-4 text-left text-sm font-semibold text-gray-700">发布时间</th>
                                <th class="py-3 px-4 text-left text-sm font-semibold text-gray-700">状态</th>
                                <th class="py-3 px-4 text-left text-sm font-semibold text-gray-700">操作</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Map<String, Object> notice : noticeList) { 
                                // 处理时间格式（数据库返回Timestamp类型）
                                java.sql.Timestamp publishTimestamp = (java.sql.Timestamp) notice.get("publish_time");
                                String formatTime = sdf.format(publishTimestamp);
                                // 处理状态显示（1=显示，0=隐藏）
                                int status = (Integer) notice.get("status");
                                String statusText = status == 1 ? "显示" : "隐藏";
                                String statusTagClass = status == 1 ? "bg-success/10 text-success" : "bg-gray-100 text-gray-500";
                            %>
                                <tr class="border-b hover:bg-gray-50 transition-colors">
                                    <td class="py-3 px-4 text-sm text-gray-700"><%= notice.get("id") %></td>
                                    <td class="py-3 px-4 text-sm text-gray-700"><%= notice.get("title") %></td>
                                    <td class="py-3 px-4 text-sm text-gray-700"><%= notice.get("username") %></td>
                                    <td class="py-3 px-4 text-sm text-gray-700"><%= formatTime %></td>
                                    <td class="py-3 px-4">
                                        <span class="status-tag <%= statusTagClass %>"><%= statusText %></span>
                                    </td>
                                    <td class="py-3 px-4">
                                        <!-- 编辑按钮：跳转编辑页 -->
                                        <a href="adminNoticeEdit.jsp?id=<%= notice.get("id") %>" 
                                           class="operate-btn bg-primary/10 text-primary mr-2">
                                            <i class="fa fa-pencil mr-1"></i>编辑
                                        </a>
                                        <!-- 显示/隐藏切换按钮：调用处理逻辑 -->
                                        <a href="adminNoticeOperate.jsp?operate=toggleStatus&id=<%= notice.get("id") %>&currentStatus=<%= status %>" 
                                           class="operate-btn <%= status == 1 ? "bg-warning/10 text-warning" : "bg-success/10 text-success" %> mr-2">
                                            <i class="fa fa-toggle-<%= status == 1 ? "off" : "on" %> mr-1"></i>
                                            <%= status == 1 ? "隐藏" : "显示" %>
                                        </a>
                                        <!-- 删除按钮：确认后调用处理逻辑 -->
                                        <a href="javascript:;" 
                                           onclick="confirmDelete(<%= notice.get("id") %>)" 
                                           class="operate-btn bg-danger/10 text-danger">
                                            <i class="fa fa-trash mr-1"></i>删除
                                        </a>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
            <%
                }
            %>
        </div>
    </div>

    <!-- 删除确认弹窗脚本 -->
    <script>
        function confirmDelete(noticeId) {
            if (confirm("确定要删除这条公告吗？删除后不可恢复！")) {
                window.location.href = "adminNoticeOperate.jsp?operate=delete&id=" + noticeId;
            }
        }
    </script>
</body>
</html>