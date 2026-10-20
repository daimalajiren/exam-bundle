package cn.itcast.demo.pojo.entity;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class Question {
    private Integer id;
    private Integer examId; //所属考试id
    private String title;
    private Integer type;
    private String options;
    private String answer;
    private Integer score;
    private Integer sort;
}
