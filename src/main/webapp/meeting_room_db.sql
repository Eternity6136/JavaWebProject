/*
 Navicat Premium Data Transfer

 Source Server         : mysql
 Source Server Type    : MySQL
 Source Server Version : 80042 (8.0.42)
 Source Host           : localhost:3306
 Source Schema         : meeting_room_db

 Target Server Type    : MySQL
 Target Server Version : 80042 (8.0.42)
 File Encoding         : 65001

 Date: 16/11/2025 17:03:12
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for announcement
-- ----------------------------
DROP TABLE IF EXISTS `announcement`;
CREATE TABLE `announcement`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `title` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of announcement
-- ----------------------------

-- ----------------------------
-- Table structure for feedback
-- ----------------------------
DROP TABLE IF EXISTS `feedback`;
CREATE TABLE `feedback`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `contact` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `status` enum('pending','processed') CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT 'pending',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `user_id`(`user_id` ASC) USING BTREE,
  CONSTRAINT `feedback_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of feedback
-- ----------------------------
INSERT INTO `feedback` VALUES (1, 2, '流程建议', '就将计就计', '', 'pending', '2025-11-09 17:30:27');
INSERT INTO `feedback` VALUES (2, 2, '流程建议', '就将计就计', '', 'pending', '2025-11-09 17:30:39');
INSERT INTO `feedback` VALUES (3, 2, '其他', '哈哈哈哈', '', 'pending', '2025-11-16 15:51:00');

-- ----------------------------
-- Table structure for meeting
-- ----------------------------
DROP TABLE IF EXISTS `meeting`;
CREATE TABLE `meeting`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `room_id` int NOT NULL,
  `title` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `start_time` datetime NOT NULL,
  `end_time` datetime NOT NULL,
  `status` enum('pending','approved','cancelled') CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT 'pending',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `user_id`(`user_id` ASC) USING BTREE,
  INDEX `room_id`(`room_id` ASC) USING BTREE,
  CONSTRAINT `meeting_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `meeting_ibfk_2` FOREIGN KEY (`room_id`) REFERENCES `meeting_room` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of meeting
-- ----------------------------

-- ----------------------------
-- Table structure for meeting_participant
-- ----------------------------
DROP TABLE IF EXISTS `meeting_participant`;
CREATE TABLE `meeting_participant`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `meeting_id` int NOT NULL,
  `user_id` int NOT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `meeting_id`(`meeting_id` ASC) USING BTREE,
  INDEX `user_id`(`user_id` ASC) USING BTREE,
  CONSTRAINT `meeting_participant_ibfk_1` FOREIGN KEY (`meeting_id`) REFERENCES `meeting` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `meeting_participant_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of meeting_participant
-- ----------------------------

-- ----------------------------
-- Table structure for meeting_room
-- ----------------------------
DROP TABLE IF EXISTS `meeting_room`;
CREATE TABLE `meeting_room`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `capacity` int NOT NULL,
  `location` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `equipment` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `status` enum('available','occupied','maintenance') CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT 'available',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of meeting_room
-- ----------------------------
INSERT INTO `meeting_room` VALUES (1, '大会议室', 25, '312', '投影仪，电脑', 'available', '2025-11-09 12:32:18');
INSERT INTO `meeting_room` VALUES (2, '小会议室', 10, '212', '投影仪，电脑', 'available', '2025-11-09 17:59:15');
INSERT INTO `meeting_room` VALUES (3, 'ddddd', 333, '4楼402', '投影仪、音响设备、茶水服务', 'available', '2025-11-16 15:43:59');

-- ----------------------------
-- Table structure for notice
-- ----------------------------
DROP TABLE IF EXISTS `notice`;
CREATE TABLE `notice`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '公告ID',
  `title` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '公告标题',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '公告内容',
  `admin_id` int NOT NULL COMMENT '发布管理员ID（关联user表）',
  `publish_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '发布时间',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态（1：显示；0：隐藏）',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `admin_id`(`admin_id` ASC) USING BTREE,
  CONSTRAINT `notice_ibfk_1` FOREIGN KEY (`admin_id`) REFERENCES `user` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '公告表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of notice
-- ----------------------------
INSERT INTO `notice` VALUES (1, '方法', '哈哈哈哈哈哈哈', 1, '2025-11-16 15:34:00', 1);

-- ----------------------------
-- Table structure for reservation
-- ----------------------------
DROP TABLE IF EXISTS `reservation`;
CREATE TABLE `reservation`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `room_id` int NOT NULL,
  `start_time` datetime NOT NULL,
  `end_time` datetime NOT NULL,
  `purpose` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `status` enum('pending','approved','cancelled') CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT 'pending',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `user_id`(`user_id` ASC) USING BTREE,
  INDEX `room_id`(`room_id` ASC) USING BTREE,
  CONSTRAINT `reservation_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `reservation_ibfk_2` FOREIGN KEY (`room_id`) REFERENCES `meeting_room` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 16 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of reservation
-- ----------------------------
INSERT INTO `reservation` VALUES (1, 2, 1, '2025-11-13 15:36:00', '2025-11-13 17:36:00', '探讨', 'approved', '2025-11-09 15:36:33');
INSERT INTO `reservation` VALUES (2, 2, 1, '2025-11-13 15:36:00', '2025-11-13 17:36:00', '探讨', 'cancelled', '2025-11-09 15:36:53');
INSERT INTO `reservation` VALUES (3, 2, 1, '2025-11-10 16:14:00', '2025-11-10 18:14:00', 'wuwu1', 'approved', '2025-11-09 16:14:47');
INSERT INTO `reservation` VALUES (4, 2, 1, '2025-11-09 18:56:00', '2025-11-09 19:56:00', 'wu', 'approved', '2025-11-09 16:56:30');
INSERT INTO `reservation` VALUES (5, 2, 1, '2025-11-09 17:16:00', '2025-11-09 18:16:00', 'fff', 'approved', '2025-11-09 17:16:36');
INSERT INTO `reservation` VALUES (6, 2, 1, '2025-11-15 20:17:00', '2025-11-15 22:17:00', '烦烦烦烦烦烦', 'cancelled', '2025-11-09 18:18:06');
INSERT INTO `reservation` VALUES (7, 2, 2, '2025-11-23 20:18:00', '2025-11-23 21:18:00', '哈哈哈哈哈哈', 'cancelled', '2025-11-09 18:18:48');
INSERT INTO `reservation` VALUES (8, 2, 1, '2025-11-10 19:26:00', '2025-11-10 20:27:00', '哈哈哈哈哈哈', 'cancelled', '2025-11-09 18:25:24');
INSERT INTO `reservation` VALUES (9, 2, 1, '2025-11-10 11:31:00', '2025-11-10 12:29:00', 'hhhhhhhhhh', 'approved', '2025-11-10 11:29:39');
INSERT INTO `reservation` VALUES (10, 2, 1, '2025-11-20 19:27:00', '2025-11-20 21:29:00', 'ffffffff', 'cancelled', '2025-11-10 16:24:57');
INSERT INTO `reservation` VALUES (11, 2, 1, '2025-11-16 17:05:00', '2025-11-16 18:05:00', '烦烦烦方法', 'approved', '2025-11-16 15:03:19');
INSERT INTO `reservation` VALUES (12, 2, 1, '2025-11-22 08:00:00', '2025-11-22 10:00:00', '嘎嘎嘎嘎跟', 'approved', '2025-11-16 15:31:51');
INSERT INTO `reservation` VALUES (13, 2, 1, '2025-11-20 14:00:00', '2025-11-20 16:00:00', '测试用例1', 'approved', '2025-11-16 16:05:34');
INSERT INTO `reservation` VALUES (14, 2, 1, '2025-11-17 10:00:00', '2025-11-17 12:00:00', '测试用例2', 'approved', '2025-11-16 16:14:20');
INSERT INTO `reservation` VALUES (15, 2, 1, '2025-11-17 08:00:00', '2025-11-17 10:00:00', '测试用例3', 'approved', '2025-11-16 16:23:25');

-- ----------------------------
-- Table structure for user
-- ----------------------------
DROP TABLE IF EXISTS `user`;
CREATE TABLE `user`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `password` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `role` enum('user','admin') CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'user',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `username`(`username` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 6 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of user
-- ----------------------------
INSERT INTO `user` VALUES (1, 'admin', 'admin123', 'admin');
INSERT INTO `user` VALUES (2, 'user01', 'user123', 'user');
INSERT INTO `user` VALUES (3, 'user02', 'user123', 'user');
INSERT INTO `user` VALUES (4, 'user03', 'user123', 'user');
INSERT INTO `user` VALUES (5, 'user04', 'user123', 'user');

SET FOREIGN_KEY_CHECKS = 1;
