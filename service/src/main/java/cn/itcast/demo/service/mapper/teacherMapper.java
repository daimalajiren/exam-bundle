package cn.itcast.demo.service.mapper;

import cn.itcast.demo.pojo.entity.*;
import org.apache.ibatis.annotations.*;

import java.util.List;

@Mapper
public interface teacherMapper {
    // 新建考试
    @Insert("insert into exam default values")
    void newExam();

//编辑考试
    void editExam(exam exam);
}

