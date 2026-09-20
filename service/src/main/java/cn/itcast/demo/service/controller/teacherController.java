package cn.itcast.demo.service.controller;

import cn.itcast.demo.examcommon.result.PageResult;
import cn.itcast.demo.examcommon.result.Result;
import cn.itcast.demo.pojo.entity.*;
import cn.itcast.demo.service.service.teacherService;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.PostMapping;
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
    public Result newExam(){
        log.info("新建考试");
        teacherService.newExam();
        return Result.success();
    }
    //2、编辑考试
    @PostMapping("editExam")
    public Result editExam(exam exam){
    log.info("编辑考试");
    teacherService.editExam(exam);
    return Result.success();
    }



}
