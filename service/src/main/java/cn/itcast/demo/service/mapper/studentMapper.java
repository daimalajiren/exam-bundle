package cn.itcast.demo.service.mapper;

import cn.itcast.demo.pojo.entity.exam;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface studentMapper {
    // 查询当前学生未开始的考试
    @Select("SELECT * FROM exam WHERE student_id = #{studentId} AND start_time > NOW() AND status = 0")
    List<exam> notbeginExam(Long studentId);
    // 查询当前学生进行中的考试
    @Select("SELECT * FROM exam WHERE student_id = #{studentId} AND start_time <= NOW() AND status = 1")
    List<exam> beginExam(Long studentId);
}
