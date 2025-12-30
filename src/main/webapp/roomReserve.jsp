<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.util.Calendar" %>
<%@ page import="util.DBUtil" %>
<%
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
    <title>会议室预约</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://cdn.jsdelivr.net/npm/font-awesome@4.7.0/css/font-awesome.min.css" rel="stylesheet">
    <style>
        .room-card {
            transition: all 0.3s ease;
        }
        .room-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(0,0,0,0.1);
        }
        .back-btn:hover {
            transform: translateX(-3px);
        }
        .empty-state {
            animation: fadeIn 0.5s ease;
        }
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(10px); }
            to { opacity: 1; transform: translateY(0); }
        }
    </style>
</head>
<body class="bg-gray-50 min-h-screen">
    <div class="container mx-auto p-6">
        <!-- 顶部导航 -->
        <div class="flex items-center justify-between mb-6">
            <div class="flex items-center">
                <a href="user_main.jsp?content=home" 
                   class="back-btn flex items-center text-gray-600 hover:text-primary mr-4 transition-all duration-200">
                    <i class="fa fa-arrow-left mr-2"></i>
                    <span>返回首页</span>
                </a>
                <h1 class="text-2xl font-bold text-gray-800 flex items-center">
                    <i class="fa fa-calendar-plus-o text-primary mr-3"></i>
                    会议室预约
                </h1>
            </div>
            <div class="text-sm text-gray-500">
                <i class="fa fa-info-circle mr-1"></i>
                选择会议室开始预约
            </div>
        </div>
        
        <!-- 温馨提示 -->
        <div class="bg-blue-50 border border-blue-100 rounded-lg p-4 mb-6">
            <div class="flex items-start">
                <i class="fa fa-lightbulb-o text-blue-500 mt-1 mr-3"></i>
                <div>
                    <p class="text-sm text-blue-800 font-medium mb-1">预约须知</p>
                    <p class="text-xs text-blue-600">1. 需至少提前4小时预约</p>
                    <p class="text-xs text-blue-600">2. 每次最多选择2个连续时段（4小时）</p>
                    <p class="text-xs text-blue-600">3. 预约需管理员审核通过后方可使用</p>
                </div>
            </div>
        </div>
        
        <!-- 会议室列表 -->
        <div class="grid gap-6 md:grid-cols-2 lg:grid-cols-3">
            <%
                List<Map<String, Object>> rooms = new ArrayList<>();
                try {
                    rooms = DBUtil.query("SELECT id, name, capacity, location, equipment FROM meeting_room WHERE status = 'available' ORDER BY name");
                } catch (Exception e) {
                    e.printStackTrace();
                }
            %>
            
            <% for (Map<String, Object> room : rooms) { %>
                <div class="room-card bg-white rounded-lg border border-gray-200 p-5">
                    <div class="flex justify-between items-start mb-4">
                        <h3 class="font-semibold text-lg text-gray-800">
                            <i class="fa fa-building-o text-primary mr-2"></i>
                            <%= room.get("name") %>
                        </h3>
                    </div>
                    
                    <div class="space-y-2 text-sm text-gray-600 mb-4">
                        <div class="flex items-center">
                            <i class="fa fa-users w-4 mr-2 text-primary"></i>
                            <span>容量：<%= room.get("capacity") %>人</span>
                        </div>
                        <div class="flex items-center">
                            <i class="fa fa-map-marker w-4 mr-2 text-primary"></i>
                            <span>位置：<%= room.get("location") %></span>
                        </div>
                        <div class="flex items-start">
                            <i class="fa fa-cogs w-4 mr-2 mt-1 text-primary"></i>
                            <span>设备：<%= room.get("equipment") %></span>
                        </div>
                    </div>
                    
                    <a href="reserveForm.jsp?roomId=<%= room.get("id") %>" 
                       class="block w-full bg-primary text-white text-center py-3 rounded-lg hover:bg-primary/90 transition-colors font-medium">
                        <i class="fa fa-calendar-plus-o mr-2"></i>选择此会议室
                    </a>
                </div>
            <% } %>
            
            <% if (rooms.isEmpty()) { %>
                <div class="col-span-full empty-state">
                    <div class="bg-white rounded-xl shadow-sm p-8 text-center">
                        <i class="fa fa-building text-5xl mb-4 text-gray-300"></i>
                        <p class="text-lg text-gray-500 mb-2">暂无可用会议室</p>
                        <p class="text-sm text-gray-400 mb-4">请稍后再试或联系管理员</p>
                        <a href="user_main.jsp?content=home" 
                           class="inline-flex items-center text-primary hover:underline">
                            <i class="fa fa-home mr-2"></i>
                            返回首页
                        </a>
                    </div>
                </div>
            <% } %>
        </div>
    </div>

    <script>
        // 添加卡片点击动画
        document.querySelectorAll('.room-card').forEach(card => {
            card.addEventListener('click', function(e) {
                if (e.target.tagName === 'A') return; // 如果是链接，不处理
                
                const link = this.querySelector('a');
                if (link) {
                    // 添加点击反馈
                    this.style.transform = 'scale(0.98)';
                    setTimeout(() => {
                        this.style.transform = '';
                        window.location.href = link.href;
                    }, 150);
                }
            });
        });
    </script>
</body>
</html>