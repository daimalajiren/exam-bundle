package cn.itcast.demo.pojo.entity;

import lombok.Data;

@Data
public class paperQuestion {
private Integer id;
private Integer paperId;
private Integer questionId;
private Integer score;
private Integer sort;
}
