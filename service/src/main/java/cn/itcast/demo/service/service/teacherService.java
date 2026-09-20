package cn.itcast.demo.service.service;

import cn.itcast.demo.examcommon.result.PageResult;
import cn.itcast.demo.pojo.entity.*;
import org.springframework.stereotype.Service;


public interface teacherService {
    // 新建考试
    void newExam();

//编辑考试
    void editExam(exam exam);
}
