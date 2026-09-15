package cn.itcast.demo.service.controller;

import cn.itcast.demo.examcommon.result.Result;
import cn.itcast.demo.pojo.entity.Paper;
import cn.itcast.demo.pojo.entity.Question;
import cn.itcast.demo.pojo.entity.exam;
import cn.itcast.demo.pojo.entity.paperQuestion;
import cn.itcast.demo.service.service.teacherService;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;



@RestController
@RequestMapping("/teacher")
@Slf4j
public class teacherController {
    @Autowired
    private teacherService teacherService;
//考前管理
//1.新建考试
@PutMapping("/newExam")
    public Result newExam(exam exam){
        log.info("新建考试");
        teacherService.newExam(exam);
        return Result.success();
    }
    //2.新建试卷
    @PutMapping("/newPaper")
    public Result newPaper(Paper paper){
        log.info("新建试卷");
        teacherService.newPaper(paper);
        return Result.success();
    }
    //3.给paper添加question
    @PutMapping("/addQuestion")
    public Result addQuestion(paperQuestion paperQuestion){
        log.info("给paper添加question");
        teacherService.addQuestion(paperQuestion);
        return Result.success();
    }
    //4.新建题目
    @PutMapping("/newQuestion")
    public Result newQuestion(Question question){
        log.info("新建题目");
        teacherService.newQuestion(question);
        return Result.success();
    }
    //5.开启考试
    @PutMapping("/startExam")
    public Result startExam(exam exam){
        log.info("开启考试");
        teacherService.startExam(exam.getId());
        return Result.success();
    }

    //6.关闭考试
    @PutMapping("/closeExam")
    public Result closeExam(exam exam){
        log.info("关闭考试");
        teacherService.closeExam(exam.getId());
        return Result.success();
    }
    //7.删除考试
    @PutMapping("/deleteExam")
    public Result deleteExam(exam exam){
        log.info("删除考试");
        teacherService.deleteExam(exam.getId());
        return Result.success();
    }
    //8.删除试卷
    @PutMapping("/deletePaper")
    public Result deletePaper(Paper paper){
        log.info("删除试卷");
        teacherService.deletePaper(paper.getId());
        return Result.success();
    }
    //9.删除题目
    @PutMapping("/deleteQuestion")
    public Result deleteQuestion(Question question){
        log.info("删除题目");
        teacherService.deleteQuestion(question.getId());
        return Result.success();
    }
    //10.修改考试
    @PutMapping("/updateExam")
    public Result updateExam(exam exam){
        log.info("修改考试");
        teacherService.updateExam(exam);
        return Result.success();
    }
    //11.修改试卷
    @PutMapping("/updatePaper")
    public Result updatePaper(Paper paper){
        log.info("修改试卷");
        teacherService.updatePaper(paper);
        return Result.success();
    }
    //12.修改题目
    @PutMapping("/updateQuestion")
    public Result updateQuestion(Question question){
        log.info("修改题目");
        teacherService.updateQuestion(question);
        return Result.success();
    }
    //13.查询考试
    @PutMapping("/queryExam")
    public Result queryExam(exam exam){
        log.info("查询考试");
        return Result.success(teacherService.queryExam(exam));
    }
    //14.查询试卷
    @PutMapping("/queryPaper")
    public Result queryPaper(Paper paper){
        log.info("查询试卷");
        return Result.success(teacherService.queryPaper(paper));
    }
    //15.查询题目
    @PutMapping("/queryQuestion")
    public Result queryQuestion(Question question){
        log.info("查询题目");
        return Result.success(teacherService.queryQuestion(question));
    }
    //16.查询所有考试
    @PutMapping("/queryAllExam")
    public Result queryAllExam(){
        log.info("查询所有考试");
        return Result.success(teacherService.queryAllExam());
    }
    //17.查询所有试卷
    @PutMapping("/queryAllPaper")
    public Result queryAllPaper(){
        log.info("查询所有试卷");
        return Result.success(teacherService.queryAllPaper());
    }
    //18.查询所有题目
    @PutMapping("/queryAllQuestion")
    public Result queryAllQuestion(){
        log.info("查询所有题目");
        return Result.success(teacherService.queryAllQuestion());
    }
    //19.查询某个考试的所有试卷
    @PutMapping("/queryExamAllPaper")
    public Result queryExamAllPaper(exam exam){
        log.info("查询某个考试的所有试卷");
        return Result.success(teacherService.queryExamAllPaper(exam));
    }
    //20.查询某个试卷的所有题目
    @PutMapping("/queryPaperAllQuestion")
    public Result queryPaperAllQuestion(Paper paper){
        log.info("查询某个试卷的所有题目");
        return Result.success(teacherService.queryPaperAllQuestion(paper));
    }
    //21.查询某个考试的所有题目
    @PutMapping("/queryExamAllQuestion")
    public Result queryExamAllQuestion(exam exam){
        log.info("查询某个考试的所有题目");
        return Result.success(teacherService.queryExamAllQuestion(exam));
    }
    //22.查询某个教师的所有考试
    @PutMapping("/queryTeacherAllExam")
    public Result queryTeacherAllExam(exam exam){
        log.info("查询某个教师的所有考试");
        return Result.success(teacherService.queryTeacherAllExam(exam));
    }
    //23.查询某个教师的所有试卷
    @PutMapping("/queryTeacherAllPaper")
    public Result queryTeacherAllPaper(Paper paper){
        log.info("查询某个教师的所有试卷");
        return Result.success(teacherService.queryTeacherAllPaper(paper));
    }
    //24.查询某个教师的所有题目
    @PutMapping("/queryTeacherAllQuestion")
    public Result queryTeacherAllQuestion(Question question){
        log.info("查询某个教师的所有题目");
        return Result.success(teacherService.queryTeacherAllQuestion(question));
    }

}
