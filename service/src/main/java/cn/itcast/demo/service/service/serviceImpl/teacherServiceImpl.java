package cn.itcast.demo.service.service.serviceImpl;

import cn.itcast.demo.examcommon.result.PageResult;
import cn.itcast.demo.pojo.entity.*;
import cn.itcast.demo.service.mapper.teacherMapper;
import cn.itcast.demo.service.service.teacherService;
import com.github.pagehelper.Page;
import com.github.pagehelper.PageHelper;
import org.springframework.beans.factory.annotation.Autowired;

import java.time.LocalDateTime;
import java.util.List;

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

    @Override
    public Object queryPaper(Paper paper) {
        return teacherMapper.queryPaper(paper);
    }

    @Override
    public Object queryQuestion(Question question) {
        return teacherMapper.queryQuestion(question);
    }

    @Override
    public PageResult queryAllExam() {
        PageResult pageResult = new PageResult();
        PageHelper.startPage(1, 10);
        List<exam> exams = teacherMapper.queryAllExam();
        Page page = (Page) exams;
        pageResult.setTotal(page.getTotal());
        pageResult.setRows(page.getResult());
        return pageResult;
    }

    @Override
    public PageResult queryAllPaper() {
        PageResult pageResult = new PageResult();
        PageHelper.startPage(1, 10);
        List<Paper> papers = teacherMapper.queryAllPaper();
        Page page = (Page) papers;
        pageResult.setTotal(page.getTotal());
        pageResult.setRows(page.getResult());
        return pageResult;
    }

    @Override
    public PageResult queryAllQuestion() {
        PageResult pageResult = new PageResult();
        PageHelper.startPage(1, 10);
        List<Question> questions = teacherMapper.queryAllQuestion();
        Page page = (Page) questions;
        pageResult.setTotal(page.getTotal());
        pageResult.setRows(page.getResult());
        return pageResult;
    }

    @Override
    public PageResult queryExamAllPaper(exam exam) {
        PageResult pageResult = new PageResult();
        PageHelper.startPage(1, 10);
        List<Paper> papers = teacherMapper.queryExamAllPaper(exam);
        Page page = (Page) papers;
        pageResult.setTotal(page.getTotal());
        pageResult.setRows(page.getResult());
        return pageResult;
    }

    @Override
    public PageResult queryPaperAllQuestion(Paper paper) {
        PageResult pageResult = new PageResult();
        PageHelper.startPage(1, 10);
        List<Question> questions = teacherMapper.queryPaperAllQuestion(paper);
        Page page = (Page) questions;
        pageResult.setTotal(page.getTotal());
        pageResult.setRows(page.getResult());
        return pageResult;
    }

    @Override
    public PageResult queryTeacherAllExam(int id) {
        PageResult pageResult = new PageResult();
        PageHelper.startPage(1, 10);
        List<exam> exams = teacherMapper.queryTeacherAllExam(id);
        Page page = (Page) exams;
        pageResult.setTotal(page.getTotal());
        pageResult.setRows(page.getResult());
        return pageResult;
    }

    @Override
    public PageResult queryTeacherAllPaper(int id) {
        PageResult pageResult = new PageResult();
        PageHelper.startPage(1, 10);
        List<Paper> papers = teacherMapper.queryTeacherAllPaper(id);
        Page page = (Page) papers;
        pageResult.setTotal(page.getTotal());
        pageResult.setRows(page.getResult());
        return pageResult;
    }
//添加学生
    @Override
    public void addStudent(student student) {
        teacherMapper.addStudent(student);

    }

}
