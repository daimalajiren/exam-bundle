package cn.itcast.demo.service.service.serviceImpl;

import cn.itcast.demo.examcommon.context.BaseContext;
import cn.itcast.demo.pojo.entity.exam;
import cn.itcast.demo.pojo.vo.studentExamListVO;
import cn.itcast.demo.service.mapper.studentMapper;
import cn.itcast.demo.service.service.studentService;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@Slf4j
public class studentServiceImpl implements studentService{
    @Autowired
    private studentMapper studentMapper;
    @Override
    public studentExamListVO examCount() {
        log.info("查看考试数量");
        Long studentId = BaseContext.getCurrentId();
        studentExamListVO studentExamListVO = new studentExamListVO();
        List<exam> notBeginExam = studentMapper.notbeginExam(studentId);
        List<exam> beginExam = studentMapper.beginExam(studentId);
        studentExamListVO.setNotBeginExam(notBeginExam);
        studentExamListVO.setBeginExam(beginExam);
        return studentExamListVO;
    }
}
