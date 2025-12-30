<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="util.DBUtil" %>
<%@ page import="java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>反馈管理 - 会议室管理系统（管理员）</title>
    <!-- 改用本地CSS，避免CDN加载失败 -->
    <style>
        /* 基础样式重置 */
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: Arial, sans-serif; }
        body { background-color: #f9fafb; min-height: 100vh; padding: 16px; }
        .max-w-6xl { max-width: 1280px; margin: 0 auto; }
        .mb-6 { margin-bottom: 24px; }
        .flex { display: flex; }
        .justify-between { justify-content: space-between; }
        .items-center { align-items: center; }
        .gap-3 { gap: 12px; }
        .text-2xl { font-size: 24px; }
        .font-bold { font-weight: 700; }
        .text-gray-800 { color: #1f2937; }
        .text-gray-500 { color: #6b7280; }
        .bg-gray-600 { background-color: #4b5563; }
        .text-white { color: #ffffff; }
        .px-4 { padding-left: 16px; padding-right: 16px; }
        .py-2 { padding-top: 8px; padding-bottom: 8px; }
        .rounded-md { border-radius: 6px; }
        .hover\:bg-gray-700:hover { background-color: #374151; }
        .transition-colors { transition: background-color 0.2s; }
        /* 提示框样式 */
        .alert-success { background-color: #ecfdf5; border: 1px solid #d1fae5; color: #059669; padding: 12px 16px; border-radius: 6px; margin-bottom: 24px; }
        .alert-error { background-color: #fee2e2; border: 1px solid #fecdd3; color: #dc2626; padding: 12px 16px; border-radius: 6px; margin-bottom: 24px; }
        /* 表格容器样式 */
        .table-container { background-color: #ffffff; border-radius: 12px; box-shadow: 0 1px 2px 0 rgba(0,0,0,0.05); padding: 24px; overflow-x: auto; margin-bottom: 24px; }
        /* 表格样式 */
        table { width: 100%; border-collapse: collapse; }
        th { text-align: left; padding: 12px 16px; font-size: 14px; font-weight: 600; color: #4b5563; background-color: #f9fafb; border-bottom: 1px solid #e5e7eb; }
        td { padding: 12px 16px; font-size: 14px; color: #1f2937; border-bottom: 1px solid #e5e7eb; }
        tr:hover { background-color: #f9fafb; }
        /* 按钮样式 */
        .operate-btn { padding: 4px 8px; border-radius: 6px; font-size: 14px; cursor: pointer; transition: box-shadow 0.2s; }
        .btn-detail { background-color: #eff6ff; color: #165dff; }
        .btn-process { background-color: #ecfdf5; color: #00b42a; }
        .btn-delete { background-color: #fee2e2; color: #f53f3f; }
        /* 弹窗样式 */
        .modal-backdrop { position: fixed; top: 0; left: 0; right: 0; bottom: 0; background-color: rgba(0,0,0,0.5); display: flex; align-items: center; justify-content: center; z-index: 9999; display: none; }
        .modal-content { background-color: #ffffff; border-radius: 12px; box-shadow: 0 10px 15px -3px rgba(0,0,0,0.1); width: 100%; max-width: 800px; max-height: 80vh; overflow-y: auto; margin: 0 16px; }
        .modal-header { padding: 24px; border-bottom: 1px solid #e5e7eb; display: flex; justify-content: space-between; align-items: center; }
        .modal-body { padding: 24px; }
        .modal-footer { padding: 16px 24px; border-top: 1px solid #e5e7eb; display: flex; gap: 12px; }
        /* 详情项样式 */
        .detail-item { margin-bottom: 16px; }
        .detail-label { display: block; font-size: 14px; color: #6b7280; margin-bottom: 4px; }
        .detail-value { font-weight: 500; color: #1f2937; }
        .status-badge { padding: 4px 8px; border-radius: 9999px; font-size: 12px; font-weight: 600; }
        .badge-pending { background-color: #fff7ed; color: #ff7d00; }
        .badge-processed { background-color: #ecfdf5; color: #00b42a; }
    </style>
    <!-- 引入FontAwesome（本地备用，避免CDN失效） -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/font-awesome@4.7.0/css/font-awesome.min.css">
</head>
<body>
    <div class="max-w-6xl mx-auto mb-6">
        <div class="flex justify-between items-center">
            <div class="flex items-center gap-3">
                <i class="fa fa-comments text-2xl" style="color: #165DFF;"></i>
                <h1 class="text-2xl font-bold text-gray-800">反馈管理</h1>
            </div>
            <a href="admin_main.jsp?content=home" class="bg-gray-600 text-white px-4 py-2 rounded-md hover:bg-gray-700 transition-colors">
                <i class="fa fa-home mr-1"></i> 返回系统首页
            </a>
        </div>
        <p class="text-gray-500 mt-1">管理用户提交的反馈（支持标记已处理、删除、查看详情操作）</p>
    </div>

    <!-- 提示信息 -->
    <div class="max-w-6xl mx-auto mb-6">
        <% 
            String msg = request.getParameter("msg");
            String msgType = request.getParameter("msgType");
            String successMsg = "success".equals(msgType) ? msg : null;
            String errorMsg = "error".equals(msgType) ? msg : null;
        %>
        <% if (successMsg != null && !successMsg.isEmpty()) { %>
            <div class="alert-success">
                <i class="fa fa-check-circle mr-2"></i><%= successMsg %>
            </div>
        <% } %>
        <% if (errorMsg != null && !errorMsg.isEmpty()) { %>
            <div class="alert-error">
                <i class="fa fa-exclamation-circle mr-2"></i><%= errorMsg %>
            </div>
        <% } %>
    </div>

    <!-- 反馈管理表格 -->
    <div class="max-w-6xl mx-auto">
        <%
            // 权限验证
            if (session.getAttribute("username") == null || !"admin".equals(session.getAttribute("role"))) {
                response.sendRedirect("login.jsp");
                return;
            }
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
            List<Map<String, Object>> feedbackList = new ArrayList<>();
            try {
                feedbackList = DBUtil.query(
                    "SELECT f.id, f.user_id, u.username, f.type, f.content, f.contact, f.status, f.create_time " +
                    "FROM feedback f " +
                    "JOIN user u ON f.user_id = u.id " +
                    "ORDER BY f.create_time DESC"
                );
            } catch (Exception e) {
                e.printStackTrace();
        %>
                <div class="text-center py-8 text-gray-500">
                    <i class="fa fa-exclamation-circle mr-2"></i>反馈数据加载失败，请稍后重试
                </div>
        <%
                return;
            }
            long pendingCount = feedbackList.stream().filter(f -> "pending".equals(f.get("status"))).count();
        %>

        <!-- 待处理反馈区域 -->
        <div class="mb-8">
            <div style="border-bottom: 1px solid #e5e7eb; padding: 16px 24px; margin-bottom: 16px;">
                <h2 style="font-size: 18px; font-weight: 600; color: #1f2937; display: flex; align-items: center;">
                    <i class="fa fa-clock-o mr-2" style="color: #ff7d00;"></i>
                    待处理反馈
                    <span style="margin-left: 8px; padding: 2px 8px; background-color: #fff7ed; color: #ff7d00; font-size: 12px; border-radius: 9999px;">
                        <%= pendingCount %>
                    </span>
                </h2>
            </div>
            <div class="table-container">
                <% if (pendingCount == 0) { %>
                    <div style="text-align: center; padding: 32px 0;">
                        <i class="fa fa-check-circle text-4xl" style="color: #d1fae5; margin-bottom: 16px;"></i>
                        <p class="text-gray-500">暂无待处理反馈</p>
                    </div>
                <% } else { %>
                    <table>
                        <thead>
                            <tr>
                                <th>反馈ID</th>
                                <th>提交用户</th>
                                <th>反馈类型</th>
                                <th>反馈内容</th>
                                <th>联系方式</th>
                                <th>提交时间</th>
                                <th>操作</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Map<String, Object> feedback : feedbackList) { 
                                if (!"pending".equals(feedback.get("status"))) continue;
                                java.sql.Timestamp createTime = (java.sql.Timestamp) feedback.get("create_time");
                                String formatTime = sdf.format(new java.util.Date(createTime.getTime()));
                                int feedbackId = Integer.parseInt(feedback.get("id").toString());
                                String userId = feedback.get("user_id").toString().replace("'", "\\'");
                                String username = feedback.get("username").toString().replace("'", "\\'");
                                String type = feedback.get("type").toString().replace("'", "\\'");
                                String content = feedback.get("content").toString().replace("\n", "<br>").replace("'", "\\'");
                                String contact = feedback.get("contact") != null ? feedback.get("contact").toString().replace("'", "\\'") : "未提供";
                            %>
                                <tr>
                                    <td><%= feedbackId %></td>
                                    <td><%= username %>（ID: <%= userId %>）</td>
                                    <td><%= type %></td>
                                    <td style="max-width: 200px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis;"><%= content.replace("<br>", " ") %></td>
                                    <td><%= contact %></td>
                                    <td><%= formatTime %></td>
                                    <td>
                                        <!-- 详情按钮：直接调用全局函数，参数转义单引号避免JS语法错误 -->
                                        <button class="operate-btn btn-detail" 
                                                onclick="showModal('<%= feedbackId %>', '<%= userId %>', '<%= username %>', '<%= type %>', '<%= content %>', '<%= contact %>', '<%= formatTime %>', 'pending')">
                                            <i class="fa fa-eye mr-1"></i>详细
                                        </button>
                                        <a href="adminHandleFeedback.jsp?action=process&id=<%= feedbackId %>" 
                                           class="operate-btn btn-process"
                                           onclick="return confirm('确定标记该反馈为已处理吗？')">
                                            <i class="fa fa-check mr-1"></i>已处理
                                        </a>
                                        <a href="adminHandleFeedback.jsp?action=delete&id=<%= feedbackId %>" 
                                           class="operate-btn btn-delete"
                                           onclick="return confirm('确定删除该反馈吗？删除后不可恢复！')">
                                            <i class="fa fa-trash mr-1"></i>删除
                                        </a>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                <% } %>
            </div>
        </div>

        <!-- 已处理反馈区域 -->
        <div>
            <div style="border-bottom: 1px solid #e5e7eb; padding: 16px 24px; margin-bottom: 16px;">
                <h2 style="font-size: 18px; font-weight: 600; color: #1f2937; display: flex; align-items: center;">
                    <i class="fa fa-check-circle mr-2" style="color: #00b42a;"></i>
                    已处理反馈
                </h2>
            </div>
            <div class="table-container">
                <% long processedCount = feedbackList.size() - pendingCount; %>
                <% if (processedCount == 0) { %>
                    <div style="text-align: center; padding: 32px 0;">
                        <i class="fa fa-inbox text-4xl" style="color: #e5e7eb; margin-bottom: 16px;"></i>
                        <p class="text-gray-500">暂无已处理反馈</p>
                    </div>
                <% } else { %>
                    <table>
                        <thead>
                            <tr>
                                <th>反馈ID</th>
                                <th>提交用户</th>
                                <th>反馈类型</th>
                                <th>反馈内容</th>
                                <th>联系方式</th>
                                <th>提交时间</th>
                                <th>操作</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Map<String, Object> feedback : feedbackList) { 
                                if (!"processed".equals(feedback.get("status"))) continue;
                                java.sql.Timestamp createTime = (java.sql.Timestamp) feedback.get("create_time");
                                String formatTime = sdf.format(new java.util.Date(createTime.getTime()));
                                int feedbackId = Integer.parseInt(feedback.get("id").toString());
                                String userId = feedback.get("user_id").toString().replace("'", "\\'");
                                String username = feedback.get("username").toString().replace("'", "\\'");
                                String type = feedback.get("type").toString().replace("'", "\\'");
                                String content = feedback.get("content").toString().replace("\n", "<br>").replace("'", "\\'");
                                String contact = feedback.get("contact") != null ? feedback.get("contact").toString().replace("'", "\\'") : "未提供";
                            %>
                                <tr>
                                    <td><%= feedbackId %></td>
                                    <td><%= username %>（ID: <%= userId %>）</td>
                                    <td><%= type %></td>
                                    <td style="max-width: 200px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis;"><%= content.replace("<br>", " ") %></td>
                                    <td><%= contact %></td>
                                    <td><%= formatTime %></td>
                                    <td>
                                        <button class="operate-btn btn-detail" 
                                                onclick="showModal('<%= feedbackId %>', '<%= userId %>', '<%= username %>', '<%= type %>', '<%= content %>', '<%= contact %>', '<%= formatTime %>', 'processed')">
                                            <i class="fa fa-eye mr-1"></i>详细
                                        </button>
                                        <a href="adminHandleFeedback.jsp?action=delete&id=<%= feedbackId %>" 
                                           class="operate-btn btn-delete"
                                           onclick="return confirm('确定删除该反馈吗？删除后不可恢复！')">
                                            <i class="fa fa-trash mr-1"></i>删除
                                        </a>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                <% } %>
            </div>
        </div>
    </div>

    <!-- 反馈详情弹窗（固定HTML结构，避免动态生成问题） -->
    <div id="feedbackModal" class="modal-backdrop">
        <div class="modal-content">
            <div class="modal-header">
                <h2 class="text-xl font-bold text-gray-800">反馈详情 #<span id="modalId">0</span></h2>
                <button onclick="closeModal()" style="border: none; background: none; color: #6b7280; cursor: pointer;">
                    <i class="fa fa-times text-xl"></i>
                </button>
            </div>
            <div class="modal-body">
                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 24px;">
                    <div>
                        <div class="detail-item">
                            <span class="detail-label">提交用户</span>
                            <span class="detail-value" id="modalUsername">-</span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">用户ID</span>
                            <span class="detail-value" id="modalUserId">-</span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">反馈类型</span>
                            <span class="detail-value" id="modalType">-</span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">提交时间</span>
                            <span class="detail-value" id="modalTime">-</span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">反馈状态</span>
                            <span class="detail-value status-badge" id="modalStatus">-</span>
                        </div>
                        <div class="detail-item">
                            <span class="detail-label">联系方式</span>
                            <span class="detail-value" id="modalContact">-</span>
                        </div>
                    </div>
                    <div>
                        <div class="detail-item">
                            <span class="detail-label">反馈内容</span>
                            <div class="detail-value" style="background-color: #f9fafb; padding: 16px; border-radius: 6px; min-height: 120px;" id="modalContent">-</div>
                        </div>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <a id="modalProcessBtn" href="" class="operate-btn btn-process" style="display: none;" onclick="return confirm('确定标记该反馈为已处理吗？')">
                    <i class="fa fa-check mr-1"></i>标记为已处理
                </a>
                <a id="modalDeleteBtn" href="" class="operate-btn btn-delete" onclick="return confirm('确定删除该反馈吗？删除后不可恢复！')">
                    <i class="fa fa-trash mr-1"></i>删除反馈
                </a>
            </div>
        </div>
    </div>

    <!-- 最基础的原生JS，避免任何兼容性问题 -->
    <script type="text/javascript">
        // 全局获取弹窗元素（页面加载时就获取，避免重复查询DOM）
        var modal = document.getElementById('feedbackModal');
        var modalIdEl = document.getElementById('modalId');
        var modalUserIdEl = document.getElementById('modalUserId');
        var modalUsernameEl = document.getElementById('modalUsername');
        var modalTypeEl = document.getElementById('modalType');
        var modalTimeEl = document.getElementById('modalTime');
        var modalStatusEl = document.getElementById('modalStatus');
        var modalContactEl = document.getElementById('modalContact');
        var modalContentEl = document.getElementById('modalContent');
        var modalProcessBtn = document.getElementById('modalProcessBtn');
        var modalDeleteBtn = document.getElementById('modalDeleteBtn');

        // 显示弹窗函数（参数直接传递，无需解析data属性）
        function showModal(id, userId, username, type, content, contact, time, status) {
            // 填充数据（用innerText避免XSS，内容用innerHTML支持换行）
            modalIdEl.innerText = id;
            modalUserIdEl.innerText = userId;
            modalUsernameEl.innerText = username;
            modalTypeEl.innerText = type;
            modalTimeEl.innerText = time;
            modalContactEl.innerText = contact;
            modalContentEl.innerHTML = content;
            modalDeleteBtn.href = 'adminHandleFeedback.jsp?action=delete&id=' + id;

            // 设置状态标签
            if (status === 'pending') {
                modalStatusEl.className = 'detail-value status-badge badge-pending';
                modalStatusEl.innerText = '待处理';
                modalProcessBtn.style.display = 'inline-block';
                modalProcessBtn.href = 'adminHandleFeedback.jsp?action=process&id=' + id;
            } else {
                modalStatusEl.className = 'detail-value status-badge badge-processed';
                modalStatusEl.innerText = '已处理';
                modalProcessBtn.style.display = 'none';
            }

            // 显示弹窗并禁止页面滚动
            modal.style.display = 'flex';
            document.body.style.overflow = 'hidden';
        }

        // 关闭弹窗函数
        function closeModal() {
            modal.style.display = 'none';
            document.body.style.overflow = '';
        }

        // ESC键关闭弹窗（兼容所有浏览器）
        document.onkeydown = function(e) {
            // 处理浏览器兼容性（e.keyCode在老浏览器中有效，e.key在新浏览器中有效）
            var key = e.key || e.keyCode;
            if (key === 'Escape' || key === 27) {
                closeModal();
            }
        };

        // 点击弹窗外部关闭（直接判断点击目标是否为遮罩层）
        modal.onclick = function(e) {
            if (e.target === modal) {
                closeModal();
            }
        };

        // 页面加载完成后验证DOM元素是否存在（可选：用于调试）
        window.onload = function() {
            if (!modal || !modalIdEl) {
                alert('弹窗DOM元素未找到，请检查HTML结构');
            }
        };
    </script>
</body>
</html>