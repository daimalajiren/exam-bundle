package cn.itcast.demo.pojo.entity;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@NoArgsConstructor
@Data
@AllArgsConstructor

public class questionStudent {
    private Long id;
    private Integer examId;
    private Integer questionId;
    private Integer studentId;
    private String answer;
    private Integer fullScore;//满分
    private Integer score;//得分
    private Integer status;//0:未提交 1:已提交

}
