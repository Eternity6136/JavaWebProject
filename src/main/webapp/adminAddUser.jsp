<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>新增用户 - 会议室管理系统（管理员）</title>
<script src="https://cdn.tailwindcss.com"></script>
<link
	href="https://cdn.jsdelivr.net/npm/font-awesome@4.7.0/css/font-awesome.min.css"
	rel="stylesheet">
<script>
	tailwind.config = {
		theme : {
			extend : {
				colors : {
					primary : '#165DFF',
				},
			}
		}
	}
</script>
<style type="text/tailwindcss">
        @layer utilities {
            .form-card { @apply bg-white rounded-2xl shadow-md p-8 w-full max-w-2xl mx-auto; }
            .input-field { @apply w-full px-4 py-3 rounded-lg border border-gray-300 focus:border-primary focus:ring-2 focus:ring-primary/20 outline-none transition-all; }
            .btn-primary { @apply bg-primary text-white py-3 px-6 rounded-lg font-medium hover:bg-primary/90 transition-all; }
            .btn-cancel { @apply border border-gray-300 text-gray-700 py-3 px-6 rounded-lg font-medium hover:bg-gray-50 transition-all; }
        }
    </style>
</head>
<body class="bg-gray-50 min-h-screen p-4">
	<div class="form-card">
		<div class="flex items-center gap-3 mb-6">
			<i class="fa fa-user-plus text-2xl text-primary"></i>
			<h1 class="text-xl font-bold text-gray-800">新增用户</h1>
		</div>

		<!-- 提示信息 -->
		<%
		String successMsg = (String) request.getAttribute("successMsg");
		String errorMsg = (String) request.getAttribute("errorMsg");
		if (successMsg != null && !successMsg.isEmpty()) {
		%>
		<div
			class="bg-green-50 border border-green-200 text-green-700 px-4 py-3 rounded mb-6">
			<i class="fa fa-check-circle mr-2"></i><%=successMsg%>
		</div>
		<%
		}
		%>
		<%
		if (errorMsg != null && !errorMsg.isEmpty()) {
		%>
		<div
			class="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded mb-6">
			<i class="fa fa-exclamation-circle mr-2"></i><%=errorMsg%>
		</div>
		<%
		}
		%>

		<!-- 用户添加表单 -->
		<form action="doAddUser.jsp" method="post">
			<div class="mb-6">
				<label for="username" class="block text-gray-700 mb-2">用户名</label> <input
					type="text" id="username" name="username" class="input-field"
					placeholder="请输入用户名（唯一标识）" required maxlength="50">
			</div>

			<div class="mb-6">
				<label for="password" class="block text-gray-700 mb-2">密码</label> <input
					type="password" id="password" name="password" class="input-field"
					placeholder="请输入密码" required maxlength="50">
			</div>

			<div class="mb-6">
				<label for="role" class="block text-gray-700 mb-2">用户角色</label> <select
					id="role" name="role" class="input-field" required>
					<option value="user">普通用户</option>
					<option value="admin">管理员</option>
				</select>
			</div>
			<%
			// 获取来源参数，默认返回用户管理页
			String from = request.getParameter("from");
			String backUrl = "adminUserManage.jsp"; // 默认跳转
			if ("home".equals(from)) {
				backUrl = "admin_main.jsp"; // 从主页进入则返回主页
			}
			%>
			<div class="flex gap-4 justify-end">
				<a href="<%= backUrl %>" class="btn-cancel">返回</a>
				<button type="submit" class="btn-primary">添加用户</button>
			</div>
		</form>
	</div>
</body>
</html>