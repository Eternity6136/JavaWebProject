<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.sql.*"%>
<%@ page import="java.util.ArrayList"%>
<%@ page import="java.util.List"%>
<%@ page import="java.util.Calendar"%>
<%-- 添加缓存控制 --%>
<%
response.setHeader("Cache-Control", "public, max-age=30"); // 缓存30秒
response.setHeader("Pragma", "cache");
// 验证登录状态（仅管理员可访问）
if (session.getAttribute("username") == null || !"admin".equals(session.getAttribute("role"))) {
	response.sendRedirect("login.jsp");
	return;
}
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>会议室预定管理系统 - 管理员</title>
<%-- 首页时才加载echarts --%>
<% 
String content = request.getParameter("content");
if (content == null || "home".equals(content) || "statistics".equals(content)) { 
%>
<script src="https://cdn.bootcdn.net/ajax/libs/echarts/5.4.3/echarts.min.js"></script>
<% } %>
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
        .chart-container { @apply w-full h-80 rounded-lg bg-gray-50 p-4; }
    }
</style>
</head>
<body class="bg-gray-50 h-screen flex overflow-hidden">
	<!-- 侧边栏 -->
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
					<a href="admin_main.jsp?content=home" class="sidebar-item active">
						<i class="fa fa-home w-5 text-center"></i> <span>系统首页</span>
					</a>
				</div>
				<!-- 数据统计（内嵌式跳转） -->
				<div>
					<a href="admin_main.jsp?content=statistics" class="sidebar-item"> <i
						class="fa fa-bar-chart w-5 text-center"></i> <span>数据统计</span>
					</a>
				</div>
				<!-- 信息管理（带子菜单，已删除会议管理） -->
				<div>
					<div id="infoManage" class="sidebar-item cursor-pointer" data-submenu="infoManageSubmenu">
						<i class="fa fa-cogs w-5 text-center"></i> <span>信息管理</span> <i
							class="fa fa-chevron-down ml-auto text-xs transition-transform duration-300"
							id="infoManageIcon"></i>
					</div>
					<div id="infoManageSubmenu" class="hidden mt-1" data-parent="infoManage">
						<a href="admin_main.jsp?content=roomManage" class="submenu-item" data-content="roomManage">会议室管理</a> 
						<a href="admin_main.jsp?content=reservationManage" class="submenu-item" data-content="reservationManage">预约审核</a> 
						<a href="admin_main.jsp?content=feedbackManage" class="submenu-item" data-content="feedbackManage">反馈管理</a>
					</div>
				</div>
				<!-- 系统管理（带子菜单） -->
				<div>
					<div id="systemManage" class="sidebar-item cursor-pointer" data-submenu="systemManageSubmenu">
						<i class="fa fa-cog w-5 text-center"></i> <span>系统管理</span> <i
							class="fa fa-chevron-down ml-auto text-xs transition-transform duration-300"
							id="systemManageIcon"></i>
					</div>
					<div id="systemManageSubmenu" class="hidden mt-1" data-parent="systemManage">
						<a href="admin_main.jsp?content=departmentManage" class="submenu-item" data-content="departmentManage">部门管理</a> 
						<a href="admin_main.jsp?content=noticeManage" class="submenu-item" data-content="noticeManage">公告管理</a> 
						<a href="admin_main.jsp?content=userManage" class="submenu-item" data-content="userManage">用户管理</a>
					</div>
				</div>
				<!-- 用户信息（带子菜单，保留管理员/普通用户信息） -->
				<div>
					<div id="userManage" class="sidebar-item cursor-pointer" data-submenu="userManageSubmenu">
						<i class="fa fa-users w-5 text-center"></i> <span>用户信息</span> <i
							class="fa fa-chevron-down ml-auto text-xs transition-transform duration-300"
							id="userManageIcon"></i>
					</div>
					<div id="userManageSubmenu" class="hidden mt-1" data-parent="userManage">
						<a href="admin_main.jsp?content=adminInfo" class="submenu-item" data-content="adminInfo">管理员信息</a>
						<a href="admin_main.jsp?content=userInfo" class="submenu-item" data-content="userInfo">普通用户信息</a>
					</div>
				</div>
			</div>
		</div>
	</aside>
	<!-- 主内容区 -->
	<div class="flex-1 flex flex-col overflow-hidden">
		<!-- 顶部导航 -->
		<header
			class="bg-white shadow-sm py-4 px-6 flex justify-between items-center">
			<button class="md:hidden text-gray-600" id="menuToggle">
				<i class="fa fa-bars text-xl"></i>
			</button>
			<div class="flex items-center gap-4">
				<div class="relative">
					<button
						class="flex items-center gap-2 text-gray-700 hover:text-primary transition-colors">
						<img src="https://picsum.photos/id/1010/40/40" alt="管理员头像"
							class="w-8 h-8 rounded-full object-cover border-2 border-primary/20">
						<span class="hidden sm:inline font-medium"><%=session.getAttribute("username")%></span>
						<i class="fa fa-chevron-down text-xs"></i>
					</button>
				</div>
				<!-- 退出登录 -->
				<a href="login.jsp"
					class="text-gray-600 hover:text-red-500 transition-colors"> <i
					class="fa fa-sign-out"></i>
				</a>
			</div>
		</header>
		<!-- 页面内容 -->
		<main class="main-content bg-gray-50">
			<%
			// 首页
			if (content == null || "home".equals(content)) {
				// 数据库连接配置
				String dbUrl = "jdbc:mysql://localhost:3306/meeting_room_db?useSSL=false&serverTimezone=UTC";
				String dbUser = "root";
				String dbPwd = "123456";
				// 初始化数据变量
				int todayReservation = 0;
				int totalUser = 0;
				int pendingFeedback = 0;
				List<String> recentDates = new ArrayList<>();
				List<Integer> recentNums = new ArrayList<>();
				int yesterdayReservation = 0;
				// 声明数据库资源
				Connection conn = null;
				PreparedStatement pstmt = null;
				ResultSet rs = null;
				// 日期格式化
				java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("yyyy-MM-dd");
				
				try {
					Class.forName("com.mysql.cj.jdbc.Driver");
					conn = DriverManager.getConnection(dbUrl, dbUser, dbPwd);
					
					// 优化：合并多个查询为1个查询
					String combinedSql = 
						"SELECT " +
						"(SELECT COUNT(*) FROM reservation WHERE DATE(create_time) = CURDATE() AND status IN ('pending', 'approved')) as today_res, " +
						"(SELECT COUNT(*) FROM reservation WHERE DATE(create_time) = DATE_SUB(CURDATE(), INTERVAL 1 DAY) AND status IN ('pending', 'approved')) as yesterday_res, " +
						"(SELECT COUNT(*) FROM user) as total_users, " +
						"(SELECT COUNT(*) FROM feedback WHERE status = 'pending') as pending_feed";
					
					pstmt = conn.prepareStatement(combinedSql);
					rs = pstmt.executeQuery();
					if (rs.next()) {
						todayReservation = rs.getInt("today_res");
						yesterdayReservation = rs.getInt("yesterday_res");
						totalUser = rs.getInt("total_users");
						pendingFeedback = rs.getInt("pending_feed");
					}
					rs.close();
					pstmt.close();
					
					// 近7天预约数据
					Calendar cal = Calendar.getInstance();
					List<String> all7Dates = new ArrayList<>();
					for (int i = 6; i >= 0; i--) {
						cal.setTime(new java.util.Date());
						cal.add(Calendar.DATE, -i);
						all7Dates.add(sdf.format(cal.getTime()));
					}
					
					String recentResSql = "SELECT DATE(create_time) AS date, COUNT(*) AS num " +
						"FROM reservation " +
						"WHERE create_time >= DATE_SUB(CURDATE(), INTERVAL 6 DAY) " +
						"AND status IN ('pending', 'approved') " +
						"GROUP BY DATE(create_time) " +
						"ORDER BY date";
					
					pstmt = conn.prepareStatement(recentResSql);
					rs = pstmt.executeQuery();
					java.util.HashMap<String, Integer> dateNumMap = new java.util.HashMap<>();
					while (rs.next()) {
						String dbDate = sdf.format(rs.getDate("date"));
						dateNumMap.put(dbDate, rs.getInt("num"));
					}
					
					// 填充近7天数据
					for (String date : all7Dates) {
						recentDates.add(date);
						recentNums.add(dateNumMap.getOrDefault(date, 0));
					}
					
				} catch (Exception e) {
					e.printStackTrace();
					// 异常处理
					Calendar cal = Calendar.getInstance();
					for (int i = 6; i >= 0; i--) {
						cal.setTime(new java.util.Date());
						cal.add(Calendar.DATE, -i);
						recentDates.add(sdf.format(cal.getTime()));
						recentNums.add(0);
					}
				} finally {
					// 关闭资源
					if (rs != null) try { rs.close(); } catch (SQLException e) {}
					if (pstmt != null) try { pstmt.close(); } catch (SQLException e) {}
					if (conn != null) try { conn.close(); } catch (SQLException e) {}
				}
				
				// 计算增长值
				int reservationGrowth = todayReservation - yesterdayReservation;
				int userGrowth = 0; // 简化：不再计算季度增长
				
				// 拼接ECharts JSON
				String dateJson = "[";
				for (int i = 0; i < recentDates.size(); i++) {
					dateJson += "\"" + recentDates.get(i) + "\"";
					if (i != recentDates.size() - 1)
						dateJson += ",";
				}
				dateJson += "]";
				String numJson = "[";
				for (int i = 0; i < recentNums.size(); i++) {
					numJson += recentNums.get(i);
					if (i != recentNums.size() - 1)
						numJson += ",";
				}
				numJson += "]";
			%>
			<!-- 控制台标题 -->
			<div class="bg-white rounded-xl shadow-sm p-6 mb-6">
				<h2 class="text-xl font-bold text-gray-800 mb-4">管理员控制台</h2>
				<p class="text-gray-600">欢迎使用会议室预定管理系统管理员后台，您可以管理系统中的所有资源和用户。</p>
			</div>
			<!-- 数据卡片区域 -->
			<div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-6">
				<!-- 今日预约数卡片 -->
				<div class="bg-white rounded-xl shadow-sm p-6">
					<div class="flex justify-between items-start">
						<div>
							<p class="text-gray-500 text-sm">今日预约数</p>
							<h3 class="text-2xl font-bold mt-1"><%=todayReservation%></h3>
						</div>
						<div class="w-10 h-10 rounded-full bg-secondary/10 flex items-center justify-center text-secondary">
							<i class="fa fa-calendar"></i>
						</div>
					</div>
					<div class="mt-4 text-xs flex items-center">
						<%
						if (reservationGrowth > 0) {
						%>
						<i class="fa fa-arrow-up mr-1 text-green-600"></i> <span class="text-green-600">较昨日增长 <%=reservationGrowth%> 个</span>
						<%
						} else if (reservationGrowth < 0) {
						%>
						<i class="fa fa-arrow-down mr-1 text-red-600"></i> <span class="text-red-600">较昨日下降 <%=-reservationGrowth%> 个</span>
						<%
						} else {
						%>
						<i class="fa fa-minus mr-1 text-gray-500"></i> <span class="text-gray-500">较昨日持平</span>
						<%
						}
						%>
					</div>
				</div>
				<!-- 总用户数卡片 -->
				<div class="bg-white rounded-xl shadow-sm p-6">
					<div class="flex justify-between items-start">
						<div>
							<p class="text-gray-500 text-sm">总用户数</p>
							<h3 class="text-2xl font-bold mt-1"><%=totalUser%></h3>
						</div>
						<div class="w-10 h-10 rounded-full bg-green-100 flex items-center justify-center text-green-600">
							<i class="fa fa-users"></i>
						</div>
					</div>
					<div class="mt-4 text-xs flex items-center">
						<i class="fa fa-user-plus mr-1 text-gray-500"></i> <span class="text-gray-500">系统注册用户总数</span>
					</div>
				</div>
				<!-- 待处理反馈卡片 -->
				<div class="bg-white rounded-xl shadow-sm p-6">
					<div class="flex justify-between items-start">
						<div>
							<p class="text-gray-500 text-sm">待处理反馈</p>
							<h3 class="text-2xl font-bold mt-1"><%=pendingFeedback%></h3>
						</div>
						<div class="w-10 h-10 rounded-full bg-yellow-100 flex items-center justify-center text-yellow-600">
							<i class="fa fa-comments"></i>
						</div>
					</div>
					<div class="mt-4 text-xs flex items-center">
						<i class="fa fa-clock-o mr-1 text-gray-500"></i> <span class="text-gray-500">当前待处理反馈总数</span>
					</div>
				</div>
			</div>
			<!-- 图表与快速操作区域 -->
			<div class="grid grid-cols-1 lg:grid-cols-3 gap-6">
				<!-- 近期预约统计图表 -->
				<div class="bg-white rounded-xl shadow-sm p-6 lg:col-span-2">
					<h3 class="font-semibold text-gray-800 mb-4">近期预约统计</h3>
					<div class="chart-container">
						<div id="reservationChart"></div>
					</div>
					<script type="text/javascript">
						// 确保DOM加载完成后初始化图表
						window.onload = function() {
							const dpr = window.devicePixelRatio || 1;
							var chartDom = document.getElementById('reservationChart');
							if (!chartDom) return;
							
							chartDom.style.width = '100%';
							chartDom.style.height = '100%';
							chartDom.style.minHeight = '300px';
							
							var myChart = echarts.init(chartDom);
							var option = {
								tooltip: {
									trigger: 'axis',
									axisPointer: { type: 'shadow' },
									textStyle: { fontSize: 14 * dpr },
									formatter: '{b}<br/>有效预约量：{c} 次'
								},
								grid: {
									left: '5%',
									right: '5%',
									bottom: '15%',
									top: '10%',
									containLabel: true
								},
								xAxis: {
									type: 'category',
									data: <%=dateJson%>,
									axisLabel: {
										fontSize: 12 * dpr,
										interval: 0,
										rotate: 45,
										antiAlias: true,
										margin: 10
									},
									axisLine: { lineStyle: { width: 1.5 * dpr, color: '#ccc' } },
									splitLine: { show: false }
								},
								yAxis: {
								    type: 'value',
								    min: 0,
								    axisLabel: {
								        formatter: '{value} 次',
								        fontSize: 12 * dpr,
								        antiAlias: true
								    },
								    axisLine: { lineStyle: { width: 1.5 * dpr, color: '#ccc' } },
								    splitLine: { lineStyle: { width: 1 * dpr, color: '#f0f0f0' } },
								    interval: 1, 
								    precision: 0  
								},
								series: [{
									name: '有效预约量',
									type: 'line',
									data: <%=numJson%>,
									itemStyle: { color: '#165DFF', borderWidth: 2 * dpr },
									lineStyle: { width: 3 * dpr, shadowBlur: 4 * dpr, shadowColor: 'rgba(22, 93, 255, 0.2)' },
									symbol: 'circle',
									symbolSize: 8 * dpr,
									markPoint: {
										data: [{ type: 'max', name: '最大值' }, { type: 'min', name: '最小值' }],
										symbolSize: 30 * dpr,
										label: { fontSize: 12 * dpr, color: '#fff', backgroundColor: '#165DFF' }
									},
									emphasis: {
										focus: 'series',
										itemStyle: { shadowBlur: 8 * dpr, shadowColor: 'rgba(22, 93, 255, 0.4)' }
									},
									connectNulls: true
								}],
								legend: {
									show: true,
									left: 'center',
									bottom: 0,
									textStyle: { fontSize: 13 * dpr },
									padding: [0, 0, 10, 0]
								},
								backgroundColor: '#fff'
							};
							myChart.setOption(option);
							window.addEventListener('resize', function() {
								myChart.resize();
							});
						};
					</script>
				</div>
				<!-- 快速操作（优化链接） -->
				<div class="bg-white rounded-xl shadow-sm p-6 lg:col-span-1">
					<h3 class="font-semibold text-gray-800 mb-4">快速操作</h3>
					<div class="space-y-3">
						<a href="admin_main.jsp?content=roomManage"
							class="flex items-center gap-3 p-3 border border-gray-100 rounded-lg hover:border-primary/30 hover:bg-primary/5 transition-colors">
							<i class="fa fa-building-o text-primary"></i> <span>会议室管理</span>
						</a> 
						<a href="admin_main.jsp?content=userManage"
							class="flex items-center gap-3 p-3 border border-gray-100 rounded-lg hover:border-primary/30 hover:bg-primary/5 transition-colors">
							<i class="fa fa-user-plus text-primary"></i> <span>用户管理</span>
						</a> 
						<a href="adminNoticeManage.jsp"
							class="flex items-center gap-3 p-3 border border-gray-100 rounded-lg hover:border-primary/30 hover:bg-primary/5 transition-colors">
							<i class="fa fa-bullhorn text-primary"></i> <span>公告管理</span>
						</a> 
						<a href="admin_main.jsp?content=systemSetting"
							class="flex items-center gap-3 p-3 border border-gray-100 rounded-lg hover:border-primary/30 hover:bg-primary/5 transition-colors">
							<i class="fa fa-cog text-primary"></i> <span>系统设置</span>
						</a>
					</div>
				</div>
			</div>
			<%
			// 以下所有页面分发逻辑
			} else if ("statistics".equals(content)) {
			%>
			<jsp:include page="admin_statistics.jsp" />
			<%
			} else if ("roomManage".equals(content)) {
			%>
			<jsp:include page="admin_room_manage.jsp" />
			<%
			} else if ("reservationManage".equals(content)) {
			%>
			<jsp:include page="admin_reservation_manage.jsp" />
			<%
			} else if ("feedbackManage".equals(content)) {
			%>
			<jsp:include page="adminFeedbackManage.jsp" />
			<%
			} else if ("feedbackDetail".equals(content)) {
			%>
			<jsp:include page="adminFeedbackDetail.jsp" />
			<%
			} else if ("departmentManage".equals(content)) {
			%>
			<jsp:include page="admin_department_manage.jsp" />
			<%
			} else if ("noticeManage".equals(content)) {
			%>
			<jsp:include page="adminNoticeManage.jsp" />
			<%
			} else if ("userManage".equals(content)) {
			%>
			<jsp:include page="adminUserManage.jsp" />
			<%
			} else if ("adminInfo".equals(content)) {
			%>
			<jsp:include page="admin_admin_info.jsp" />
			<%
			} else if ("userInfo".equals(content)) {
			%>
			<jsp:include page="admin_user_info.jsp" />
			<%
			} else if ("addRoom".equals(content)) {
			%>
			<jsp:include page="admin_room_manage.jsp?action=add" />
			<%
			} else if ("addUser".equals(content)) {
			%>
			<jsp:include page="adminAddUser.jsp" />
			<%
			} else if ("addNotice".equals(content)) {
			%>
			<jsp:include page="addNotice.jsp" />
			<%
			} else if ("systemSetting".equals(content)) {
			%>
			<jsp:include page="admin_system_setting.jsp" />
			<%
			}
			%>
		</main>
	</div>
	<!-- 侧边栏脚本 -->
	<script>
        // 1. 初始化父菜单与子菜单的关联
        document.querySelectorAll('.sidebar-item[data-submenu]').forEach(parentMenu => {
            parentMenu.addEventListener('click', () => {
                const submenuId = parentMenu.getAttribute('data-submenu');
                const submenu = document.getElementById(submenuId);
                const icon = parentMenu.querySelector('.fa-chevron-down');
                
                if (submenu && icon) {
                    submenu.classList.toggle('hidden');
                    icon.classList.toggle('rotate-180');
                }
            });
        });
        
        // 2. 子项点击阻止冒泡
        document.querySelectorAll('.submenu-item').forEach(subItem => {
            subItem.addEventListener('click', (e) => {
                e.stopPropagation();
            });
        });
        
        // 3. 移动端侧边栏切换
        const menuToggle = document.getElementById('menuToggle');
        const sidebar = document.querySelector('aside');
        if (menuToggle && sidebar) {
            menuToggle.addEventListener('click', () => {
                sidebar.classList.toggle('hidden');
                sidebar.classList.toggle('absolute');
                sidebar.classList.toggle('z-50');
                sidebar.classList.toggle('h-full');
            });
        }
        
        // 4. 页面加载时精准高亮当前菜单并保持展开状态
        document.addEventListener('DOMContentLoaded', function() {
            const urlParams = new URLSearchParams(window.location.search);
            const currentContent = urlParams.get('content') || 'home';
            
            document.querySelectorAll('.sidebar-item, .submenu-item').forEach(item => {
                item.classList.remove('active');
            });
            
            if (currentContent === 'home' || currentContent === 'statistics') {
                const targetNav = document.querySelector(`.sidebar-item[href*="content=${currentContent}"]`);
                if (targetNav) {
                    targetNav.classList.add('active');
                }
                return;
            }
            
            let targetSubItem;
            if (currentContent === 'feedbackDetail') {
                targetSubItem = document.querySelector(`.submenu-item[data-content="feedbackManage"]`);
            } else {
                targetSubItem = document.querySelector(`.submenu-item[data-content="${currentContent}"]`);
            }
            
            if (targetSubItem) {
                targetSubItem.classList.add('active');
                const parentSubmenu = targetSubItem.parentNode;
                const parentMenuId = parentSubmenu.getAttribute('data-parent');
                const parentMenu = document.getElementById(parentMenuId);
                
                if (parentSubmenu && parentMenu) {
                    parentSubmenu.classList.remove('hidden');
                    const arrowIcon = parentMenu.querySelector('.fa-chevron-down');
                    if (arrowIcon) {
                        arrowIcon.classList.add('rotate-180');
                    }
                }
            }
        });
    </script>
</body>
</html>