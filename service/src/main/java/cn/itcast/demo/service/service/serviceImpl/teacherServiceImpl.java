package cn.itcast.demo.service.service.serviceImpl;

import cn.itcast.demo.examcommon.result.PageResult;
import cn.itcast.demo.pojo.dto.QuestionExcelDTO;
import cn.itcast.demo.pojo.dto.StudentExcelDTO;
import cn.itcast.demo.pojo.entity.*;
import cn.itcast.demo.pojo.vo.AnswerSheetVO;
import cn.itcast.demo.service.mapper.teacherMapper;
import cn.itcast.demo.service.service.teacherService;
import cn.itcast.demo.service.websocket.WebSocketServer;
import com.alibaba.excel.EasyExcel;
import com.alibaba.excel.read.listener.PageReadListener;
import com.github.pagehelper.Page;
import com.github.pagehelper.PageHelper;
import jakarta.servlet.http.HttpServletResponse;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.net.URLEncoder;
import java.time.Duration;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
@Slf4j
@Service
public class teacherServiceImpl implements teacherService {
    @Autowired
    private teacherMapper teacherMapper;
    @Autowired
    private WebSocketServer webSocketServer;
// 新建考试
    @Override
    public void newExam() {

        teacherMapper.newExam();
        log.info("新建考试");
    }
// 编辑考试
// 1、上传试卷
    @Override
    public void uploadPaper(MultipartFile file, Integer examId) {
        log.info("上传试卷");
        List<QuestionExcelDTO> dataList = new ArrayList<>();
        try {
            //读取excel，跳过表头
            EasyExcel.read(file.getInputStream(), QuestionExcelDTO.class,
                            new PageReadListener<QuestionExcelDTO>(dataList::addAll))
                    .sheet()
                    .doRead();
        } catch (Exception e) {
            throw new RuntimeException("Excel读取失败："+e.getMessage());
        }

        // DTO转数据库实体
        List<Question> questionList = new ArrayList<>();
        for (QuestionExcelDTO dto : dataList) {
            Question q = new Question();
            q.setExamId(examId);
            q.setTitle(dto.getTitle());
            q.setType(dto.getType());
            q.setOptions(dto.getOptions());
            q.setAnswer(dto.getAnswer());
            q.setScore(dto.getScore());
            q.setSort(dto.getSort());
            questionList.add(q);
        }
        //批量插入数据库
        teacherMapper.batchInsert(questionList);

    }

    @Override
    public void addStudent(Integer examId, Integer studentId) {
        teacherMapper.addStudent(examId, studentId);
        log.info("添加学生");
    }
// 开启考试
    @Override
    public void startExam(Integer examId) {
        log.info("开启考试");
        LocalDateTime startTime = LocalDateTime.now();

        teacherMapper.startExam(examId,startTime);
    }

    @Override
    public void addStudents(MultipartFile file, Integer examId) {
        log.info("Excel批量添加学生");
        List<StudentExcelDTO> dataList = new ArrayList<>();
        try {
            //读取excel，跳过表头
            EasyExcel.read(file.getInputStream(), StudentExcelDTO.class,
                            new PageReadListener<StudentExcelDTO>(dataList::addAll))
                    .sheet()
                    .doRead();
        } catch (Exception e) {
            throw new RuntimeException("Excel读取失败：" + e.getMessage());
        }

        // DTO转数据库实体
        List<examStudent> studentList = new ArrayList<>();
        for (StudentExcelDTO dto : dataList) {
            examStudent es = new examStudent();
            es.setExamId(examId);
            es.setStudentId(dto.getStudentId());
            studentList.add(es);
        }
        //批量插入数据库
        teacherMapper.batchInsertStudents(studentList);
    }

    @Override
    public int submitCount(Integer examId) {
        int count = teacherMapper.submitCount(examId);
        log.info("交卷人数：" + count);
        return count;
    }

    @Override
    public LocalDateTime remainingTime(Integer examId) {
        int duration = teacherMapper.getExamDuration(examId);
        LocalDateTime startTime = teacherMapper.getExamStartTime(examId);
        return startTime.plusMinutes(duration);
    }

    @Override
    public double questionCompletionRate(Integer examId, Integer qusetionId) {
        int totalStudentInExam = teacherMapper.totalStudentInExam(examId);
        int questionCompletionStudentInExam = teacherMapper.questionCompletionStudentInExam(examId,qusetionId);
        if (totalStudentInExam != 0) {
            return (double) questionCompletionStudentInExam / totalStudentInExam;
        }
        else {
            return 0;
        }
    }

    @Override
    public double nonSubjectiveQuestionCorrectRate(Integer examId, Integer questionId) {
       Long totalScore;
       Long totalCorrectScore;
       int score = teacherMapper.getQuestionScore(questionId);
       int totalStudent = teacherMapper.totalStudentInExam(examId);
       totalScore = (long) totalStudent * score;
       totalCorrectScore = teacherMapper.totalCorrectScore(examId, questionId);
       return (double) totalCorrectScore / totalScore;
    }

