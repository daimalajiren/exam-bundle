package cn.itcast.demo.pojo.entity;

import lombok.Data;

import java.time.LocalDateTime;
import java.util.List;
@Data
public class Paper {
    private Integer id;
    private String name;
    private String description;
    private LocalDateTime createTime;
    private LocalDateTime updateTime;
    private LocalDateTime  deleteTime;
    private Integer status;
    private Integer totalScore;
    private  Integer courseId;
    //private List<Integer> questionIds;  //题目排序表
}
