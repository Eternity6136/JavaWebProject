<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.text.SimpleDateFormat" %>
<%@ page import="util.DBUtil" %>
<%
    if (session.getAttribute("username") == null || !"user".equals(session.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    int roomId = Integer.parseInt(request.getParameter("roomId"));
    Map<String, Object> room = new HashMap<>();
    try {
        room = DBUtil.queryOne("SELECT name, capacity, location, equipment FROM meeting_room WHERE id = ?", roomId);
        if (room == null || room.isEmpty()) {
            response.sendRedirect("roomReserve.jsp?tip=会议室不存在");
            return;
        }
    } catch (Exception e) {
        e.printStackTrace();
        response.sendRedirect("roomReserve.jsp?tip=查询会议室失败");
        return;
    }
    
    // 初始化默认日期为今天
    Calendar cal = Calendar.getInstance();
    String today = String.format("%04d-%02d-%02d", cal.get(Calendar.YEAR), cal.get(Calendar.MONTH)+1, cal.get(Calendar.DAY_OF_MONTH));
    String reserveDate = request.getParameter("reserveDate") != null ? request.getParameter("reserveDate") : today;
    
    // 后端传递的错误信息和冲突时段
    String errorMsg = (String) request.getAttribute("error");
    String conflictTime = (String) request.getAttribute("conflictTime");
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>预约会议室：<%= room.get("name") %></title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://cdn.jsdelivr.net/npm/font-awesome@4.7.0/css/font-awesome.min.css" rel="stylesheet">
    <script>
        tailwind.config = {
            theme: {
                extend: {
                    colors: {
                        primary: '#165DFF',
                    },
                }
            }
        }
        
        let selectedSlots = [];
        const timeSlots = [
            {"start": "08:00", "end": "10:00"},
            {"start": "10:00", "end": "12:00"},
            {"start": "12:00", "end": "14:00"},
            {"start": "14:00", "end": "16:00"},
            {"start": "16:00", "end": "18:00"},
            {"start": "18:00", "end": "20:00"}
        ];
        let reserveDate = "<%= reserveDate %>";
        
        document.addEventListener('DOMContentLoaded', function() {
            initTimeSlotStatus();
            bindSlotEvents();
            showErrorPopup();
            
            document.getElementById('reserveDate').addEventListener('change', function() {
                reserveDate = this.value;
                initTimeSlotStatus();
            });
            
            // 返回按钮事件
            document.getElementById('backBtn').addEventListener('click', function(e) {
                e.preventDefault();
                if (confirm('确定要返回吗？已填写的信息将不会被保存。')) {
                    window.location.href = 'roomReserve.jsp';
                }
            });
        });
        
        // 返回会议室列表
        function goBack() {
            if (confirm('确定要返回吗？已填写的信息将不会被保存。')) {
                window.location.href = 'roomReserve.jsp';
            }
        }
        
        // 显示错误弹窗
        function showErrorPopup() {
            const errorMsg = "<%= errorMsg != null ? errorMsg.replace("'", "\\'").replace("\n", "") : "" %>";
            const conflictTime = "<%= conflictTime != null ? conflictTime : "" %>";
            
            if (errorMsg) {
                let popupContent = "";
                if (conflictTime) {
                    popupContent = `
                        <div class="bg-white rounded-lg shadow-lg p-6 max-w-md mx-auto">
                            <div class="text-center mb-4">
                                <i class="fa fa-exclamation-circle text-red-500 text-3xl"></i>
                                <h3 class="text-lg font-bold text-gray-800 mt-2">预约失败</h3>
                            </div>
                            <p class="text-gray-600 mb-4">所选时间段与已有预约冲突，冲突时段为：</p>
                            <p class="bg-red-50 text-red-700 px-3 py-2 rounded text-center font-medium">${conflictTime}</p>
                            <button onclick="closePopup()" class="mt-4 w-full bg-primary text-white py-2 rounded hover:bg-primary/90 transition-colors">
                                确定
                            </button>
                        </div>
                    `;
                } else {
                    popupContent = `
                        <div class="bg-white rounded-lg shadow-lg p-6 max-w-md mx-auto">
                            <div class="text-center mb-4">
                                <i class="fa fa-exclamation-circle text-red-500 text-3xl"></i>
                                <h3 class="text-lg font-bold text-gray-800 mt-2">预约失败</h3>
                            </div>
                            <p class="text-gray-600 text-center mb-4">${errorMsg}</p>
                            <button onclick="closePopup()" class="mt-4 w-full bg-primary text-white py-2 rounded hover:bg-primary/90 transition-colors">
                                确定
                            </button>
                        </div>
                    `;
                }
                const popupMask = document.createElement('div');
                popupMask.id = "errorPopupMask";
                popupMask.className = "fixed inset-0 bg-black/50 flex items-center justify-center z-50";
                popupMask.innerHTML = popupContent;
                document.body.appendChild(popupMask);
            }
        }
        
        function closePopup() {
            const popupMask = document.getElementById("errorPopupMask");
            if (popupMask) {
                popupMask.remove();
            }
        }
        
        // 时间段处理函数（保持原有逻辑）
        function initTimeSlotStatus() {
            const now = new Date();
            const fourHoursLater = new Date(now.getTime() + 4 * 60 * 60 * 1000);
            
            timeSlots.forEach((slot, index) => {
                const slotStartTime = new Date(reserveDate + " " + slot.start);
                const slotElement = document.getElementById(`slot-${index}`);
                
                if (slotStartTime <= fourHoursLater) {
                    slotElement.disabled = true;
                    slotElement.parentElement.classList.add('opacity-50', 'cursor-not-allowed');
                } else {
                    slotElement.disabled = false;
                    slotElement.parentElement.classList.remove('opacity-50', 'cursor-not-allowed');
                }
            });
        }
        
        function bindSlotEvents() {
            timeSlots.forEach((_, index) => {
                const slotElement = document.getElementById(`slot-${index}`);
                slotElement.addEventListener('change', () => handleSlotSelection(index));
            });
        }
        
        function handleSlotSelection(index) {
            if (!document.getElementById(`slot-${index}`).checked) {
                selectedSlots = selectedSlots.filter(i => i !== index);
                updateSlotStyle();
                return;
            }
            
            if (selectedSlots.length >= 2) {
                alert("最多选择2个连续时间段");
                document.getElementById(`slot-${index}`).checked = false;
                return;
            }
            
            if (selectedSlots.length === 1 && Math.abs(selectedSlots[0] - index) !== 1) {
                alert("仅支持连续时间段选择");
                document.getElementById(`slot-${index}`).checked = false;
                return;
            }
            
            selectedSlots.push(index);
            selectedSlots.sort((a, b) => a - b);
            updateSlotStyle();
        }
        
        function updateSlotStyle() {
            timeSlots.forEach((_, index) => {
                const label = document.getElementById(`slot-label-${index}`);
                if (selectedSlots.includes(index)) {
                    label.classList.add('bg-primary/10', 'border-primary');
                } else {
                    label.classList.remove('bg-primary/10', 'border-primary');
                }
            });
        }
        
        // 表单验证和提交
        function validateForm() {
            const slots = document.querySelectorAll('input[name="slot"]:checked');
            if (slots.length === 0) {
                alert('请选择至少1个时间段');
                return false;
            }
            
            const purpose = document.getElementById('purpose').value;
            if (!purpose || purpose.trim().length < 5) {
                alert('请填写会议目的（至少5个字符）');
                return false;
            }
            
            // 显示确认对话框
            const slotIds = Array.from(slots).map(slot => parseInt(slot.id.split('-')[1]));
            slotIds.sort((a, b) => a - b);
            const reserveDate = document.getElementById('reserveDate').value;
            const startHour = timeSlots[slotIds[0]].start;
            const endHour = timeSlots[slotIds[slotIds.length - 1]].end;
            
            const confirmMsg = `请确认预约信息：\n\n` +
                             `会议室：<%= room.get("name") %>\n` +
                             `日期：${reserveDate}\n` +
                             `时间：${startHour} - ${endHour}\n` +
                             `目的：${purpose}\n\n` +
                             `确认提交吗？`;
            
            if (confirm(confirmMsg)) {
                // 设置隐藏的时间字段
                document.getElementById('startTime').value = reserveDate + " " + startHour + ":00";
                document.getElementById('endTime').value = reserveDate + " " + endHour + ":00";
                
                // 显示提交中状态
                const submitBtn = document.querySelector('button[type="submit"]');
                submitBtn.innerHTML = '<i class="fa fa-spinner fa-spin mr-2"></i>提交中...';
                submitBtn.disabled = true;
                
                return true;
            }
            return false;
        }
    </script>
    <style type="text/tailwindcss">
        @layer utilities {
            .form-input { @apply w-full px-4 py-3 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary/50 focus:border-primary transition-all; }
            .form-label { @apply block mb-2 text-gray-700 font-medium; }
            .btn-primary { @apply bg-primary text-white px-6 py-2 rounded-lg hover:bg-primary/90 transition-colors font-medium; }
            .slot-label { @apply flex items-center p-4 border border-gray-300 rounded-lg cursor-pointer transition-all mb-3; }
            .page-transition { animation: slideIn 0.3s ease; }
        }
        @keyframes slideIn {
            from { opacity: 0; transform: translateX(-10px); }
            to { opacity: 1; transform: translateX(0); }
        }
    </style>
</head>
<body class="bg-gray-50 min-h-screen">
    <div class="container mx-auto p-6 max-w-2xl page-transition">
        <!-- 顶部导航 -->
        <div class="flex items-center justify-between mb-6">
            <button id="backBtn" class="flex items-center text-gray-600 hover:text-primary transition-colors group">
                <i class="fa fa-arrow-left mr-2 group-hover:-translate-x-1 transition-transform"></i>
                <span>返回选择会议室</span>
            </button>
            
            <div class="text-sm text-gray-500">
                当前：<span class="font-semibold text-primary"><%= room.get("name") %></span>
            </div>
        </div>
        
        <div class="bg-white rounded-xl shadow-sm p-6">
            <h1 class="text-2xl font-bold mb-2 text-gray-800">预约会议室：<%= room.get("name") %></h1>
            <p class="text-gray-500 mb-6">请填写以下预约信息</p>
            
            <!-- 会议室信息摘要 -->
            <div class="bg-gray-50 rounded-lg p-4 mb-6">
                <div class="grid grid-cols-1 md:grid-cols-2 gap-3 text-sm">
                    <div class="flex items-center">
                        <i class="fa fa-users w-4 mr-3 text-primary"></i>
                        <span>容量：<%= room.get("capacity") %>人</span>
                    </div>
                    <div class="flex items-center">
                        <i class="fa fa-map-marker w-4 mr-3 text-primary"></i>
                        <span>位置：<%= room.get("location") %></span>
                    </div>
                    <div class="flex items-start md:col-span-2">
                        <i class="fa fa-cogs w-4 mr-3 mt-1 text-primary"></i>
                        <span>设备：<%= room.get("equipment") %></span>
                    </div>
                </div>
            </div>
            
            <form action="doReserve.jsp" method="post" onsubmit="return validateForm()">
                <input type="hidden" name="roomId" value="<%= roomId %>">
                <input type="hidden" id="startTime" name="startTime">
                <input type="hidden" id="endTime" name="endTime">
                
                <!-- 日期选择 -->
                <div class="mb-6">
                    <label for="reserveDate" class="form-label">
                        <i class="fa fa-calendar mr-2"></i>选择预约日期 *
                    </label>
                    <input type="date" id="reserveDate" name="reserveDate" 
                           min="<%= today %>" value="<%= reserveDate %>" required
                           class="form-input">
                </div>
                
                <!-- 时间段选择 -->
                <div class="mb-6">
                    <label class="form-label mb-4 block">
                        <i class="fa fa-clock-o mr-2"></i>选择时间段（最多2个连续时段） *
                    </label>
                    <div class="grid grid-cols-1 md:grid-cols-2 gap-3">
                        <% 
                            String[][] timeSlotsArray = {
                                {"08:00", "10:00", "时段1：8:00-10:00"},
                                {"10:00", "12:00", "时段2：10:00-12:00"},
                                {"12:00", "14:00", "时段3：12:00-14:00"},
                                {"14:00", "16:00", "时段4：14:00-16:00"},
                                {"16:00", "18:00", "时段5：16:00-18:00"},
                                {"18:00", "20:00", "时段6：18:00-20:00"}
                            };
                            for (int i = 0; i < timeSlotsArray.length; i++) {
                        %>
                            <label id="slot-label-<%= i %>" class="slot-label">
                                <input type="checkbox" id="slot-<%= i %>" name="slot" class="mr-3 h-4 w-4 text-primary focus:ring-primary/50 border-gray-300 rounded">
                                <span><%= timeSlotsArray[i][2] %></span>
                            </label>
                        <% } %>
                    </div>
                </div>
                
                <!-- 会议目的 -->
                <div class="mb-6">
                    <label for="purpose" class="form-label">
                        <i class="fa fa-file-text-o mr-2"></i>会议目的 *
                    </label>
                    <textarea id="purpose" name="purpose" rows="4" required 
                              class="form-input" 
                              placeholder="请简要说明会议目的、参会人员等信息..."></textarea>
                </div>
              
                <button type="submit" class="btn-primary w-full">
                    <i class="fa fa-calendar-check-o mr-2"></i>提交预约
                </button>
            </form>
        </div>
        
        <!-- 底部提示 -->
        <div class="mt-6 text-center text-sm text-gray-500">
            <p><i class="fa fa-info-circle mr-1"></i>提交后需要管理员审核，审核结果将通知您</p>
        </div>
    </div>
</body>
</html>