package cn.itcast.demo.pojo.entity;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class examStudent {
    private Integer id;
    private Integer examId;
    private Integer studentId;
    private Integer score;
    private Integer status; // 0:未提交 1:已提交
}
