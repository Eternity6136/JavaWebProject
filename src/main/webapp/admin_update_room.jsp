<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*"%>
<%@ page import="java.util.*"%>
<%@ page import="java.text.SimpleDateFormat"%>
<%@ page import="java.util.Date"%>
<%
// 1. 管理员权限拦截
if (session.getAttribute("username") == null || !"admin".equals(session.getAttribute("role"))) {
    response.sendRedirect("login.jsp");
    return;
}

// 2. 数据库配置（请替换为实际信息）
String dbUrl = "jdbc:mysql://localhost:3306/meeting_room_db?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
String dbUser = "root";
String dbPwd = "123456";

// 3. 初始化统计数据
int totalRoom = 0, totalReservation = 0, totalFeedback = 0;
List<String> reservationDates = new ArrayList<>();
List<Integer> reservationNums = new ArrayList<>();
List<String> feedbackDates = new ArrayList<>();
List<Integer> feedbackNums = new ArrayList<>();
List<String> roomLabels = Arrays.asList("≤10人", "11-30人", "31-50人", "≥100人");
List<Integer> roomCounts = new ArrayList<>(Arrays.asList(0, 0, 0, 0));

// 4. 数据库操作对象
Connection conn = null;
PreparedStatement pstmt = null;
ResultSet rs = null;
SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
Calendar cal = Calendar.getInstance();

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    conn = DriverManager.getConnection(dbUrl, dbUser, dbPwd);

    // 4.1 统计核心数据
    // 会议室总数
    pstmt = conn.prepareStatement("SELECT COUNT(*) FROM meeting_room");
    rs = pstmt.executeQuery();
    if (rs.next()) totalRoom = rs.getInt(1);
    rs.close(); pstmt.close();

    // 有效预约总数
    pstmt = conn.prepareStatement("SELECT COUNT(*) FROM reservation WHERE status IN ('pending', 'approved')");
    rs = pstmt.executeQuery();
    if (rs.next()) totalReservation = rs.getInt(1);
    rs.close(); pstmt.close();

    // 反馈总数
    pstmt = conn.prepareStatement("SELECT COUNT(*) FROM feedback");
    rs = pstmt.executeQuery();
    if (rs.next()) totalFeedback = rs.getInt(1);
    rs.close(); pstmt.close();

    // 4.2 近14天唯一日期列表（去重+连续）
    Set<String> uniqueDates = new LinkedHashSet<>();
    for (int i = 13; i >= 0; i--) {
        cal.setTime(new Date());
        cal.add(Calendar.DATE, -i);
        uniqueDates.add(sdf.format(cal.getTime()));
    }
    List<String> last14Days = new ArrayList<>(uniqueDates);

    // 4.3 近14天预约趋势
    Map<String, Integer> reservationMap = new HashMap<>();
    pstmt = conn.prepareStatement("SELECT DATE_FORMAT(create_time, '%Y-%m-%d') AS date, COUNT(*) AS num FROM reservation WHERE status IN ('pending', 'approved') GROUP BY date ORDER BY date DESC");
    rs = pstmt.executeQuery();
    while (rs.next()) reservationMap.put(rs.getString("date"), rs.getInt("num"));
    rs.close(); pstmt.close();
    for (String date : last14Days) {
        reservationDates.add(date);
        reservationNums.add(reservationMap.getOrDefault(date, 0));
    }

    // 4.4 近14天反馈趋势
    Map<String, Integer> feedbackMap = new HashMap<>();
    pstmt = conn.prepareStatement("SELECT DATE_FORMAT(create_time, '%Y-%m-%d') AS date, COUNT(*) AS num FROM feedback GROUP BY date ORDER BY date DESC");
    rs = pstmt.executeQuery();
    while (rs.next()) feedbackMap.put(rs.getString("date"), rs.getInt("num"));
    rs.close(); pstmt.close();
    for (String date : last14Days) {
        feedbackDates.add(date);
        feedbackNums.add(feedbackMap.getOrDefault(date, 0));
    }

    // 4.5 会议室容量分类统计
    pstmt = conn.prepareStatement("SELECT COUNT(*) FROM meeting_room WHERE capacity <= 10");
    rs = pstmt.executeQuery();
    if (rs.next()) roomCounts.set(0, rs.getInt(1));
    rs.close(); pstmt.close();

    pstmt = conn.prepareStatement("SELECT COUNT(*) FROM meeting_room WHERE capacity BETWEEN 11 AND 30");
    rs = pstmt.executeQuery();
    if (rs.next()) roomCounts.set(1, rs.getInt(1));
    rs.close(); pstmt.close();

    pstmt = conn.prepareStatement("SELECT COUNT(*) FROM meeting_room WHERE capacity BETWEEN 31 AND 50");
    rs = pstmt.executeQuery();
    if (rs.next()) roomCounts.set(2, rs.getInt(1));
    rs.close(); pstmt.close();

    pstmt = conn.prepareStatement("SELECT COUNT(*) FROM meeting_room WHERE capacity >= 100");
    rs = pstmt.executeQuery();
    if (rs.next()) roomCounts.set(3, rs.getInt(1));
    rs.close(); pstmt.close();

} catch (Exception e) {
    e.printStackTrace();
    // 异常时填充默认数据
    for (int i = 13; i >= 0; i--) {
        cal.setTime(new Date());
        cal.add(Calendar.DATE, -i);
        String date = sdf.format(cal.getTime());
        reservationDates.add(date);
        feedbackDates.add(date);
        reservationNums.add(0);
        feedbackNums.add(0);
    }
    roomCounts = new ArrayList<>(Arrays.asList(0, 0, 0, 0));

} finally {
    if (rs != null) try { rs.close(); } catch (SQLException ignored) {}
    if (pstmt != null) try { pstmt.close(); } catch (SQLException ignored) {}
    if (conn != null) try { conn.close(); } catch (SQLException ignored) {}
}

