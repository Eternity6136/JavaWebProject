<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="util.DBUtil" %>
<%
response.setCharacterEncoding("UTF-8");

String id = request.getParameter("id");
if (id == null || id.trim().isEmpty()) {
    out.print("<div class='text-red-500'>无效的预约ID</div>");
    return;
}

try {
    List<Map<String, Object>> result = DBUtil.query(
        "SELECT r.*, m.name as room_name, m.location, m.capacity, m.equipment, " +
        "u.username, u.role, r.create_time as apply_time " +
        "FROM reservation r " +
        "JOIN meeting_room m ON r.room_id = m.id " +
        "JOIN user u ON r.user_id = u.id " +
        "WHERE r.id = ?", 
        Integer.parseInt(id)
    );
    
    if (result.isEmpty()) {
        out.print("<div class='text-red-500'>未找到预约记录</div>");
        return;
    }
    
    Map<String, Object> reservation = result.get(0);
    
    // 格式化时间
    SimpleDateFormat sdfFull = new SimpleDateFormat("yyyy-MM-dd HH:mm");
    SimpleDateFormat sdfDate = new SimpleDateFormat("yyyy年MM月dd日");
    SimpleDateFormat sdfTime = new SimpleDateFormat("HH:mm");
    
    String startTime = "";
    String endTime = "";
    String applyTime = "";
    String dateStr = "";
    
    try {
        if (reservation.get("start_time") != null) {
            java.sql.Timestamp startTimestamp = (java.sql.Timestamp) reservation.get("start_time");
            startTime = sdfFull.format(new java.util.Date(startTimestamp.getTime()));
            dateStr = sdfDate.format(new java.util.Date(startTimestamp.getTime()));
        }
        if (reservation.get("end_time") != null) {
            java.sql.Timestamp endTimestamp = (java.sql.Timestamp) reservation.get("end_time");
            endTime = sdfFull.format(new java.util.Date(endTimestamp.getTime()));
        }
        if (reservation.get("apply_time") != null) {
            java.sql.Timestamp applyTimestamp = (java.sql.Timestamp) reservation.get("apply_time");
            applyTime = sdfFull.format(new java.util.Date(applyTimestamp.getTime()));
        }
    } catch (Exception e) {
        e.printStackTrace();
    }
    
    String status = reservation.get("status").toString();
    String statusText = "";
    String statusColor = "";
    
    if ("pending".equals(status)) {
        statusText = "待审核";
        statusColor = "text-yellow-600 bg-yellow-100";
    } else if ("approved".equals(status)) {
        statusText = "已通过";
        statusColor = "text-green-600 bg-green-100";
    } else if ("cancelled".equals(status)) {
        statusText = "已取消";
        statusColor = "text-gray-600 bg-gray-100";
    }
%>

<div class="space-y-4">
    <!-- 基本信息 -->
    <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
        <div class="bg-gray-50 p-3 rounded">
            <label class="text-sm text-gray-500">预约ID</label>
            <div class="font-medium"><%= reservation.get("id") %></div>
        </div>
        <div class="bg-gray-50 p-3 rounded">
            <label class="text-sm text-gray-500">状态</label>
            <div>
                <span class="px-2 py-1 rounded text-xs font-medium <%= statusColor %>">
                    <%= statusText %>
                </span>
            </div>
        </div>
    </div>
    
    <!-- 用户信息 -->
    <div class="bg-blue-50 p-4 rounded">
        <h4 class="font-semibold text-blue-800 mb-2 flex items-center">
            <i class="fa fa-user mr-2"></i>申请人信息
        </h4>
        <div class="grid grid-cols-2 gap-2 text-sm">
            <div><span class="text-gray-600">用户名：</span><%= reservation.get("username") %></div>
            <div><span class="text-gray-600">角色：</span><%= "admin".equals(reservation.get("role")) ? "管理员" : "普通用户" %></div>
            <div><span class="text-gray-600">用户ID：</span><%= reservation.get("user_id") %></div>
            <div><span class="text-gray-600">申请时间：</span><%= applyTime %></div>
        </div>
    </div>
    
    <!-- 会议室信息 -->
    <div class="bg-green-50 p-4 rounded">
        <h4 class="font-semibold text-green-800 mb-2 flex items-center">
            <i class="fa fa-building mr-2"></i>会议室信息
        </h4>
        <div class="grid grid-cols-1 md:grid-cols-2 gap-2 text-sm">
            <div><span class="text-gray-600">会议室：</span><%= reservation.get("room_name") %></div>
            <div><span class="text-gray-600">位置：</span><%= reservation.get("location") %></div>
            <div><span class="text-gray-600">容量：</span><%= reservation.get("capacity") %>人</div>
            <div><span class="text-gray-600">设备：</span><%= reservation.get("equipment") != null ? reservation.get("equipment") : "无" %></div>
        </div>
    </div>
    
    <!-- 时间信息 -->
    <div class="bg-purple-50 p-4 rounded">
        <h4 class="font-semibold text-purple-800 mb-2 flex items-center">
            <i class="fa fa-clock-o mr-2"></i>预约时间
        </h4>
        <div class="text-center py-2">
            <div class="text-lg font-bold text-purple-700"><%= dateStr %></div>
            <div class="flex justify-center items-center mt-2 space-x-4">
                <div class="text-center">
                    <div class="text-sm text-gray-600">开始时间</div>
                    <div class="font-semibold"><%= startTime.split(" ")[1] %></div>
                </div>
                <div class="text-gray-400">→</div>
                <div class="text-center">
                    <div class="text-sm text-gray-600">结束时间</div>
                    <div class="font-semibold"><%= endTime.split(" ")[1] %></div>
                </div>
            </div>
            <div class="text-xs text-gray-500 mt-2">完整时间：<%= startTime %> - <%= endTime %></div>
        </div>
    </div>
    
    <!-- 用途说明 -->
    <div class="bg-orange-50 p-4 rounded">
        <h4 class="font-semibold text-orange-800 mb-2 flex items-center">
            <i class="fa fa-file-text mr-2"></i>用途说明
        </h4>
        <div class="text-sm text-gray-700 bg-white p-3 rounded border">
            <%= reservation.get("purpose") != null ? reservation.get("purpose") : "未填写用途" %>
        </div>
    </div>
</div>

<%
} catch (Exception e) {
    e.printStackTrace();
    out.print("<div class='text-red-500'>获取详情时发生错误：" + e.getMessage() + "</div>");
}
%>