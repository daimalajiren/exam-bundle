package cn.itcast.demo.service.controller;

import cn.itcast.demo.examcommon.result.Result;
import cn.itcast.demo.pojo.vo.studentExamListVO;
import cn.itcast.demo.service.service.studentService;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/student")
@Slf4j
public class studentController {
    @Autowired
    private studentService studentService;
    //考前
    //（1）查看考试数量
    @GetMapping("/examCount")
    public Result<studentExamListVO> examCount(){
        log.info("查看考试数量");
        studentExamListVO studentExamListVO = studentService.examCount();
        return Result.success(studentExamListVO);
    }
    //考中
    //（1）、实时传输答案
    @PostMapping("/realTimeAnswer")
    public Result realTimeAnswer(){
        log.info("实时传输答案");

        return Result.success();
    }



    //（2）、手动交卷（有未完成的题目要提醒）
    //（3）、显示剩余时间

    //考后
}
