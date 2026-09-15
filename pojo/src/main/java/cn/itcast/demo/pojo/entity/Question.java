package cn.itcast.demo.pojo.entity;

import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Question {
    private Integer id;
    private String content;//文本
    private String optionA;
    private String optionB;
    private String optionC;
    private String optionD;
    private String answer;
    private Integer score;
    private Integer difficulty;
    private String analysis;//解析
    private String creator;
    private LocalDateTime createTime;
    private LocalDateTime updateTime;
    private LocalDateTime deleteTime;
    private Integer status;
    //@Version  乐观锁注解
    private Integer version;
    private String remark;
}
