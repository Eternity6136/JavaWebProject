package util; // 与你的 DBUtil 同包，避免导包问题

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

// 首页数据服务类（仅调用你原有 DBUtil，不修改任何 DBUtil 逻辑）
public class HomeDataService {

    // 1. 获取今日预约数
    public int getTodayReservation() {
        // 调用 DBUtil.queryOne 查今日预约总数
        String sql = "SELECT COUNT(*) AS count FROM reservation WHERE DATE(create_time) = CURDATE()";
        Map<String, Object> resultMap = DBUtil.queryOne(sql);
        // 若结果为空，返回 0；否则取 count 字段值
        return resultMap == null ? 0 : Integer.parseInt(resultMap.get("count").toString());
    }

    // 2. 获取总用户数
    public int getTotalUser() {
        String sql = "SELECT COUNT(*) AS count FROM user";
        Map<String, Object> resultMap = DBUtil.queryOne(sql);
        return resultMap == null ? 0 : Integer.parseInt(resultMap.get("count").toString());
    }

    // 3. 获取待处理反馈数
    public int getPendingFeedback() {
        String sql = "SELECT COUNT(*) AS count FROM feedback WHERE status = 'pending'";
        Map<String, Object> resultMap = DBUtil.queryOne(sql);
        return resultMap == null ? 0 : Integer.parseInt(resultMap.get("count").toString());
    }

    // 4. 获取近7天预约日期列表
    public List<String> getRecentDates() {
        List<String> dates = new ArrayList<>();
        // 查近7天按日期分组的记录
        String sql = "SELECT DATE(create_time) AS date " +
                     "FROM reservation " +
                     "WHERE create_time >= DATE_SUB(CURDATE(), INTERVAL 6 DAY) " +
                     "GROUP BY DATE(create_time) " +
                     "ORDER BY date";
        List<Map<String, Object>> resultList = DBUtil.query(sql);
        // 遍历结果，提取日期字符串
        for (Map<String, Object> map : resultList) {
            dates.add(map.get("date").toString());
        }
        return dates;
    }

    // 5. 获取近7天预约数量列表（与日期列表顺序对应）
    public List<Integer> getRecentNums() {
        List<Integer> nums = new ArrayList<>();
        String sql = "SELECT COUNT(*) AS num " +
                     "FROM reservation " +
                     "WHERE create_time >= DATE_SUB(CURDATE(), INTERVAL 6 DAY) " +
                     "GROUP BY DATE(create_time) " +
                     "ORDER BY DATE(create_time)";
        List<Map<String, Object>> resultList = DBUtil.query(sql);
        // 遍历结果，提取预约数量
        for (Map<String, Object> map : resultList) {
            nums.add(Integer.parseInt(map.get("num").toString()));
        }
        return nums;
    }
}