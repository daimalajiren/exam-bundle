package cn.itcast.demo.service.service.serviceImpl;

import cn.itcast.demo.examcommon.result.PageResult;
import cn.itcast.demo.pojo.entity.*;
import cn.itcast.demo.service.mapper.teacherMapper;
import cn.itcast.demo.service.service.teacherService;
import com.github.pagehelper.Page;
import com.github.pagehelper.PageHelper;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;
@Slf4j
@Service
public class teacherServiceImpl implements teacherService {
    @Autowired
    private teacherMapper teacherMapper;
// 新建考试
    @Override
    public void newExam() {

        teacherMapper.newExam();
        log.info("新建考试");
    }
// 编辑考试
    @Override
    public void editExam(exam exam) {
        teacherMapper.editExam(exam);
        log.info("编辑考试");
    }


}
