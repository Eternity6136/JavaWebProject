<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.text.SimpleDateFormat" %>
<%@ page import="util.DBUtil" %>
<%
    request.setCharacterEncoding("UTF-8");
    
    // 1. 登录状态验证
    if (session.getAttribute("username") == null || !"user".equals(session.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    // 2. 接收参数 + 非空校验
    String roomIdStr = request.getParameter("roomId");
    String startTime = request.getParameter("startTime");
    String endTime = request.getParameter("endTime");
    String purpose = request.getParameter("purpose");
    Integer userId = (Integer) session.getAttribute("userId");
    String error = null;
    String conflictTime = null; // 新增：存储冲突时段
    SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
    SimpleDateFormat showSdf = new SimpleDateFormat("HH:mm"); // 用于显示时段（如 09:00-11:00）
    Connection conn = null;
    PreparedStatement pstmt = null;
    
    // 2.1 参数校验
    if (roomIdStr == null || startTime == null || endTime == null || purpose == null 
        || roomIdStr.trim().isEmpty() || startTime.trim().isEmpty() || endTime.trim().isEmpty() || purpose.trim().isEmpty()) {
        error = "参数不完整，预约失败";
        request.setAttribute("error", error);
        String reserveDate = startTime != null ? startTime.split(" ")[0] : new SimpleDateFormat("yyyy-MM-dd").format(new java.util.Date());
        request.getRequestDispatcher("reserveForm.jsp?roomId=" + (roomIdStr != null ? roomIdStr : "") + "&reserveDate=" + reserveDate).forward(request, response);
        return;
    }
    
    // 2.2 roomId格式校验
    int roomId;
    try {
        roomId = Integer.parseInt(roomIdStr);
    } catch (NumberFormatException e) {
        error = "会议室ID格式错误，预约失败";
        request.setAttribute("error", error);
        String reserveDate = startTime.split(" ")[0];
        request.getRequestDispatcher("reserveForm.jsp?roomId=" + roomIdStr + "&reserveDate=" + reserveDate).forward(request, response);
        return;
    }
    
    try {
        // 3. 业务逻辑校验
        java.util.Date start = sdf.parse(startTime);
        java.util.Date end = sdf.parse(endTime);
        long timeDiff = (end.getTime() - start.getTime()) / (60 * 1000);
        
        // 3.1 时长校验
        if (timeDiff != 120 && timeDiff != 240) {
            error = "非法的预约时长，仅支持1-2个连续时段（2-4小时）";
            throw new Exception(error);
        }
        
        // 3.2 提前4小时校验
        java.util.Date now = new java.util.Date();
        java.util.Date fourHoursLater = new java.util.Date(now.getTime() + 4 * 60 * 60 * 1000);
        if (start.before(fourHoursLater)) {
            error = "需至少提前4小时预约，此时段已不可选";
            throw new Exception(error);
        }
        
        // 3.3 冲突校验（新增：查询具体冲突时段）
        List<Map<String, Object>> conflictList = DBUtil.query(
            "SELECT start_time, end_time FROM reservation " +
            "WHERE room_id = ? AND status != 'cancelled' " +
            "AND NOT (end_time <= ? OR start_time >= ?)",
            roomId, startTime, endTime
        );
        if (conflictList != null && !conflictList.isEmpty()) {
            // 提取第一个冲突时段（若多个冲突，可循环拼接）
            Map<String, Object> conflict = conflictList.get(0);
            String conflictStart = conflict.get("start_time").toString();
            String conflictEnd = conflict.get("end_time").toString();
            // 格式化显示冲突时段（如 09:00-11:00）
            conflictTime = showSdf.format(sdf.parse(conflictStart)) + " - " + showSdf.format(sdf.parse(conflictEnd));
            error = "该时间段已被占用";
            throw new Exception(error);
        }
        
        // 4. 原生JDBC插入（保留之前的事务逻辑）
        conn = DBUtil.getConnection();
        conn.setAutoCommit(false);
        String insertSql = "INSERT INTO reservation (user_id, room_id, start_time, end_time, purpose, status, create_time) " +
                          "VALUES (?, ?, ?, ?, ?, 'pending', NOW())";
        pstmt = conn.prepareStatement(insertSql);
        pstmt.setInt(1, userId);
        pstmt.setInt(2, roomId);
        pstmt.setString(3, startTime);
        pstmt.setString(4, endTime);
        pstmt.setString(5, purpose);
        
        int affectedRows = pstmt.executeUpdate();
        if (affectedRows != 1) {
            throw new Exception("插入数据失败，受影响行数为：" + affectedRows);
        }
        conn.commit();
        
        // 5. 跳转至我的预约
        String successMsg = java.net.URLEncoder.encode("预约提交成功，等待管理员审核", "UTF-8");
        response.sendRedirect("myReservation.jsp?msg=" + successMsg + "&msgType=success");
        return;
        
    } catch (Exception e) {
        // 异常回滚
        if (conn != null) {
            try { conn.rollback(); } catch (SQLException rollbackE) { rollbackE.printStackTrace(); }
        }
        e.printStackTrace();
        if (error == null) {
            error = "系统异常，请稍后重试（" + e.getMessage() + "）";
        }
        // 关键：传递错误信息和冲突时段到表单页
        request.setAttribute("error", error);
        request.setAttribute("conflictTime", conflictTime); // 传递冲突时段
        String reserveDate = startTime.split(" ")[0];
        request.getRequestDispatcher("reserveForm.jsp?roomId=" + roomId + "&reserveDate=" + reserveDate).forward(request, response);
        return;
        
    } finally {
        // 关闭资源
        if (pstmt != null) { try { pstmt.close(); } catch (SQLException e) { e.printStackTrace(); } }
        if (conn != null) { try { conn.close(); } catch (SQLException e) { e.printStackTrace(); } }
    }
%>