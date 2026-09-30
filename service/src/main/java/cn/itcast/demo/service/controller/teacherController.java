package cn.itcast.demo.service.controller;

import cn.itcast.demo.examcommon.result.PageResult;
import cn.itcast.demo.examcommon.result.Result;
import cn.itcast.demo.pojo.entity.*;
import cn.itcast.demo.service.service.teacherService;
import jakarta.servlet.http.HttpServletResponse;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDateTime;


@RestController
@RequestMapping("/teacher")
@Slf4j
public class teacherController {
    @Autowired
    private teacherService teacherService;
//考前管理
//1.新建考试
@PutMapping("/newExam")
    public Result newExam(){
        log.info("新建考试");
        teacherService.newExam();
        return Result.success();
    }
    //2、编辑考试
    //（1）上传试卷
    @PostMapping("/uploadPaper")
    public Result uploadPaper(@RequestParam("file") MultipartFile file, @RequestParam("examId") Integer examId){
        log.info("上传试卷");
        String fileName = file.getOriginalFilename(); // 获取文件名
        if(!fileName.endsWith(".xlsx")) {
            return Result.error("文件格式错误, 请上传xlsx格式的文件");
        }
        else {
            teacherService.uploadPaper(file, examId);
        }

        return Result.success("上传成功");
    }
    //（2）添加一个学生

    @PostMapping("/addStudent")
    public Result addStudent(@RequestParam("examId") Integer examId, @RequestParam("studentId") Integer studentId){
        log.info("添加学生");
        teacherService.addStudent(examId, studentId);
        return Result.success();
    }

    //（3）Excel批量添加学生
    @PostMapping("/addStudents")
    public Result addStudents(@RequestParam("file") MultipartFile file, @RequestParam("examId") Integer examId){
        log.info("Excel批量添加学生");
        String fileName = file.getOriginalFilename();
        if(!fileName.endsWith(".xlsx")) {
            return Result.error("文件格式错误, 请上传xlsx格式的文件");
        }
        else {
            teacherService.addStudents(file, examId);
        }
        return Result.success();
    }
    //自动开启考试（定时任务）
    //（4）开启考试
    @PutMapping("/startExam")

    public Result startExam(@RequestParam("examId") Integer examId){
        log.info("开启考试");
        teacherService.startExam(examId);
        return Result.success();
    }
//考中管理

//1、查看考试
//(1)、查看多少人交卷
@GetMapping("/submitCount")
    public Result submitCount(@RequestParam("examId") Integer examId){
        log.info("查看多少人交卷");
        int count = teacherService.submitCount(examId);
        return Result.success(count);
    }
    //(2)、查看考试剩余时间
    @GetMapping("/remainingTime")
    public Result remainingTime(@RequestParam("examId") Integer examId){
        log.info("查看考试剩余时间");
        LocalDateTime remainingTime = teacherService.remainingTime(examId);
        return Result.success(remainingTime);
    }
    //(3)、某个题目完成率
    @GetMapping("/questionCompletionRate")

    public Result questionCompletionRate(@RequestParam("examId") Integer examId,
                                         @RequestParam("questionId") Integer questionId){
        log.info("查看题目完成率");
        double rate = teacherService.questionCompletionRate(examId,questionId);
        return Result.success(rate);
    }
    //(4)、某个非主观题正确率
    @GetMapping("/nonSubjectiveQuestionCorrectRate")
    public Result nonSubjectiveQuestionCorrectRate(@RequestParam("examId") Integer examId,
                                                   @RequestParam("questionId") Integer questionId){
        log.info("查看非主观题正确率");
        double rate = teacherService.nonSubjectiveQuestionCorrectRate(examId,questionId);
        return Result.success(rate);
    }

    //2、管理学生

    //(1)



    //3、管理通知
    //(1)、发布考试剩余最后十五分钟
    @PutMapping("/publishExamRemainingTime")
    public Result publishExamRemainingTime(){
        log.info("发布考试剩余最后十五分钟");
        teacherService.publishExamRemainingTime();
        return Result.success();
    }
    //（2）、考前十分钟提醒
    @PutMapping("/publishExamTenMinutesBefore")

    public Result publishExamTenMinutesBefore(){
        log.info("考前十分钟提醒");
        teacherService.publishExamTenMinutesBefore();
        return Result.success();
    }
//解除锁定ip
    @PutMapping("/unlockIp")
    public Result unlockIp(@RequestParam("studentId") Integer studentId,
                           @RequestParam("examId") Integer examId){
        log.info("解除锁定ip");
        teacherService.unlockIp(studentId, examId);
        return Result.success();
    }
    //结束考试
    @PutMapping("/endExam")
    public Result endExam(){
        log.info("结束考试");
        teacherService.endExam();
        return Result.success();
    }

    //考后管理
    //1、下载答卷
    @GetMapping("/downloadAnswerSheet")
    public void downloadAnswerSheet(@RequestParam("examId") Integer examId
    , @RequestParam("studentId") Integer studentId, HttpServletResponse response){
        log.info("下载答卷");
        teacherService.downloadAnswerSheet(examId, studentId, response);

    }
//2、清理考试
    @DeleteMapping("/cleanExam")
    public Result cleanExam(@RequestParam("examId") Integer examId){
        log.info("清理考试");
        teacherService.cleanExam(examId);
        return Result.success();
    }
}
