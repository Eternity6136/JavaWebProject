<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*"%>
<%@ page import="util.DBUtil"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>用户管理 - 会议室管理系统（管理员）</title>
<script src="https://cdn.tailwindcss.com"></script>
<link
	href="https://cdn.jsdelivr.net/npm/font-awesome@4.7.0/css/font-awesome.min.css"
	rel="stylesheet">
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
            .table-container { @apply bg-white rounded-xl shadow-sm p-6 overflow-x-auto; }
            .operate-btn { @apply px-2 py-1 rounded text-sm hover:shadow-sm transition-shadow; }
        }
    </style>
</head>
<body class="bg-gray-50 min-h-screen p-4">
	<div class="max-w-6xl mx-auto mb-6">
		<div class="flex justify-end items-center gap-2">
			<!-- 新增用户按钮 -->
			<a href="adminAddUser.jsp?from=userManage"
				class="bg-primary text-white px-4 py-2 rounded-lg hover:bg-primary/90 transition-colors">
				<i class="fa fa-plus mr-1"></i> 新增用户
			</a>

			<!-- 退回主界面按钮 -->
			<a href="admin_main.jsp"
				class="bg-gray-600 text-white px-4 py-2 rounded-md hover:bg-gray-700 transition-colors">
				<i class="fa fa-sign-out mr-1"></i> 退回主界面
			</a>
		</div>
	</div>

	<!-- 提示信息 -->
	<div class="max-w-6xl mx-auto mb-6">
		<%
		String successMsg = (String) request.getAttribute("successMsg");
		String errorMsg = (String) request.getAttribute("errorMsg");
		if (successMsg != null && !successMsg.isEmpty()) {
		%>
		<div
			class="bg-green-50 border border-green-200 text-green-700 px-4 py-3 rounded">
			<i class="fa fa-check-circle mr-2"></i><%=successMsg%>
		</div>
		<%
		}
		%>
		<%
		if (errorMsg != null && !errorMsg.isEmpty()) {
		%>
		<div
			class="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded">
			<i class="fa fa-exclamation-circle mr-2"></i><%=errorMsg%>
		</div>
		<%
		}
		%>
	</div>

	<!-- 用户管理表格 -->
	<div class="max-w-6xl mx-auto">
		<div class="table-container">
			<%
			// 验证管理员登录状态
			if (session.getAttribute("username") == null || !"admin".equals(session.getAttribute("role"))) {
				response.sendRedirect("login.jsp");
				return;
			}

			// 查询所有用户（按ID升序排列）
			List<Map<String, Object>> userList = new ArrayList<>();
			try {
				// 修改排序条件为 id ASC
				userList = DBUtil.query("SELECT id, username, role FROM user ORDER BY id ASC");
			} catch (Exception e) {
				e.printStackTrace();
			%>
			<div class="text-center py-8 text-gray-500">
				<i class="fa fa-exclamation-circle mr-2"></i>用户数据加载失败，请稍后重试
			</div>
			<%
			return;
			}

			// 无用户时显示提示
			if (userList.isEmpty()) {
			%>
			<div class="text-center py-8">
				<i class="fa fa-user-o text-4xl text-gray-300 mb-4"></i>
				<p class="text-gray-500">暂无用户数据，点击「新增用户」创建第一个用户</p>
			</div>
			<%
			} else {
			%>
			<table class="min-w-full">
				<thead>
					<tr class="bg-gray-50 border-b">
						<th
							class="py-3 px-4 text-left text-sm font-semibold text-gray-700">ID</th>
						<th
							class="py-3 px-4 text-left text-sm font-semibold text-gray-700">用户名</th>
						<th
							class="py-3 px-4 text-left text-sm font-semibold text-gray-700">角色</th>
						<th
							class="py-3 px-4 text-left text-sm font-semibold text-gray-700">操作</th>
					</tr>
				</thead>
				<tbody>
					<%
					for (Map<String, Object> user : userList) {
					%>
					<tr class="border-b hover:bg-gray-50 transition-colors">
						<td class="py-3 px-4 text-sm text-gray-700"><%=user.get("id")%></td>
						<td class="py-3 px-4 text-sm text-gray-700"><%=user.get("username")%></td>
						<td class="py-3 px-4 text-sm text-gray-700"><%="admin".equals(user.get("role")) ? "管理员" : "普通用户"%>
						</td>
						<td class="py-3 px-4">
							<!-- 编辑按钮 --> <a href="adminEditUser.jsp?id=<%=user.get("id")%>"
							class="operate-btn bg-primary/10 text-primary mr-2"> <i
								class="fa fa-pencil mr-1"></i>编辑
						</a> <!-- 删除按钮 --> <a href="javascript:;"
							onclick="confirmDelete(<%=user.get("id")%>)"
							class="operate-btn bg-danger/10 text-danger"> <i
								class="fa fa-trash mr-1"></i>删除
						</a>
						</td>
					</tr>
					<%
					}
					%>
				</tbody>
			</table>
			<%
			}
			%>
		</div>
	</div>

	<!-- 删除确认弹窗脚本 -->
	<script>
        function confirmDelete(userId) {
            if (confirm("确定要删除该用户吗？删除后不可恢复！")) {
                // 后续可扩展删除逻辑，此处仅为示例
                alert("用户ID " + userId + " 删除操作触发");
            }
        }
    </script>
</body>
</html>