    @Override
    public void publishExamRemainingTime() {
        LocalDateTime now = LocalDateTime.now();
        //1、查出进行中且未提醒过的考试
        List<exam> exams = teacherMapper.getOngoingUnremindedExams();
        if (exams == null || exams.isEmpty()) {
            return;
        }
        for (exam e : exams) {
            if (e.getStartTime() == null || e.getDuration() == null) {
                continue;
            }
            //2、计算考试剩余时间
            LocalDateTime endTime = e.getStartTime().plusMinutes(e.getDuration());
            long remainingMinutes = Duration.between(now, endTime).toMinutes();
            //剩余时间在0~15分钟之间才提醒
            if (remainingMinutes <= 0 || remainingMinutes > 15) {
                continue;
            }
            //3、通过WebSocket给该考试的每个学生推送提醒
            List<Integer> studentIds = teacherMapper.getStudentIdsByExam(e.getId());
            for (Integer sid : studentIds) {
                webSocketServer.sendToClient(String.valueOf(sid),
                        "距离考试结束还有" + remainingMinutes + "分钟，请抓紧时间答题！");
            }
            //4、标记已提醒，避免每30秒重复推送
            teacherMapper.markExamReminded(e.getId());
            log.info("考试{}剩余{}分钟，已推送提醒", e.getId(), remainingMinutes);
        }
    }

    @Override
    public void publishExamTenMinutesBefore() {
        LocalDateTime now = LocalDateTime.now();
        //1、查出未开始且未提醒过的考试
        List<exam> exams = teacherMapper.getUpcomingUnremindedExams();
        if (exams == null || exams.isEmpty()) {
            return;
        }
        for (exam e : exams) {
            if (e.getStartTime() == null) {
                continue;
            }
            //2、计算距离考试开始的时间
            long minutesBeforeStart = Duration.between(now, e.getStartTime()).toMinutes();
            //距离开始0~10分钟之间才提醒
            if (minutesBeforeStart <= 0 || minutesBeforeStart > 10) {
                continue;
            }
            //3、通过WebSocket给该考试的每个学生推送提醒
            List<Integer> studentIds = teacherMapper.getStudentIdsByExam(e.getId());
            for (Integer sid : studentIds) {
                webSocketServer.sendToClient(String.valueOf(sid),
                        "距离考试开始还有" + minutesBeforeStart + "分钟，请做好准备！");
            }
            //4、标记已提醒，避免每30秒重复推送
            teacherMapper.markExamBefore10Reminded(e.getId());
            log.info("考试{}还有{}分钟开始，已推送提醒", e.getId(), minutesBeforeStart);
        }
    }

    @Override
    public void unlockIp(Integer studentId, Integer examId) {
        teacherMapper.unlockIp(studentId, examId);
    }

    @Override
    public void endExam() {
        //1、查出已到结束时间但仍在进行中的考试
        List<exam> exams = teacherMapper.getTimedOutExams();
        if (exams == null || exams.isEmpty()) {
            return;
        }
        for (exam e : exams) {
            //2、标记考试已结束并记录结束时间
            teacherMapper.updateExamEnd(e.getId());
            //3、通过WebSocket通知该考试的所有学生考试已结束
            List<Integer> studentIds = teacherMapper.getStudentIdsByExam(e.getId());
            for (Integer sid : studentIds) {
                webSocketServer.sendToClient(String.valueOf(sid), "考试时间到，已停止答题！");
            }
            log.info("考试{}已到结束时间，自动结束并通知{}名学生", e.getId(), studentIds.size());
        }
    }

    @Override
    public void downloadAnswerSheet(Integer examId, Integer studentId, HttpServletResponse response) {
        // 查询【这一场考试 + 这个学生】的所有答题记录
        List<AnswerSheetVO> dataList = teacherMapper.selectOneStudentAnswer(examId, studentId);

        try {
            // 设置响应头，触发浏览器下载
            response.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
            response.setCharacterEncoding("UTF-8");
            String fileName = URLEncoder.encode("学生答卷_exam"+examId+"_stu"+studentId, "UTF-8");
            response.setHeader("Content-Disposition", "attachment;filename=" + fileName + ".xlsx");

            // EasyExcel写出
            EasyExcel.write(response.getOutputStream(), AnswerSheetVO.class)
                    .sheet("学生答卷")
                    .doWrite(dataList);

        } catch (Exception e) {
            log.error("下载单个学生答卷失败", e);
        }
    }

    @Override
    public void cleanExam(Integer examId) {
        teacherMapper.cleanQuestionStudent(examId);
        teacherMapper.cleanExamStudent(examId);
        teacherMapper.cleanExam(examId);
        log.info("清理考试");

    }


}



