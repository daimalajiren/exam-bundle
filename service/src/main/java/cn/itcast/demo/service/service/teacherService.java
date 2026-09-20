package cn.itcast.demo.service.service;

import cn.itcast.demo.examcommon.result.PageResult;
import cn.itcast.demo.pojo.entity.*;
import org.springframework.stereotype.Service;

@Service
public interface teacherService {
    // 新建考试
    void newExam(exam exam);

    // 新建试卷
    void newPaper(Paper paper);

    //给paper添加question
    void addQuestion(paperQuestion paperQuestion);

    void newQuestion(Question question);

    void startExam(Integer id);

    void closeExam(Integer id);

    void deleteExam(Integer id);

    void deletePaper(Integer id);

    void deleteQuestion(Integer id);

    void updateExam(exam exam);

    void updatePaper(Paper paper);

    void updateQuestion(Question question);

    Object queryExam(exam exam);

    Object queryPaper(Paper paper);

    Object queryQuestion(Question question);

    PageResult queryAllExam();

    PageResult queryAllPaper();

    PageResult queryAllQuestion();

    PageResult queryExamAllPaper(exam exam);

    PageResult queryPaperAllQuestion(Paper paper);

    PageResult queryTeacherAllExam(int id);

    PageResult queryTeacherAllPaper(int id);

    void addStudent(student student);
}
