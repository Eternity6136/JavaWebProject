<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*"%>
<%@ page import="util.DBUtil"%>
<%
// 设置请求编码
request.setCharacterEncoding("UTF-8");
// 验证登录状态
if (session.getAttribute("username") == null || !"user".equals(session.getAttribute("role"))) {
	response.sendRedirect("login.jsp");
	return;
}
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>反馈提交结果</title>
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
					success : '#22C55E',
				},
			}
		}
	}
</script>
<style type="text/tailwindcss">
        @layer utilities {
            .btn-primary { @apply bg-primary text-white px-6 py-3 rounded-lg hover:bg-primary/90 transition-colors font-medium; }
            .alert-success { @apply bg-success/10 border border-success/20 text-success rounded-xl p-6 mb-6; }
            .alert-error { @apply bg-red-50 border border-red-200 text-red-700 rounded-xl p-6 mb-6; }
        }
    </style>
</head>
<body
	class="bg-gray-50 min-h-screen flex items-center justify-center p-4">
	<div class="container mx-auto max-w-2xl">
		<%
		String feedbackType = request.getParameter("feedbackType");
		String feedbackContent = request.getParameter("feedbackContent");
		// 处理contact为null的情况，避免传递null到SQL
		String contact = request.getParameter("contact") == null ? "" : request.getParameter("contact").trim();
		Integer userId = (Integer) session.getAttribute("userId");
		String username = (String) session.getAttribute("username");
		String error = null;
		String success = null;

		// 基础校验：类型和内容不能为空
		if (feedbackType == null || feedbackType.trim().isEmpty() || feedbackContent == null
				|| feedbackContent.trim().isEmpty()) {
			error = "反馈类型和内容不能为空";
		} else {
			try {
				// 关键修正：移除SQL中的username字段（feedback表无该字段），参数顺序与表字段匹配
				int affectedRows = DBUtil.execute(
					"INSERT INTO feedback (user_id, type, content, contact, status, create_time) "
					+ "VALUES (?, ?, ?, ?, 'pending', NOW())",
					userId, feedbackType, feedbackContent, contact // 与SQL参数占位符一一对应
				);
				// 验证是否插入成功（affectedRows>0说明数据已写入）
				if (affectedRows > 0) {
					success = "反馈提交成功！感谢您的宝贵意见，我们会在3个工作日内处理。";
				} else {
					error = "反馈提交失败，未写入任何数据，请重试";
				}
			} catch (Exception e) {
				e.printStackTrace(); // 查看控制台异常信息（如需进一步排查，可提供此日志）
				error = "系统错误，请稍后重试：" + e.getMessage();
			}
		}
		%>
		<div class="bg-white rounded-2xl shadow-lg p-8">
			<div class="text-center mb-6">
				<h1 class="text-2xl font-bold text-gray-800 mb-2">
					<%
					if (success != null) {
					%>
					反馈提交成功
					<%
					} else {
					%>
					反馈提交失败
					<%
					}
					%>
				</h1>
				<p class="text-gray-600">会议室管理系统 - 反馈结果</p>
			</div>
			<%
			if (success != null) {
			%>
			<div class="alert-success">
				<div class="flex items-center justify-center mb-4">
					<div
						class="w-16 h-16 bg-success/20 rounded-full flex items-center justify-center">
						<i class="fa fa-check-circle text-3xl text-success"></i>
					</div>
				</div>
				<h3 class="text-lg font-semibold text-center mb-2"><%=success%></h3>
				<div class="bg-white rounded-lg p-4 mt-4 border">
					<h4 class="font-medium text-gray-800 mb-2">反馈详情：</h4>
					<div class="space-y-2 text-sm text-gray-600">
						<div class="flex">
							<span class="w-20 text-gray-500">反馈类型：</span> <span
								class="flex-1"><%=feedbackType%></span>
						</div>
						<div class="flex">
							<span class="w-20 text-gray-500">反馈内容：</span> <span
								class="flex-1"><%=feedbackContent%></span>
						</div>
						<%
						if (!contact.isEmpty()) { // 仅当contact有值时显示
						%>
						<div class="flex">
							<span class="w-20 text-gray-500">联系方式：</span> <span
								class="flex-1"><%=contact%></span>
						</div>
						<%
						}
						%>
						<div class="flex">
							<span class="w-20 text-gray-500">提交时间：</span> <span
								class="flex-1"><%=new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new java.util.Date())%></span>
						</div>
					</div>
				</div>
			</div>
			<%
			} else if (error != null) {
			%>
			<div class="alert-error">
				<div class="flex items-center justify-center mb-4">
					<div
						class="w-16 h-16 bg-red-100 rounded-full flex items-center justify-center">
						<i class="fa fa-exclamation-circle text-3xl text-red-600"></i>
					</div>
				</div>
				<h3 class="text-lg font-semibold text-center mb-2">提交失败</h3>
				<p class="text-center"><%=error%></p>
			</div>
			<%
			}
			%>
			<div class="flex flex-col sm:flex-row gap-4 justify-center mt-8">
				<a href="user_main.jsp?content=feedback"
					class="btn-primary bg-gray-600 hover:bg-gray-700 text-center">
					<i class="fa fa-arrow-left mr-2"></i>返回反馈页面
				</a> <a href="user_main.jsp" class="btn-primary text-center"> <i
					class="fa fa-home mr-2"></i>返回系统首页
				</a>
				<%
				if (success != null) {
				%>
				<a href="user_main.jsp?content=feedback"
					class="btn-primary bg-green-600 hover:bg-green-700 text-center">
					<i class="fa fa-plus mr-2"></i>继续提交反馈
				</a>
				<%
				}
				%>
			</div>
		</div>
	</div>
</body>
</html>