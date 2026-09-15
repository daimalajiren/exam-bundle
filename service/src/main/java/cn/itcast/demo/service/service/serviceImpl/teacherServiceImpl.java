package cn.itcast.demo.service.service.serviceImpl;

import cn.itcast.demo.pojo.entity.Paper;
import cn.itcast.demo.pojo.entity.Question;
import cn.itcast.demo.pojo.entity.exam;
import cn.itcast.demo.pojo.entity.paperQuestion;
import cn.itcast.demo.service.mapper.teacherMapper;
import cn.itcast.demo.service.service.teacherService;
import org.springframework.beans.factory.annotation.Autowired;

import java.time.LocalDateTime;

public class teacherServiceImpl implements teacherService {
    @Autowired
    private teacherMapper teacherMapper;
// 新建考试
    @Override
    public void newExam(exam exam) {
        LocalDateTime now = LocalDateTime.now();
        exam.setCreateTime(now);
        teacherMapper.newExam(exam);
    }

    @Override
    public void newPaper(Paper paper) {
        LocalDateTime now = LocalDateTime.now();
        paper.setCreateTime(now);
        teacherMapper.newPaper(paper);
    }

    @Override
    public void addQuestion(paperQuestion paperQuestion) {
        teacherMapper.addQuestion(paperQuestion);
    }

    @Override
    public void newQuestion(Question question) {
       teacherMapper.newQuestion(question);
    }

    @Override
    public void startExam(Integer id) {
        teacherMapper.startExam(id);
    }

    @Override
    public void closeExam(Integer id) {
        teacherMapper.closeExam(id);
    }

    @Override
    public void deleteExam(Integer id) {
        teacherMapper.deleteExam(id);
    }

    @Override
    public void deletePaper(Integer id) {
        teacherMapper.deletePaperQuestion(id);
        teacherMapper.deletePaper(id);
    }

    @Override
    public void deleteQuestion(Integer id) {
        teacherMapper.deleteQuestion(id);
        teacherMapper.deletePaperQuestionByQuestionId(id);
    }

    @Override
    public void updateExam(exam exam) {
        exam.setUpdateTime(LocalDateTime.now());
        teacherMapper.updateExam(exam);
    }

    @Override
    public void updatePaper(Paper paper) {
        paper.setUpdateTime(LocalDateTime.now());
        teacherMapper.updatePaper(paper);
    }

    @Override
    public void updateQuestion(Question question) {
        question.setUpdateTime(LocalDateTime.now());
        teacherMapper.updateQuestion(question);
    }

    @Override
    public Object queryExam(exam exam) {
        return teacherMapper.queryExam(exam);
    }

}
