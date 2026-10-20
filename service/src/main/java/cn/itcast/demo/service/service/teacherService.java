package cn.itcast.demo.service.service;

import cn.itcast.demo.examcommon.result.PageResult;
import cn.itcast.demo.pojo.entity.*;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDateTime;


public interface teacherService {
    // 新建考试
    void newExam();

//编辑考试
//1、上传试卷
    void uploadPaper(MultipartFile file, Integer examId);
//2、添加学生
    void addStudent(Integer examId, Integer studentId);
//3、开启考试
    void startExam(Integer examId);
//4.excel批量添加学生
    void addStudents(MultipartFile file, Integer examId);
//5.查看多少人交卷
    int submitCount(Integer examId);
//6.查看考试剩余时间
    LocalDateTime remainingTime(Integer examId);
//7.查看题目完成率
    double questionCompletionRate(Integer examId, Integer qusetionId);
//8.查看非主观题正确率
    double nonSubjectiveQuestionCorrectRate(Integer examId, Integer questionId);
//9.发布考试剩余时间
    void publishExamRemainingTime();
//10.考试开始十分钟前提醒
    void publishExamTenMinutesBefore();
//11.解锁ip
    void unlockIp(Integer studentId, Integer examId);
//12.结束考试
    void endExam();
//13.下载答案卷
    void downloadAnswerSheet(Integer examId, Integer studentId, HttpServletResponse response);
//14.清空考试
    void cleanExam(Integer examId);
}
