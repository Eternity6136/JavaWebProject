<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="util.DBUtil" %>
<%
    // 设置请求编码
    request.setCharacterEncoding("UTF-8");

    // 验证管理员登录状态（非管理员跳转登录页）
    if (session.getAttribute("username") == null || !"admin".equals(session.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }

    // 获取操作类型和公告ID
    String operate = request.getParameter("operate");
    String noticeIdStr = request.getParameter("id");
    if (operate == null || noticeIdStr == null || noticeIdStr.trim().isEmpty()) {
        request.setAttribute("errorMsg", "操作参数不完整");
        request.getRequestDispatcher("adminNoticeManage.jsp").forward(request, response);
        return;
    }

    int noticeId;
    try {
        noticeId = Integer.parseInt(noticeIdStr);
    } catch (NumberFormatException e) {
        request.setAttribute("errorMsg", "公告ID格式错误");
        request.getRequestDispatcher("adminNoticeManage.jsp").forward(request, response);
        return;
    }

    try {
        // 1. 处理「编辑公告」操作
        if ("edit".equals(operate)) {
            String title = request.getParameter("title");
            String content = request.getParameter("content");

            // 参数验证
            if (title == null || title.trim().isEmpty() || content == null || content.trim().isEmpty()) {
                request.setAttribute("errorMsg", "公告标题和内容不能为空");
                request.getRequestDispatcher("adminNoticeEdit.jsp?id=" + noticeId).forward(request, response);
                return;
            }
            if (title.length() > 100) {
                request.setAttribute("errorMsg", "公告标题不能超过100字");
                request.getRequestDispatcher("adminNoticeEdit.jsp?id=" + noticeId).forward(request, response);
                return;
            }

            // 更新公告数据
            int affectedRows = DBUtil.execute(
                "UPDATE notice SET title = ?, content = ? WHERE id = ?",
                title, content, noticeId
            );

            if (affectedRows > 0) {
                request.setAttribute("successMsg", "公告修改成功！");
                request.getRequestDispatcher("adminNoticeManage.jsp").forward(request, response);
            } else {
                request.setAttribute("errorMsg", "公告修改失败（公告不存在或未修改内容）");
                request.getRequestDispatcher("adminNoticeEdit.jsp?id=" + noticeId).forward(request, response);
            }

        // 2. 处理「切换显示/隐藏状态」操作
        } else if ("toggleStatus".equals(operate)) {
            String currentStatusStr = request.getParameter("currentStatus");
            if (currentStatusStr == null || !("0".equals(currentStatusStr) || "1".equals(currentStatusStr))) {
                request.setAttribute("errorMsg", "状态参数错误");
                request.getRequestDispatcher("adminNoticeManage.jsp").forward(request, response);
                return;
            }

            // 切换状态（1→0，0→1）
            int newStatus = "1".equals(currentStatusStr) ? 0 : 1;
            String statusText = newStatus == 1 ? "显示" : "隐藏";

            int affectedRows = DBUtil.execute(
                "UPDATE notice SET status = ? WHERE id = ?",
                newStatus, noticeId
            );

            if (affectedRows > 0) {
                request.setAttribute("successMsg", "公告已成功设置为「" + statusText + "」状态！");
                request.getRequestDispatcher("adminNoticeManage.jsp").forward(request, response);
            } else {
                request.setAttribute("errorMsg", "状态切换失败（公告不存在）");
                request.getRequestDispatcher("adminNoticeManage.jsp").forward(request, response);
            }

        // 3. 处理「删除公告」操作
        } else if ("delete".equals(operate)) {
            int affectedRows = DBUtil.execute(
                "DELETE FROM notice WHERE id = ?",
                noticeId
            );

            if (affectedRows > 0) {
                request.setAttribute("successMsg", "公告删除成功！");
                request.getRequestDispatcher("adminNoticeManage.jsp").forward(request, response);
            } else {
                request.setAttribute("errorMsg", "公告删除失败（公告不存在）");
                request.getRequestDispatcher("adminNoticeManage.jsp").forward(request, response);
            }

        // 未知操作类型
        } else {
            request.setAttribute("errorMsg", "未知操作类型");
            request.getRequestDispatcher("adminNoticeManage.jsp").forward(request, response);
        }
    } catch (Exception e) {
        e.printStackTrace();
        // 根据操作类型跳转回对应页面（编辑页/管理列表）
        if ("edit".equals(operate)) {
            request.setAttribute("errorMsg", "数据库错误：" + e.getMessage());
            request.getRequestDispatcher("adminNoticeEdit.jsp?id=" + noticeId).forward(request, response);
        } else {
            request.setAttribute("errorMsg", "数据库错误：" + e.getMessage());
            request.getRequestDispatcher("adminNoticeManage.jsp").forward(request, response);
        }
    }
%>