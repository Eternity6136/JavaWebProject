<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>会议室预定管理系统 - 登录</title>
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
            .login-card { @apply bg-white rounded-2xl shadow-lg p-8 w-full max-w-md transition-all duration-300 hover:shadow-xl; }
            .input-field { @apply w-full px-4 py-3 rounded-lg border border-gray-300 focus:border-primary focus:ring-2 focus:ring-primary/20 outline-none transition-all; }
            .btn-primary { @apply w-full bg-primary text-white py-3 rounded-lg font-medium hover:bg-primary/90 transition-all; }
            .role-btn { @apply flex-1 py-2 rounded-lg border transition-all font-medium; }
            .role-btn-active { @apply border-primary bg-primary/10 text-primary; }
            .role-btn-inactive { @apply border-gray-300 hover:border-primary/50 hover:bg-gray-50; }
        }
    </style>
</head>
<body class="bg-gray-50 min-h-screen flex items-center justify-center p-4">
    <div class="login-card">
        <div class="text-center mb-8">
            <h1 class="text-[clamp(1.5rem,3vw,2rem)] font-bold text-gray-800 mb-2">会议室预定管理系统</h1>
            <p class="text-gray-500">请登录您的账号</p>
        </div>
        
        <!-- 显示错误信息 -->
        <% 
            String errorMsg = (String) request.getAttribute("errorMsg");
            if (errorMsg != null && !errorMsg.isEmpty()) {
        %>
            <div class="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded mb-6">
                <i class="fa fa-exclamation-circle mr-2"></i><%= errorMsg %>
            </div>
        <% } %>
        
        <!-- 角色选择 -->
        <div class="flex gap-2 mb-6">
            <button id="userRole" class="role-btn role-btn-active">
                <i class="fa fa-user mr-2"></i>普通用户
            </button>
            <button id="adminRole" class="role-btn role-btn-inactive">
                <i class="fa fa-user-secret mr-2"></i>管理员
            </button>
        </div>
        
        <!-- 登录表单 -->
        <form id="loginForm" action="checkLogin.jsp" method="post">
            <input type="hidden" id="role" name="role" value="user">
            
            <div class="mb-4">
                <label for="username" class="block text-gray-700 mb-2">用户名</label>
                <div class="relative">
                    <!-- 图标左移并缩小，增加与输入内容的间距 -->
                    <span class="absolute left-2 top-1/2 -translate-y-1/2 text-gray-400 text-sm">
                        <i class="fa fa-user"></i>
                    </span>
                    <!-- 大幅增加左侧内边距，确保输入内容从图标右侧足够远的位置开始 -->
                    <input type="text" id="username" name="username" class="input-field pl-12" placeholder="请输入用户名" required>
                </div>
            </div>
            
            <div class="mb-6">
                <label for="password" class="block text-gray-700 mb-2">密码</label>
                <div class="relative">
                    <!-- 图标左移并缩小，增加与输入内容的间距 -->
                    <span class="absolute left-2 top-1/2 -translate-y-1/2 text-gray-400 text-sm">
                        <i class="fa fa-lock"></i>
                    </span>
                    <!-- 大幅增加左侧内边距，确保输入内容从图标右侧足够远的位置开始 -->
                    <input type="password" id="password" name="password" class="input-field pl-12" placeholder="请输入密码" required>
                </div>
            </div>
            
            <button type="submit" class="btn-primary mb-4">
                <i class="fa fa-sign-in mr-2"></i>登录
            </button>
        </form>
    </div>

    <script>
        // 角色选择功能
        const userRoleBtn = document.getElementById('userRole');
        const adminRoleBtn = document.getElementById('adminRole');
        const roleInput = document.getElementById('role');
        
        userRoleBtn.addEventListener('click', () => {
            roleInput.value = 'user';
            userRoleBtn.classList.remove('role-btn-inactive');
            userRoleBtn.classList.add('role-btn-active');
            adminRoleBtn.classList.remove('role-btn-active');
            adminRoleBtn.classList.add('role-btn-inactive');
        });
        
        adminRoleBtn.addEventListener('click', () => {
            roleInput.value = 'admin';
            adminRoleBtn.classList.remove('role-btn-inactive');
            adminRoleBtn.classList.add('role-btn-active');
            userRoleBtn.classList.remove('role-btn-active');
            userRoleBtn.classList.add('role-btn-inactive');
        });
    </script>
</body>
</html>