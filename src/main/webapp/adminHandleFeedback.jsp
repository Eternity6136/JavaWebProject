<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="util.DBUtil" %>
<%
    request.setCharacterEncoding("UTF-8");
    // 验证管理员权限
    if (session.getAttribute("username") == null || !"admin".equals(session.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }
    String action = request.getParameter("action");
    String feedbackIdStr = request.getParameter("id");
    String message = "";
    String messageType = "success"; // success/error
    if (action == null || feedbackIdStr == null || feedbackIdStr.trim().isEmpty()) {
        message = "操作参数不完整";
        messageType = "error";
    } else {
        int feedbackId;
        try {
            feedbackId = Integer.parseInt(feedbackIdStr);
        } catch (NumberFormatException e) {
            message = "反馈ID格式错误";
            messageType = "error";
            response.sendRedirect("admin_main.jsp?content=feedbackManage&msg=" + 
                                 java.net.URLEncoder.encode(message, "UTF-8") + 
                                 "&msgType=" + messageType);
            return;
        }
        try {
            switch (action) {
                case "process":
                    boolean isPending = DBUtil.exists(
                        "SELECT id FROM feedback WHERE id = ? AND status = 'pending'",
                        feedbackId
                    );
                    if (!isPending) {
                        message = "该反馈不存在或已处理";
                        messageType = "error";
                        break;
                    }
                    int processRows = DBUtil.execute(
                        "UPDATE feedback SET status = 'processed' WHERE id = ?",
                        feedbackId
                    );
                    if (processRows > 0) {
                        message = "反馈标记已处理成功！";
                    } else {
                        message = "标记已处理失败（反馈不存在）";
                        messageType = "error";
                    }
                    break;
                case "delete":
                    int deleteRows = DBUtil.execute(
                        "DELETE FROM feedback WHERE id = ?",
                        feedbackId
                    );
                    if (deleteRows > 0) {
                        message = "反馈删除成功！";
                    } else {
                        message = "反馈删除失败（反馈不存在）";
                        messageType = "error";
                    }
                    break;
                default:
                    message = "未知操作类型";
                    messageType = "error";
                    break;
            }
        } catch (Exception e) {
            e.printStackTrace();
            message = "系统错误：" + e.getMessage();
            messageType = "error";
        }
    }
    // 重定向到内嵌的反馈管理页面
    response.sendRedirect("admin_main.jsp?content=feedbackManage&msg=" + 
                         java.net.URLEncoder.encode(message, "UTF-8") + 
                         "&msgType=" + messageType);
%>