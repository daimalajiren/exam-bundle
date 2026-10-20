package cn.itcast.demo.pojo.dto;

import com.alibaba.excel.annotation.ExcelProperty;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class QuestionExcelDTO {
    // 题干
    @ExcelProperty("title(题干)")
    private String title;
    // 题型
    @ExcelProperty("type(题型)")
    private Integer type;
    //选项
    @ExcelProperty("options(选项)")
    private String options;
    //答案
    @ExcelProperty("answer(参考答案)")
    private String answer;
    //分值
    @ExcelProperty("score(分值)")
    private Integer score;
    //排序号
    @ExcelProperty("sort(排序号)")
    private Integer sort;
}
