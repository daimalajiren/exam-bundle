-- ============================================================
-- 上机考试管理系统 数据库初始化脚本 (MySQL 5.x)
-- 默认连接: 主机 192.168.100.128, 库 exam, 用户 exam / 123456
-- 用法: mysql -h192.168.100.128 -uroot -p < init-db.sql
-- ============================================================
CREATE DATABASE IF NOT EXISTS exam DEFAULT CHARACTER SET utf8 COLLATE utf8_general_ci;
USE exam;
SET NAMES utf8mb4;

-- 应用专用账号（可按需改成你的口令）
CREATE USER IF NOT EXISTS 'exam'@'localhost' IDENTIFIED BY '123456';
CREATE USER IF NOT EXISTS 'exam'@'%' IDENTIFIED BY '123456';
GRANT ALL PRIVILEGES ON exam.* TO 'exam'@'localhost';
GRANT ALL PRIVILEGES ON exam.* TO 'exam'@'%';
FLUSH PRIVILEGES;

-- ---------------- 教师/管理员账号表 ----------------
DROP TABLE IF EXISTS teacher;
CREATE TABLE teacher (
  id        INT NOT NULL AUTO_INCREMENT,
  tname     VARCHAR(20) NOT NULL COMMENT '登录名',
  tpass     VARCHAR(40) NOT NULL COMMENT '口令(MD5十六进制)',
  tfullname VARCHAR(12) DEFAULT NULL COMMENT '姓名',
  tadmin    TINYINT(1) NOT NULL DEFAULT 0 COMMENT '是否管理员 1是0否',
  PRIMARY KEY (id),
  UNIQUE KEY uk_teacher_tname (tname)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='教师/管理员账号';

-- ---------------- 考试表 ----------------
DROP TABLE IF EXISTS exam;
CREATE TABLE exam (
  id          INT NOT NULL AUTO_INCREMENT,
  ecreator    INT NOT NULL COMMENT '创建教师id',
  ename       VARCHAR(40) NOT NULL COMMENT '考试名称',
  epaper      VARCHAR(255) DEFAULT NULL COMMENT '试卷文件名(相对 paper/考试id/)',
  etype       VARCHAR(45) DEFAULT NULL COMMENT '考试类型(扩展用)',
  etime       DATETIME NOT NULL COMMENT '计划开始时间',
  eautostart  TINYINT(1) NOT NULL DEFAULT 0 COMMENT '是否自动开始',
  eactive     TINYINT(1) NOT NULL DEFAULT 0 COMMENT '是否已开启(考中)',
  estarttime  DATETIME DEFAULT NULL COMMENT '实际开启时间',
  efinish     TINYINT(1) NOT NULL DEFAULT 0 COMMENT '是否已结束(考后)',
  earchived   TINYINT(1) NOT NULL DEFAULT 0 COMMENT '是否已打包下载(归档)',
  ecleared    TINYINT(1) NOT NULL DEFAULT 0 COMMENT '是否已清理数据',
  ctime       DATETIME DEFAULT NULL COMMENT '创建时间',
  PRIMARY KEY (id),
  KEY idx_exam_ecreator (ecreator),
  KEY idx_exam_etime (etime)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='考试';

-- ---------------- 学生名单表(按考试存放) ----------------
DROP TABLE IF EXISTS student;
CREATE TABLE student (
  id     INT NOT NULL AUTO_INCREMENT,
  sno    VARCHAR(12) NOT NULL COMMENT '学号',
  sname  VARCHAR(12) NOT NULL COMMENT '姓名',
  sclass VARCHAR(20) DEFAULT NULL COMMENT '班级',
  eid    INT NOT NULL COMMENT '所属考试id',
  PRIMARY KEY (id),
  UNIQUE KEY uk_student_eid_sno (eid, sno),
  KEY idx_student_eid (eid)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='学生名单';

-- ---------------- IP绑定表(登录锁定) ----------------
DROP TABLE IF EXISTS binding;
CREATE TABLE binding (
  id    INT NOT NULL AUTO_INCREMENT,
  eid   INT NOT NULL,
  sid   INT NOT NULL,
  ip    VARCHAR(40) NOT NULL COMMENT '学生登录ip',
  btime DATETIME DEFAULT NULL COMMENT '绑定时间',
  PRIMARY KEY (id),
  KEY idx_binding_eid (eid),
  KEY idx_binding_sid (sid),
  KEY idx_binding_eid_ip (eid, ip)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='学生登录IP绑定';

-- ---------------- 提交记录表 ----------------
DROP TABLE IF EXISTS submit;
CREATE TABLE submit (
  id    INT NOT NULL AUTO_INCREMENT,
  eid   INT NOT NULL,
  sid   INT NOT NULL,
  stime DATETIME NOT NULL COMMENT '最后提交时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_submit_eid_sid (eid, sid),
  KEY idx_submit_eid (eid)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='提交记录(每人每考一条,保留最后时间)';

-- ---------------- 通知表 ----------------
DROP TABLE IF EXISTS notice;
CREATE TABLE notice (
  id      INT NOT NULL AUTO_INCREMENT,
  eid     INT NOT NULL,
  content VARCHAR(255) NOT NULL COMMENT '通知内容',
  ntime   DATETIME DEFAULT NULL COMMENT '发布时间',
  PRIMARY KEY (id),
  KEY idx_notice_eid (eid)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='考试通知';

-- ---------------- 系统配置表 ----------------
DROP TABLE IF EXISTS sys_config;
CREATE TABLE sys_config (
  name  VARCHAR(40) NOT NULL COMMENT '配置名',
  value VARCHAR(200) DEFAULT NULL COMMENT '配置值',
  note  VARCHAR(200) DEFAULT NULL COMMENT '说明',
  PRIMARY KEY (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='系统全局配置';

-- ---------------- 初始数据 ----------------
-- 管理员 admin/admin123 ; 示例教师 t001/123456  t002/123456
INSERT INTO teacher (tname, tpass, tfullname, tadmin) VALUES
 ('admin', MD5('admin123'), '系统管理员', 1),
 ('t001',  MD5('123456'),   '王老师',     0),
 ('t002',  MD5('123456'),   '李老师',     0);

INSERT INTO sys_config (name, value, note) VALUES
 ('pagesize',    '30',    '列表每页显示记录数'),
 ('timegap',     '15',    '允许手动开启考试的时间偏差(分钟)'),
 ('minfilesize', '1',     '上传文件最小字节数(小于此值拒绝)'),
 ('maxfilesize', '10485760','上传文件最大字节数(大于此值拒绝)'),
 ('candelete',   'true',  '教师是否可清理/删除考试(true/false)'),
 ('interval',    '20',    '自动开启考试定时检查间隔(秒)');
