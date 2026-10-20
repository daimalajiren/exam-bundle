package cn.itcast.demo.pojo.vo;

import cn.itcast.demo.pojo.entity.exam;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class studentExamListVO {
    List<exam> notBeginExam;
    List<exam> beginExam;
}
