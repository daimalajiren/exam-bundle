-- 修复已导入数据的中文乱码(在 Windows 下请用:
--   mysql --host=127.0.0.1 --user=exam --password=123456 --default-character-set=utf8mb4 < fix-encoding.sql
SET NAMES utf8mb4;
USE exam;

-- 初始账号姓名
UPDATE teacher SET tfullname='系统管理员' WHERE tname='admin';
UPDATE teacher SET tfullname='王老师'     WHERE tname='t001';
UPDATE teacher SET tfullname='李老师'     WHERE tname='t002';

-- 系统配置说明
UPDATE sys_config SET note='列表每页显示记录数' WHERE name='pagesize';
UPDATE sys_config SET note='允许手动开启考试的时间偏差(分钟)' WHERE name='timegap';
UPDATE sys_config SET note='上传文件最小字节数(小于此值拒绝)' WHERE name='minfilesize';
UPDATE sys_config SET note='上传文件最大字节数(大于此值拒绝)' WHERE name='maxfilesize';
UPDATE sys_config SET note='教师是否可清理/删除考试(true/false)' WHERE name='candelete';
UPDATE sys_config SET note='自动开启考试定时检查间隔(秒)' WHERE name='interval';

-- 若其它表也有“UTF-8 字节被按 GBK 误读”的双重编码乱码，可用下面方式恢复
-- (执行前务必先备份；含 '?' 的数据无法恢复)
-- UPDATE exam    SET ename = CONVERT(CAST(CONVERT(ename USING gbk) AS BINARY) USING utf8mb4)   WHERE ename    <> '';
-- UPDATE student SET sname = CONVERT(CAST(CONVERT(sname USING gbk) AS BINARY) USING utf8mb4)   WHERE sname    <> '';
-- UPDATE student SET sclass= CONVERT(CAST(CONVERT(sclass USING gbk) AS BINARY) USING utf8mb4)  WHERE sclass   <> '';
-- UPDATE notice  SET content=CONVERT(CAST(CONVERT(content USING gbk) AS BINARY) USING utf8mb4) WHERE content  <> '';
