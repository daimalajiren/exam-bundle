package cn.itcast.demo.pojo.entity;

import lombok.Data;

import java.time.LocalDateTime;
@Data
public class exam {
    private Integer id;
    private String name;
    private String teacher;
    private Integer teacherId;
    private Integer courseId;
    private Integer classId;
    private LocalDateTime startTime;
    private LocalDateTime endTime;
    private String location;
    private String remark;//描述，评价
    private String status;
    private LocalDateTime createTime;
    private LocalDateTime updateTime;
    private LocalDateTime deleteTime;
    private Integer duration;//考试时长
    private Integer totalScore;
    private Integer showAnswer;//是否显示答案
    private Integer antiCheat;//是否开启作弊检测
    private Integer remind_15;//考试剩余15分钟提醒 0未提醒 1已提醒
    private Integer before_10;//考试开始前10分钟提醒 0未提醒 1已提醒
}
