<%-- admin_handle_reservation.jsp 简化版 --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="util.DBUtil" %>
<%
    // 验证管理员权限
    if (session.getAttribute("username") == null || !"admin".equals(session.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    String action = request.getParameter("action");
    String idParam = request.getParameter("id");
    String message = "";
    String messageType = "success";
    
    if (idParam == null || idParam.trim().isEmpty()) {
        message = "无效的预约ID";
        messageType = "error";
    } else {
        int reservationId = Integer.parseInt(idParam);
        Connection conn = null;
        
        try {
            String newStatus = "";
            String actionText = "";
            
            switch (action) {
                case "approve":
                    newStatus = "approved";
                    actionText = "通过";
                    
                    // 1. 查询预约信息
                    List<Map<String, Object>> reservation = DBUtil.query(
                        "SELECT user_id, room_id, start_time, end_time, purpose " +
                        "FROM reservation WHERE id = ?", reservationId
                    );
                    
                    if (!reservation.isEmpty()) {
                        Map<String, Object> res = reservation.get(0);
                        Integer userId = (Integer) res.get("user_id");
                        Integer roomId = (Integer) res.get("room_id");
                        Timestamp startTime = (Timestamp) res.get("start_time");
                        Timestamp endTime = (Timestamp) res.get("end_time");
                        String purpose = (String) res.get("purpose");
                        
                        // 2. 使用原生JDBC创建会议记录（支持获取生成ID）
                        conn = DBUtil.getConnection();
                        conn.setAutoCommit(false); // 开始事务
                        
                        // 创建会议记录
                        PreparedStatement meetingStmt = conn.prepareStatement(
                            "INSERT INTO meeting (title, room_id, start_time, end_time, user_id, status) " +
                            "VALUES (?, ?, ?, ?, ?, 'approved')", 
                            Statement.RETURN_GENERATED_KEYS
                        );
                        meetingStmt.setString(1, purpose);
                        meetingStmt.setInt(2, roomId);
                        meetingStmt.setTimestamp(3, startTime);
                        meetingStmt.setTimestamp(4, endTime);
                        meetingStmt.setInt(5, userId);
                        meetingStmt.executeUpdate();
                        
                        // 获取生成的会议ID
                        ResultSet meetingKeys = meetingStmt.getGeneratedKeys();
                        int meetingId = 0;
                        if (meetingKeys.next()) {
                            meetingId = meetingKeys.getInt(1);
                        }
                        meetingStmt.close();
                        
                        // 3. 添加参与者（会议创建者）
                        if (meetingId > 0) {
                            PreparedStatement partStmt = conn.prepareStatement(
                                "INSERT INTO meeting_participant (meeting_id, user_id) VALUES (?, ?)"
                            );
                            partStmt.setInt(1, meetingId);
                            partStmt.setInt(2, userId);
                            partStmt.executeUpdate();
                            partStmt.close();
                        }
                        
                        conn.commit(); // 提交事务
                    }
                    break;
                    
                case "reject":
                    newStatus = "cancelled";
                    actionText = "拒绝";
                    // 拒绝操作不需要创建会议
                    break;
                    
                default:
                    throw new IllegalArgumentException("无效的操作类型");
            }
            
            // 4. 更新预约状态（使用DBUtil的简单方法）
            int rowsAffected = DBUtil.execute(
                "UPDATE reservation SET status = ? WHERE id = ?",
                newStatus, reservationId
            );
            
            if (rowsAffected > 0) {
                message = "预约" + actionText + "成功！";
            } else {
                message = "操作失败，预约可能不存在";
                messageType = "error";
            }
            
        } catch (Exception e) {
            // 回滚事务
            if (conn != null) {
                try { 
                    conn.rollback(); 
                    System.out.println("事务回滚: " + e.getMessage());
                } catch (SQLException ex) { 
                    ex.printStackTrace();
                }
            }
            e.printStackTrace();
            message = "系统错误：" + e.getMessage();
            messageType = "error";
        } finally {
            // 恢复自动提交并关闭连接
            if (conn != null) {
                try { 
                    conn.setAutoCommit(true);
                    conn.close(); 
                } catch (SQLException ex) { 
                    ex.printStackTrace();
                }
            }
        }
    }
    
    // 重定向回预约管理页面
    response.sendRedirect("admin_main.jsp?content=reservationManage&msg=" + 
                         java.net.URLEncoder.encode(message, "UTF-8") + 
                         "&msgType=" + messageType);
%>