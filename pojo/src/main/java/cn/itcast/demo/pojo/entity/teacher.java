package cn.itcast.demo.pojo.entity;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class teacher {
    private int id;
    private String name;
    private String sex;
    private String subject;
    private String phone;
    private String email;
}