// 5. 转换为ECharts可用的JSON格式
String reservationDateJson = String.join(",", reservationDates.stream().map(d -> "\"" + d + "\"").toArray(String[]::new));
String reservationNumJson = String.join(",", reservationNums.stream().map(String::valueOf).toArray(String[]::new));
String feedbackDateJson = String.join(",", feedbackDates.stream().map(d -> "\"" + d + "\"").toArray(String[]::new));
String feedbackNumJson = String.join(",", feedbackNums.stream().map(String::valueOf).toArray(String[]::new));
String roomLabelJson = String.join(",", roomLabels.stream().map(l -> "\"" + l + "\"").toArray(String[]::new));
String roomCountJson = String.join(",", roomCounts.stream().map(String::valueOf).toArray(String[]::new));
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>数据统计 - 会议室预定管理系统</title>
    <!-- ECharts图表库 -->
    <script src="https://cdn.bootcdn.net/ajax/libs/echarts/5.4.3/echarts.min.js"></script>
    <!-- 图标库 -->
    <link href="https://cdn.jsdelivr.net/npm/font-awesome@4.7.0/css/font-awesome.min.css" rel="stylesheet">
    <style>
        body { margin: 0; padding: 20px; background-color: #f9fafb; }
        .stat-card { background: white; border-radius: 12px; box-shadow: 0 2px 4px rgba(0,0,0,0.05); padding: 20px; margin-bottom: 20px; }
        .chart-box { width: 100%; height: 400px; border: 1px solid #f3f4f6; border-radius: 8px; padding: 10px; }
        .grid-top { display: grid; grid-template-columns: 1fr 1fr; gap: 20px; margin-bottom: 20px; }
        .grid-bottom { display: grid; grid-template-columns: 1fr; gap: 20px; }
        @media (min-width: 1200px) { .grid-top { grid-template-columns: repeat(2, 1fr); } }
    </style>
</head>
<body>
    <!-- 标题卡片 -->
    <div class="stat-card">
        <h2 class="text-2xl font-bold text-gray-800">系统数据统计</h2>
        <p class="text-gray-500 mt-2">核心数据概览 & 趋势分析</p>
    </div>

    <!-- 核心数据卡片（会议室+预约并列） -->
    <div class="grid-top">
        <div class="stat-card">
            <div class="flex justify-between items-center">
                <div>
                    <p class="text-sm text-gray-500">会议室总数</p>
                    <p class="text-3xl font-bold text-gray-800 mt-1"><%=totalRoom%></p>
                </div>
                <div class="w-12 h-12 rounded-full bg-blue-100 flex items-center justify-center text-blue-600">
                    <i class="fa fa-building-o text-xl"></i>
                </div>
            </div>
        </div>
        <div class="stat-card">
            <div class="flex justify-between items-center">
                <div>
                    <p class="text-sm text-gray-500">有效预约总数</p>
                    <p class="text-3xl font-bold text-gray-800 mt-1"><%=totalReservation%></p>
                </div>
                <div class="w-12 h-12 rounded-full bg-purple-100 flex items-center justify-center text-purple-600">
                    <i class="fa fa-calendar-check-o text-xl"></i>
                </div>
            </div>
        </div>
    </div>

    <!-- 顶部双图表（会议室柱状图 + 预约折线图） -->
    <div class="grid-top">
        <div class="stat-card">
            <h3 class="text-lg font-semibold text-gray-800 mb-4">会议室按容量分类统计</h3>
            <div id="roomCapacityChart" class="chart-box"></div>
        </div>
        <div class="stat-card">
            <h3 class="text-lg font-semibold text-gray-800 mb-4">近14天预约变化趋势</h3>
            <div id="reservationChart" class="chart-box"></div>
        </div>
    </div>

    <!-- 底部反馈折线图 -->
    <div class="stat-card">
        <h3 class="text-lg font-semibold text-gray-800 mb-4">近14天反馈变化趋势</h3>
        <div id="feedbackChart" class="chart-box"></div>
    </div>

    <!-- ECharts初始化脚本 -->
    <script type="text/javascript">
        window.onload = function() {
            // 1. 会议室容量柱状图
            const roomChart = echarts.init(document.getElementById('roomCapacityChart'));
            roomChart.setOption({
                tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' } },
                grid: { left: '5%', right: '5%', bottom: '10%', top: '10%', containLabel: true },
                xAxis: {
                    type: 'category',
                    data: [<%=roomLabelJson%>],
                    axisLabel: { rotate: 0, interval: 0, textStyle: { fontSize: 12 } },
                    axisLine: { lineStyle: { color: '#eee' } }
                },
                yAxis: {
                    type: 'value',
                    min: 0,
                    axisLabel: { formatter: '{value} 间', textStyle: { fontSize: 12 } },
                    axisLine: { lineStyle: { color: '#eee' } },
                    splitLine: { lineStyle: { color: '#f5f5f5' } }
                },
                series: [{
                    name: '会议室数量',
                    type: 'bar',
                    data: [<%=roomCountJson%>],
                    itemStyle: { color: '#4096ff' },
                    barWidth: '60%',
                    emphasis: { itemStyle: { shadowBlur: 10, shadowColor: 'rgba(64,150,255,0.5)' } }
                }]
            });

            // 2. 预约趋势折线图
            const reservationChart = echarts.init(document.getElementById('reservationChart'));
            reservationChart.setOption({
                tooltip: { trigger: 'axis' },
                grid: { left: '5%', right: '5%', bottom: '15%', top: '10%', containLabel: true },
                xAxis: {
                    type: 'category',
                    data: [<%=reservationDateJson%>],
                    axisLabel: { rotate: 45, interval: 0, textStyle: { fontSize: 12 } },
                    axisLine: { lineStyle: { color: '#eee' } }
                },
                yAxis: {
                    type: 'value',
                    min: 0,
                    axisLabel: { formatter: '{value} 次', textStyle: { fontSize: 12 } },
                    axisLine: { lineStyle: { color: '#eee' } },
                    splitLine: { lineStyle: { color: '#f5f5f5' } },
                    interval: 1,
                },
                series: [{
                    name: '预约数量',
                    type: 'line',
                    data: [<%=reservationNumJson%>],
                    itemStyle: { color: '#faad14' },
                    lineStyle: { width: 3 },
                    symbol: 'circle',
                    symbolSize: 8,
                    emphasis: { itemStyle: { shadowBlur: 10, shadowColor: 'rgba(250,173,20,0.5)' } }
                }]
            });

            // 3. 反馈趋势折线图
            const feedbackChart = echarts.init(document.getElementById('feedbackChart'));
            feedbackChart.setOption({
                tooltip: { trigger: 'axis' },
                grid: { left: '5%', right: '5%', bottom: '15%', top: '10%', containLabel: true },
                xAxis: {
                    type: 'category',
                    data: [<%=feedbackDateJson%>],
                    axisLabel: { rotate: 45, interval: 0, textStyle: { fontSize: 12 } },
                    axisLine: { lineStyle: { color: '#eee' } }
                },
                yAxis: {
                    type: 'value',
                    min: 0,
                    axisLabel: { formatter: '{value} 条', textStyle: { fontSize: 12 } },
                    axisLine: { lineStyle: { color: '#eee' } },
                    splitLine: { lineStyle: { color: '#f5f5f5' } }
                },
                series: [{
                    name: '反馈数量',
                    type: 'line',
                    data: [<%=feedbackNumJson%>],
                    itemStyle: { color: '#52c41a' },
                    lineStyle: { width: 3 },
                    symbol: 'circle',
                    symbolSize: 8,
                    emphasis: { itemStyle: { shadowBlur: 10, shadowColor: 'rgba(82,196,26,0.5)' } }
                }]
            });

            // 窗口缩放自适应
            window.addEventListener('resize', function() {
                roomChart.resize();
                reservationChart.resize();
                feedbackChart.resize();
            });
        };
    </script>
</body>
</html>