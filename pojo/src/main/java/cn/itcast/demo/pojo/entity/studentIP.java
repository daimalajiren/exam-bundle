package cn.itcast.demo.pojo.entity;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class studentIP {
    private String ip;
    private Integer studentId;
    private Integer examId;
    private Integer id;
}
