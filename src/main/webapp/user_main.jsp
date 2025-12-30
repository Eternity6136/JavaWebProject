<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>会议室管理系统 - 普通用户</title>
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
            .sidebar-item { @apply flex items-center gap-3 px-4 py-3 text-gray-600 hover:bg-primary/10 hover:text-primary rounded-lg transition-all; }
            .sidebar-item.active { @apply bg-primary/10 text-primary font-medium; }
            .submenu-item { @apply flex items-center gap-2 px-8 py-2 text-gray-600 hover:text-primary transition-all text-sm; }
            .submenu-item.active { @apply text-primary font-medium; }
            .main-content { @apply flex-1 p-6 overflow-auto; }
        }
    </style>
</head>
<body class="bg-gray-50 h-screen flex overflow-hidden">
    <!-- 左侧菜单（固定不变） -->
    <aside class="bg-white w-64 shadow-md flex-shrink-0 hidden md:block">
        <div class="p-6 border-b">
            <h1 class="text-xl font-bold text-primary flex items-center">
                <i class="fa fa-building-o mr-2"></i>会议室管理系统
            </h1>
        </div>
        
        <div class="p-4">
            <div class="mb-6">
                <p class="text-xs uppercase text-gray-400 font-semibold mb-2 px-4">主导航</p>
                
                <!-- 系统首页 -->
                <div>
                    <% 
                        String pageContent = request.getParameter("content"); // 变量名改为pageContent
                        String homeActive = (pageContent == null || "home".equals(pageContent)) ? "active" : "";
                    %>
                    <a href="user_main.jsp?content=home" class="sidebar-item <%= homeActive %>">
                        <i class="fa fa-home w-5 text-center"></i>
                        <span>系统首页</span>
                    </a>
                </div>
                
                <!-- 公告信息 -->
                <div>
                    <% 
                        String announcementActive = "announcement".equals(pageContent) ? "active" : "";
                    %>
                    <a href="user_main.jsp?content=announcement" class="sidebar-item <%= announcementActive %>">
                        <i class="fa fa-bullhorn w-5 text-center"></i>
                        <span>公告信息</span>
                    </a>
                </div>
                
                <!-- 信息管理（带子菜单） -->
                <div>
                    <div id="infoManage" class="sidebar-item cursor-pointer">
                        <i class="fa fa-cogs w-5 text-center"></i>
                        <span>信息管理</span>
                        <i class="fa fa-chevron-down ml-auto text-xs transition-transform duration-300" id="infoManageIcon"></i>
                    </div>
                    
                    <div id="infoManageSubmenu" class="hidden mt-1">
                        <% 
                            String roomReserveActive = "roomReserve".equals(pageContent) ? "active" : "";
                        %>
                        <a href="user_main.jsp?content=roomReserve" class="submenu-item <%= roomReserveActive %>">会议室预约</a>
                        
                        <% 
                            String myReservationActive = "myReservation".equals(pageContent) ? "active" : "";
                        %>
                        <a href="user_main.jsp?content=myReservation" class="submenu-item <%= myReservationActive %>">预约记录</a>
                        
                        
                        <% 
                            String myMeetingActive = "myMeeting".equals(pageContent) ? "active" : "";
                        %>
                        <a href="user_main.jsp?content=myMeeting" class="submenu-item <%= myMeetingActive %>">我的会议</a>
                        
                        <% 
                            String feedbackActive = "feedback".equals(pageContent) ? "active" : "";
                        %>
                        <a href="user_main.jsp?content=feedback" class="submenu-item <%= feedbackActive %>">员工反馈</a>
                    </div>
                </div>
            </div>
        </div>
    </aside>
    
    <!-- 右侧主内容区（动态切换） -->
    <div class="flex-1 flex flex-col overflow-hidden">
        <!-- 顶部导航（固定不变） -->
        <header class="bg-white shadow-sm py-4 px-6 flex justify-between items-center">
            <button class="md:hidden text-gray-600" id="menuToggle">
                <i class="fa fa-bars text-xl"></i>
            </button>
            
            <div class="flex items-center gap-4">
                <div class="relative">
                    <button class="flex items-center gap-2 text-gray-700 hover:text-primary transition-colors">
                        <img src="https://picsum.photos/id/1005/40/40" alt="用户头像" class="w-8 h-8 rounded-full object-cover border-2 border-primary/20">
                        <span class="hidden sm:inline font-medium"><%= session.getAttribute("username") %></span>
                        <i class="fa fa-chevron-down text-xs"></i>
                    </button>
                </div>
                
                <a href="login.jsp" class="text-gray-600 hover:text-red-500 transition-colors">
                    <i class="fa fa-sign-out"></i>
                </a>
            </div>
        </header>
        
        <!-- 动态内容区 -->
        <main class="main-content bg-gray-50">
            <% 
                String PageContent = request.getParameter("content"); // 变量名改为pageContent
                if (PageContent == null || "home".equals(PageContent)) { 
            %>
                <!-- 系统首页内容（原首页代码） -->
                <div class="bg-white rounded-xl shadow-sm p-6 mb-6">
                    <h2 class="text-xl font-bold text-gray-800 mb-4">欢迎使用会议室预定管理系统</h2>
                    <p class="text-gray-600">
                        这里是普通用户的系统首页，您可以通过左侧菜单进行会议室预约、查看预约记录等操作。
                    </p>
                </div>
                
                <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
                    <div class="bg-white rounded-xl shadow-sm p-6 hover:shadow-md transition-shadow">
                        <div class="flex items-center gap-4">
                            <div class="w-12 h-12 rounded-full bg-primary/10 flex items-center justify-center text-primary">
                                <i class="fa fa-calendar-plus-o text-xl"></i>
                            </div>
                            <div>
                                <h3 class="font-semibold text-gray-800">会议室预约</h3>
                                <p class="text-sm text-gray-500">快速预约所需会议室</p>
                            </div>
                        </div>
                        <a href="user_main.jsp?content=roomReserve" class="mt-4 inline-block text-primary text-sm hover:underline">
                            立即预约 <i class="fa fa-arrow-right ml-1"></i>
                        </a>
                    </div>
                    
                    <div class="bg-white rounded-xl shadow-sm p-6 hover:shadow-md transition-shadow">
                        <div class="flex items-center gap-4">
                            <div class="w-12 h-12 rounded-full bg-secondary/10 flex items-center justify-center text-secondary">
                                <i class="fa fa-history text-xl"></i>
                            </div>
                            <div>
                                <h3 class="font-semibold text-gray-800">我的预约</h3>
                                <p class="text-sm text-gray-500">查看所有预约记录</p>
                            </div>
                        </div>
                        <a href="user_main.jsp?content=myReservation" class="mt-4 inline-block text-primary text-sm hover:underline">
                            查看记录 <i class="fa fa-arrow-right ml-1"></i>
                        </a>
                    </div>
                    
                    <div class="bg-white rounded-xl shadow-sm p-6 hover:shadow-md transition-shadow">
                        <div class="flex items-center gap-4">
                            <div class="w-12 h-12 rounded-full bg-green-100 flex items-center justify-center text-green-600">
                                <i class="fa fa-comments-o text-xl"></i>
                            </div>
                            <div>
                                <h3 class="font-semibold text-gray-800">反馈建议</h3>
                                <p class="text-sm text-gray-500">提交您的意见和建议</p>
                            </div>
                        </div>
                        <a href="user_main.jsp?content=feedback" class="mt-4 inline-block text-primary text-sm hover:underline">
                            提交反馈 <i class="fa fa-arrow-right ml-1"></i>
                        </a>
                    </div>
                </div>
            <% 
                } else if ("roomReserve".equals(PageContent)) { 
                    %><jsp:include page="roomReserve.jsp" /><% 
                } else if ("myReservation".equals(PageContent)) { 
                    %><jsp:include page="myReservation.jsp" /><% 
                } else if ("announcement".equals(PageContent)) { 
                    %><jsp:include page="userNoticeList.jsp" /><% 
                } else if ("meetingManage".equals(PageContent)) { 
                    %><jsp:include page="meetingManage.jsp" /><% 
                } else if ("myMeeting".equals(PageContent)) { 
                    %><jsp:include page="myMeeting.jsp" /><% 
                } else if ("feedback".equals(PageContent)) { 
                    %><jsp:include page="feedback.jsp" /><% 
                } 
            %>
        </main>
    </div>

    <script>
        // 子菜单展开/折叠
        const infoManage = document.getElementById('infoManage');
        const infoManageSubmenu = document.getElementById('infoManageSubmenu');
        const infoManageIcon = document.getElementById('infoManageIcon');
        
        infoManage.addEventListener('click', () => {
            infoManageSubmenu.classList.toggle('hidden');
            infoManageIcon.classList.toggle('rotate-180');
        });
        
        // 移动端菜单切换
        const menuToggle = document.getElementById('menuToggle');
        const sidebar = document.querySelector('aside');
        
        menuToggle.addEventListener('click', () => {
            sidebar.classList.toggle('hidden');
            sidebar.classList.toggle('absolute');
            sidebar.classList.toggle('z-50');
            sidebar.classList.toggle('h-full');
        });
    </script>
</body>
</html>