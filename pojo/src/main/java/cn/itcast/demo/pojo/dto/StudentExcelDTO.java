package cn.itcast.demo.pojo.dto;

import com.alibaba.excel.annotation.ExcelProperty;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class StudentExcelDTO {
    // 学号
    @ExcelProperty("studentId(学号)")
    private Integer studentId;
}
