<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>发布公告 - 会议室管理系统</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://cdn.jsdelivr.net/npm/font-awesome@4.7.0/css/font-awesome.min.css" rel="stylesheet">
    <script>
        tailwind.config = {
            theme: {
                extend: {
                    colors: {
                        primary: '#165DFF',
                    },
                }
            }
        }
    </script>
    <style type="text/tailwindcss">
        @layer utilities {
            .form-card { @apply bg-white rounded-2xl shadow-md p-8 w-full max-w-3xl mx-auto; }
            .input-field { @apply w-full px-4 py-3 rounded-lg border border-gray-300 focus:border-primary focus:ring-2 focus:ring-primary/20 outline-none transition-all; }
            .btn-primary { @apply bg-primary text-white py-3 px-6 rounded-lg font-medium hover:bg-primary/90 transition-all; }
            .btn-cancel { @apply border border-gray-300 text-gray-700 py-3 px-6 rounded-lg font-medium hover:bg-gray-50 transition-all; }
        }
    </style>
</head>
<body class="bg-gray-50 min-h-screen p-4">
    <div class="form-card">
        <div class="flex items-center gap-3 mb-6">
            <i class="fa fa-bullhorn text-2xl text-primary"></i>
            <h1 class="text-xl font-bold text-gray-800">发布公告</h1>
        </div>

        <!-- 显示提示信息 -->
        <% 
            String successMsg = (String) request.getAttribute("successMsg");
            String errorMsg = (String) request.getAttribute("errorMsg");
            if (successMsg != null && !successMsg.isEmpty()) {
        %>
            <div class="bg-green-50 border border-green-200 text-green-700 px-4 py-3 rounded mb-6">
                <i class="fa fa-check-circle mr-2"></i><%= successMsg %>
            </div>
        <% } %>
        <% if (errorMsg != null && !errorMsg.isEmpty()) { %>
            <div class="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded mb-6">
                <i class="fa fa-exclamation-circle mr-2"></i><%= errorMsg %>
            </div>
        <% } %>

        <!-- 公告发布表单 -->
        <form action="doAddNotice.jsp" method="post">
            <div class="mb-6">
                <label for="title" class="block text-gray-700 mb-2">公告标题</label>
                <input type="text" id="title" name="title" class="input-field" placeholder="请输入公告标题（不超过100字）" required maxlength="100">
            </div>

            <div class="mb-6">
                <label for="content" class="block text-gray-700 mb-2">公告内容</label>
                <textarea id="content" name="content" rows="8" class="input-field" placeholder="请输入公告详细内容" required></textarea>
            </div>

            <div class="flex gap-4 justify-end">
                <a href="admin_main.jsp" class="btn-cancel">返回</a>
                <button type="submit" class="btn-primary">发布公告</button>
            </div>
        </form>
    </div>
</body>
</html>