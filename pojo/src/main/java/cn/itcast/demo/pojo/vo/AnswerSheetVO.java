package cn.itcast.demo.pojo.vo;

import com.alibaba.excel.annotation.ExcelProperty;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class AnswerSheetVO {
    @ExcelProperty("学生ID")
    private Integer studentId;
    @ExcelProperty("学生姓名")
    private String studentName;
    @ExcelProperty("题目ID")
    private Integer questionId;
    @ExcelProperty("题目内容")
    private String title;
    @ExcelProperty("学生作答")
    private String studentAnswer;
    @ExcelProperty("标准答案")
    private String rightAnswer;
    @ExcelProperty("本题得分")
    private Integer score;
}
