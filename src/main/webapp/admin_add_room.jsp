<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*"%>
<%@ page import="java.util.ArrayList"%>
<%@ page import="java.util.List"%>
<%
// 验证登录状态（仅管理员可访问）
if (session.getAttribute("username") == null || !"admin".equals(session.getAttribute("role"))) {
    response.sendRedirect("login.jsp");
    return;
}
// 处理表单提交逻辑：添加请求编码设置，确保POST参数UTF-8解码
request.setCharacterEncoding("UTF-8");
// 响应编码设置，确保页面输出中文无乱码
response.setContentType("text/html; charset=UTF-8");
response.setCharacterEncoding("UTF-8");
String errorMsg = "";
String successMsg = "";
if ("POST".equalsIgnoreCase(request.getMethod())) {
    // 1. 获取表单参数（移除category和description）
    String roomName = request.getParameter("roomName") != null ? request.getParameter("roomName").trim() : "";
    String capacityStr = request.getParameter("capacity") != null ? request.getParameter("capacity").trim() : "";
    String location = request.getParameter("location") != null ? request.getParameter("location").trim() : "";
    String[] equipmentArr = request.getParameterValues("equipment");
    String status = request.getParameter("status") != null ? request.getParameter("status").trim() : "";
    // 2. 参数合法性验证（仅验证表中必填字段）
    boolean isValid = true;
    if (roomName.isEmpty()) {
        errorMsg = "会议室名称不能为空";
        isValid = false;
    } else if (capacityStr.isEmpty()) {
        errorMsg = "容纳人数不能为空";
        isValid = false;
    } else if (location.isEmpty()) {
        errorMsg = "所在位置不能为空";
        isValid = false;
    } else if (status.isEmpty()) {
        errorMsg = "请选择启用状态";
        isValid = false;
    }
    // 验证容纳人数为正整数
    int capacity = 0;
    if (isValid) {
        try {
            capacity = Integer.parseInt(capacityStr);
            if (capacity < 1) {
                errorMsg = "容纳人数必须为正整数";
                isValid = false;
            }
        } catch (NumberFormatException e) {
            errorMsg = "容纳人数格式错误，请输入数字";
            isValid = false;
        }
    }
    // 处理设备参数（拼接为字符串）
    String equipment = "";
    if (equipmentArr != null && equipmentArr.length > 0) {
        equipment = String.join("、", equipmentArr);
    }
    // 3. 数据库插入操作：修复连接URL，添加characterEncoding和useUnicode
    if (isValid) {
        // 数据库连接URL强化编码设置
        String dbUrl = "jdbc:mysql://localhost:3306/meeting_room_db?useSSL=false&serverTimezone=UTC&characterEncoding=utf8&useUnicode=true&allowMultiQueries=true";
        String dbUser = "root";
        String dbPwd = "123456";
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            // 加载驱动并建立连接
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(dbUrl, dbUser, dbPwd);
            // 插入SQL（仅包含表中存在的字段）
            String sql = "INSERT INTO meeting_room " +
                        "(name, capacity, location, equipment, status, create_time) " +
                        "VALUES (?, ?, ?, ?, ?, NOW())";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, roomName);
            pstmt.setInt(2, capacity);
            pstmt.setString(3, location);
            pstmt.setString(4, equipment);
            pstmt.setString(5, status.equals("可用") ? "available" : "maintenance");
            // 执行插入
            int rowsAffected = pstmt.executeUpdate();
            if (rowsAffected > 0) {
                // 添加成功，跳转至会议室管理页面并携带成功信息
                response.sendRedirect("admin_main.jsp?content=roomManage&success=1");
                return;
            } else {
                errorMsg = "添加失败，请重试";
            }
        } catch (ClassNotFoundException e) {
            errorMsg = "数据库驱动加载失败：" + e.getMessage();
            e.printStackTrace();
        } catch (SQLException e) {
            errorMsg = "数据库操作异常：" + e.getMessage();
            e.printStackTrace();
        } finally {
            // 关闭资源
            try {
                if (pstmt != null) pstmt.close();
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
}
// 从请求参数获取之前的表单值（用于回显，仅保留现有字段）
String preRoomName = request.getParameter("roomName") != null ? request.getParameter("roomName").trim() : "";
String preCapacity = request.getParameter("capacity") != null ? request.getParameter("capacity").trim() : "";
String preLocation = request.getParameter("location") != null ? request.getParameter("location").trim() : "";
String[] preEquipment = request.getParameterValues("equipment");
String preStatus = request.getParameter("status") != null ? request.getParameter("status").trim() : "可用";
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>添加会议室 - 管理员后台</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://cdn.jsdelivr.net/npm/font-awesome@4.7.0/css/font-awesome.min.css" rel="stylesheet">
    <script>
        tailwind.config = {
            theme: {
                extend: {
                    colors: {
                        primary: '#165DFF',
                        secondary: '#36CFC9',
                        danger: '#F53F3F',
                        success: '#00B42A'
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
            .form-input { @apply w-full px-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary/50 focus:border-primary transition-all; }
            .form-label { @apply block text-gray-700 mb-2 text-sm font-medium; }
            .btn-primary { @apply bg-primary text-white px-6 py-2 rounded-lg hover:bg-primary/90 transition-colors flex items-center gap-2; }
            .btn-default { @apply border border-gray-300 px-6 py-2 rounded-lg hover:bg-gray-50 transition-colors flex items-center gap-2; }
            .alert-box { @apply px-4 py-3 rounded-lg flex items-center mb-6 text-sm; }
        }
    </style>
</head>
<body class="bg-gray-50 h-screen flex overflow-hidden">
    <!-- 侧边栏（与admin_main.jsp保持一致） -->
    <aside class="bg-white w-64 shadow-md flex-shrink-0 hidden md:block">
        <div class="p-6 border-b">
            <h1 class="text-xl font-bold text-primary flex items-center">
                <i class="fa fa-building-o mr-2"></i>会议室管理系统
            </h1>
            <p class="text-xs text-gray-500 mt-1">管理员后台</p>
        </div>
        <div class="p-4">
            <div class="mb-6">
                <p class="text-xs uppercase text-gray-400 font-semibold mb-2 px-4">主导航</p>
                <!-- 系统首页 -->
                <div>
                    <a href="admin_main.jsp?content=home" class="sidebar-item">
                        <i class="fa fa-home w-5 text-center"></i> <span>系统首页</span>
                    </a>
                </div>
                <!-- 数据统计 -->
                <div>
                    <a href="admin_main.jsp?content=statistics" class="sidebar-item">
                        <i class="fa fa-bar-chart w-5 text-center"></i> <span>数据统计</span>
                    </a>
                </div>
                <!-- 信息管理（带子菜单） -->
                <div>
                    <div id="infoManage" class="sidebar-item cursor-pointer active">
                        <i class="fa fa-cogs w-5 text-center"></i> <span>信息管理</span> <i
                            class="fa fa-chevron-down ml-auto text-xs transition-transform duration-300 rotate-180"
                            id="infoManageIcon"></i>
                    </div>
                    <div id="infoManageSubmenu" class="mt-1">
                        <a href="admin_main.jsp?content=roomCategory" class="submenu-item">会议室分类</a>
                        <a href="admin_main.jsp?content=roomManage" class="submenu-item active">会议室管理</a>
                        <a href="admin_main.jsp?content=reservationManage" class="submenu-item">预约审核</a>
                        <a href="admin_main.jsp?content=meetingManage" class="submenu-item">会议管理</a>
                        <a href="adminFeedbackManage.jsp" class="submenu-item">反馈管理</a>
                    </div>
                </div>
                <!-- 系统管理（带子菜单） -->
                <div>
                    <div id="systemManage" class="sidebar-item cursor-pointer">
                        <i class="fa fa-cog w-5 text-center"></i> <span>系统管理</span> <i
                            class="fa fa-chevron-down ml-auto text-xs transition-transform duration-300"
                            id="systemManageIcon"></i>
                    </div>
                    <div id="systemManageSubmenu" class="hidden mt-1">
                        <a href="admin_main.jsp?content=departmentManage" class="submenu-item">部门管理</a>
                        <a href="adminNoticeManage.jsp" class="submenu-item">公告管理</a>
                        <a href="adminUserManage.jsp" class="submenu-item">用户管理</a>
                    </div>
                </div>
                <!-- 用户信息（带子菜单） -->
                <div>
                    <div id="userManage" class="sidebar-item cursor-pointer">
                        <i class="fa fa-users w-5 text-center"></i> <span>用户信息</span> <i
                            class="fa fa-chevron-down ml-auto text-xs transition-transform duration-300"
                            id="userManageIcon"></i>
                    </div>
                    <div id="userManageSubmenu" class="hidden mt-1">
                        <a href="admin_main.jsp?content=adminInfo" class="submenu-item">管理员信息</a>
                        <a href="admin_main.jsp?content=userInfo" class="submenu-item">普通用户信息</a>
                    </div>
                </div>
            </div>
        </div>
    </aside>
    <!-- 主内容区 -->
    <div class="flex-1 flex flex-col overflow-hidden">
        <!-- 顶部导航（与admin_main.jsp保持一致） -->
        <header class="bg-white shadow-sm py-4 px-6 flex justify-between items-center">
            <button class="md:hidden text-gray-600" id="menuToggle">
                <i class="fa fa-bars text-xl"></i>
            </button>
            <div class="flex items-center gap-4">
                <div class="relative">
                    <button class="flex items-center gap-2 text-gray-700 hover:text-primary transition-colors">
                        <img src="https://picsum.photos/id/1010/40/40" alt="管理员头像"
                            class="w-8 h-8 rounded-full object-cover border-2 border-primary/20">
                        <span class="hidden sm:inline font-medium"><%=session.getAttribute("username")%></span>
                        <i class="fa fa-chevron-down text-xs"></i>
                    </button>
                </div>
                <a href="login.jsp" class="text-gray-600 hover:text-danger transition-colors">
                    <i class="fa fa-sign-out"></i>
                </a>
            </div>
        </header>
        <!-- 页面内容 -->
        <main class="main-content bg-gray-50">
            <div class="bg-white rounded-xl shadow-sm p-6">
                <!-- 页面标题 -->
                <div class="flex justify-between items-center mb-6">
                    <h2 class="text-xl font-bold text-gray-800 flex items-center">
                        <i class="fa fa-plus-circle text-primary mr-2"></i>添加会议室
                    </h2>
                    <a href="admin_main.jsp?content=roomManage" class="text-gray-600 hover:text-primary transition-colors">
                        <i class="fa fa-arrow-left mr-1"></i>返回列表
                    </a>
                </div>
                <!-- 提示框 -->
                <% if (!errorMsg.isEmpty()) { %>
                <div class="alert-box bg-danger/5 border border-danger/20 text-danger">
                    <i class="fa fa-exclamation-circle mr-2"></i>
                    <span><%=errorMsg%></span>
                </div>
                <% } %>
                <!-- 表单内容（移除分类和描述字段） -->
                <form action="admin_add_room.jsp" method="post" accept-charset="UTF-8" class="max-w-2xl mx-auto">
                    <!-- 基础信息行1（仅保留名称和容量） -->
                    <div class="grid grid-cols-1 md:grid-cols-2 gap-6 mb-6">
                        <div>
                            <label class="form-label" for="roomName">
                                会议室名称 <span class="text-danger">*</span>
                            </label>
                            <input type="text" id="roomName" name="roomName" class="form-input" 
                                   required placeholder="请输入会议室名称（如：3楼大会议室）"
                                   value="<%=preRoomName%>">
                        </div>
                        <div>
                            <label class="form-label" for="capacity">
                                容纳人数 <span class="text-danger">*</span>
                            </label>
                            <input type="number" id="capacity" name="capacity" class="form-input" 
                                   required min="1" placeholder="请输入最大容纳人数"
                                   value="<%=preCapacity%>">
                        </div>
                    </div>
                    <!-- 所在位置 -->
                    <div class="mb-6">
                        <label class="form-label" for="location">
                            所在位置 <span class="text-danger">*</span>
                        </label>
                        <input type="text" id="location" name="location" class="form-input" 
                               required placeholder="请输入详细位置（如：3楼302室）"
                               value="<%=preLocation%>">
                    </div>
                    <!-- 设备配置 -->
                    <div class="mb-6">
                        <label class="form-label">配备设备</label>
                        <div class="flex flex-wrap gap-4 mt-2">
                            <label class="flex items-center gap-2 cursor-pointer">
                                <input type="checkbox" name="equipment" value="投影仪" class="rounded text-primary focus:ring-primary"
                                       <%=preEquipment != null && java.util.Arrays.asList(preEquipment).contains("投影仪") ? "checked" : ""%>>
                                <span>投影仪</span>
                            </label>
                            <label class="flex items-center gap-2 cursor-pointer">
                                <input type="checkbox" name="equipment" value="音响设备" class="rounded text-primary focus:ring-primary"
                                       <%=preEquipment != null && java.util.Arrays.asList(preEquipment).contains("音响设备") ? "checked" : ""%>>
                                <span>音响设备</span>
                            </label>
                            <label class="flex items-center gap-2 cursor-pointer">
                                <input type="checkbox" name="equipment" value="白板" class="rounded text-primary focus:ring-primary"
                                       <%=preEquipment != null && java.util.Arrays.asList(preEquipment).contains("白板") ? "checked" : ""%>>
                                <span>白板</span>
                            </label>
                            <label class="flex items-center gap-2 cursor-pointer">
                                <input type="checkbox" name="equipment" value="视频会议设备" class="rounded text-primary focus:ring-primary"
                                       <%=preEquipment != null && java.util.Arrays.asList(preEquipment).contains("视频会议设备") ? "checked" : ""%>>
                                <span>视频会议设备</span>
                            </label>
                            <label class="flex items-center gap-2 cursor-pointer">
                                <input type="checkbox" name="equipment" value="茶水服务" class="rounded text-primary focus:ring-primary"
                                       <%=preEquipment != null && java.util.Arrays.asList(preEquipment).contains("茶水服务") ? "checked" : ""%>>
                                <span>茶水服务</span>
                            </label>
                            <label class="flex items-center gap-2 cursor-pointer">
                                <input type="checkbox" name="equipment" value="空调" class="rounded text-primary focus:ring-primary"
                                       <%=preEquipment != null && java.util.Arrays.asList(preEquipment).contains("空调") ? "checked" : ""%>>
                                <span>空调</span>
                            </label>
                        </div>
                    </div>
                    <!-- 启用状态 -->
                    <div class="mb-8">
                        <label class="form-label">启用状态 <span class="text-danger">*</span></label>
                        <div class="flex gap-6 mt-2">
                            <label class="flex items-center gap-2 cursor-pointer">
                                <input type="radio" name="status" value="可用" class="text-primary focus:ring-primary"
                                       <%="可用".equals(preStatus) ? "checked" : ""%>>
                                <span>可用</span>
                            </label>
                            <label class="flex items-center gap-2 cursor-pointer">
                                <input type="radio" name="status" value="维护中" class="text-primary focus:ring-primary"
                                       <%="维护中".equals(preStatus) ? "checked" : ""%>>
                                <span>维护中</span>
                            </label>
                        </div>
                    </div>
                    <!-- 操作按钮 -->
                    <div class="flex justify-center gap-4">
                        <button type="submit" class="btn-primary">
                            <i class="fa fa-save"></i> 确认添加
                        </button>
                        <button type="reset" class="btn-default text-gray-700">
                            <i class="fa fa-refresh"></i> 重置表单
                        </button>
                        <a href="admin_main.jsp?content=roomManage" class="btn-default text-gray-700">
                            <i class="fa fa-times"></i> 取消
                        </a>
                    </div>
                </form>
            </div>
        </main>
    </div>
    <!-- 脚本 -->
    <script>
        // 子菜单展开/折叠逻辑
        function setupSubmenu(toggleId, submenuId, iconId) {
            const toggle = document.getElementById(toggleId);
            const submenu = document.getElementById(submenuId);
            const icon = document.getElementById(iconId);
            
            toggle.addEventListener('click', () => {
                submenu.classList.toggle('hidden');
                icon.classList.toggle('rotate-180');
            });
        }
        
        setupSubmenu('infoManage', 'infoManageSubmenu', 'infoManageIcon');
        setupSubmenu('systemManage', 'systemManageSubmenu', 'systemManageIcon');
        setupSubmenu('userManage', 'userManageSubmenu', 'userManageIcon');
        
        // 移动端侧边栏切换
        const menuToggle = document.getElementById('menuToggle');
        const sidebar = document.querySelector('aside');
        
        menuToggle.addEventListener('click', () => {
            sidebar.classList.toggle('hidden');
            sidebar.classList.toggle('absolute');
            sidebar.classList.toggle('z-50');
            sidebar.classList.toggle('h-full');
        });
        // 页面加载完成后默认展开信息管理子菜单
        document.addEventListener('DOMContentLoaded', function() {
            const infoSubmenu = document.getElementById('infoManageSubmenu');
            if (infoSubmenu) {
                infoSubmenu.classList.remove('hidden');
            }
        });
    </script>
</body>
</html>