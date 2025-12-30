<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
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
    <title>员工反馈</title>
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
</head>
<body class="bg-gray-50 min-h-screen">
    <div class="container mx-auto p-6 max-w-4xl">
        <h1 class="text-2xl font-bold mb-2 text-gray-800">提交反馈建议</h1>
        <p class="text-gray-600 mb-6">我们重视您的每一条反馈，这将帮助我们改进系统和服务</p>
        
        <%
            String error = (String) request.getAttribute("error");
            String success = (String) request.getAttribute("success");
        %>
        
        <% if (error != null) { %>
            <div class="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded mb-6 flex items-center">
                <i class="fa fa-exclamation-circle mr-3"></i>
                <div>
                    <p class="font-medium">提交失败</p>
                    <p class="text-sm"><%= error %></p>
                </div>
            </div>
        <% } %>
        
        <% if (success != null) { %>
            <div class="bg-green-50 border border-green-200 text-green-700 px-4 py-3 rounded mb-6 flex items-center">
                <i class="fa fa-check-circle mr-3"></i>
                <div>
                    <p class="font-medium">提交成功</p>
                    <p class="text-sm"><%= success %></p>
                </div>
            </div>
        <% } %>
        
        <div class="bg-white rounded-xl shadow-sm p-6">
            <form action="doFeedback.jsp" method="post" class="space-y-6">
                <div>
                    <label for="feedbackType" class="block text-sm font-medium text-gray-700 mb-2">
                        反馈类型 <span class="text-red-500">*</span>
                    </label>
                    <select id="feedbackType" name="feedbackType" 
                            class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary/50 focus:border-primary transition-all" 
                            required>
                        <option value="">请选择反馈类型</option>
                        <option value="设备问题">会议室设备问题</option>
                        <option value="预约流程">预约流程建议</option>
                        <option value="系统功能">系统功能建议</option>
                        <option value="服务质量">服务质量反馈</option>
                        <option value="其他">其他建议</option>
                    </select>
                </div>
                
                <div>
                    <label for="feedbackContent" class="block text-sm font-medium text-gray-700 mb-2">
                        反馈内容 <span class="text-red-500">*</span>
                    </label>
                    <textarea id="feedbackContent" name="feedbackContent" rows="6" 
                              class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary/50 focus:border-primary transition-all resize-none"
                              placeholder="请详细描述您遇到的问题或建议，我们将认真阅读并及时处理..."
                              required></textarea>
                    <p class="text-xs text-gray-500 mt-1">请尽量详细描述，以便我们更好地理解您的问题</p>
                </div>
                
                <div>
                    <label for="contact" class="block text-sm font-medium text-gray-700 mb-2">
                        联系方式
                    </label>
                    <input type="text" id="contact" name="contact" 
                           class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary/50 focus:border-primary transition-all"
                           placeholder="手机号或邮箱（选填，方便我们回复您）">
                </div>
                
                <div class="flex items-center justify-between pt-4 border-t border-gray-200">
                    <div class="text-sm text-gray-500">
                        <i class="fa fa-info-circle mr-1"></i>
                        我们会在3个工作日内处理您的反馈
                    </div>
                    <div class="space-x-3">
                        <button type="reset" class="px-6 py-2 border border-gray-300 text-gray-700 rounded-lg hover:bg-gray-50 transition-colors">
                            重置
                        </button>
                        <button type="submit" class="px-6 py-2 bg-primary text-white rounded-lg hover:bg-primary/90 transition-colors font-medium">
                            <i class="fa fa-send mr-2"></i>提交反馈
                        </button>
                    </div>
                </div>
            </form>
        </div>
        
        <!-- 反馈提示 -->
        <div class="mt-8 grid gap-4 md:grid-cols-3">
            <div class="bg-blue-50 border border-blue-200 rounded-lg p-4">
                <div class="flex items-center mb-2">
                    <i class="fa fa-lightbulb-o text-blue-500 mr-2"></i>
                    <h3 class="font-medium text-blue-800">功能建议</h3>
                </div>
                <p class="text-sm text-blue-700">如果您有新的功能想法，欢迎告诉我们</p>
            </div>
            <div class="bg-green-50 border border-green-200 rounded-lg p-4">
                <div class="flex items-center mb-2">
                    <i class="fa fa-bug text-green-500 mr-2"></i>
                    <h3 class="font-medium text-green-800">问题反馈</h3>
                </div>
                <p class="text-sm text-green-700">遇到系统问题？请详细描述重现步骤</p>
            </div>
            <div class="bg-purple-50 border border-purple-200 rounded-lg p-4">
                <div class="flex items-center mb-2">
                    <i class="fa fa-heart text-purple-500 mr-2"></i>
                    <h3 class="font-medium text-purple-800">服务评价</h3>
                </div>
                <p class="text-sm text-purple-700">您对我们服务的评价对我们很重要</p>
            </div>
        </div>
    </div>
</body>
</html>