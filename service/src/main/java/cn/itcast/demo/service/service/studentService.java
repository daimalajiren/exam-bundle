package cn.itcast.demo.service.service;

import cn.itcast.demo.pojo.vo.studentExamListVO;
import org.springframework.stereotype.Service;


public interface studentService {
    // 查询当前学生考试数量
    studentExamListVO examCount();
}
