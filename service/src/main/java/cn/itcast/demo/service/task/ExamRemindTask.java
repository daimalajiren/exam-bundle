package cn.itcast.demo.service.task;

import cn.itcast.demo.service.service.teacherService;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Component
@Slf4j
public class ExamRemindTask {
    @Autowired
    private teacherService teacherService;
    // 每30秒执行一次

    @Scheduled(fixedRate = 30000)
    public void examRemind() {
        log.info("定时扫描，看是否需要发送通知");
        teacherService.publishExamRemainingTime();
        teacherService.endExam();
        teacherService.publishExamTenMinutesBefore();
    }
}
