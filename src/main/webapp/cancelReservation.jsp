<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="util.DBUtil" %>
<%
    // 验证登录状态
    if (session.getAttribute("username") == null || !"user".equals(session.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    String idParam = request.getParameter("id");
    Integer userId = (Integer) session.getAttribute("userId");
    String message = "";
    String messageType = ""; // success 或 error
    
    if (idParam == null || idParam.trim().isEmpty()) {
        message = "无效的预约ID";
        messageType = "error";
    } else {
        int reservationId = Integer.parseInt(idParam);
        
        try {
            // 验证预约属于当前用户且状态为待审核
            boolean canCancel = DBUtil.exists(
                "SELECT id FROM reservation WHERE id = ? AND user_id = ? AND status = 'pending'",
                reservationId, userId
            );
            
            if (canCancel) {
                // 取消预约
                int rowsAffected = DBUtil.execute(
                    "UPDATE reservation SET status = 'cancelled' WHERE id = ?",
                    reservationId
                );
                
                if (rowsAffected > 0) {
                    message = "预约取消成功！";
                    messageType = "success";
                } else {
                    message = "取消预约失败，请重试";
                    messageType = "error";
                }
            } else {
                message = "无法取消该预约（可能已被处理或不属于您）";
                messageType = "error";
            }
        } catch (Exception e) {
            e.printStackTrace();
            message = "系统错误，请稍后重试";
            messageType = "error";
        }
    }
    
    // 设置消息并重定向回我的预约页面
    response.sendRedirect("user_main.jsp?content=myReservation&msg=" + 
                         java.net.URLEncoder.encode(message, "UTF-8") + 
                         "&msgType=" + messageType);
%>