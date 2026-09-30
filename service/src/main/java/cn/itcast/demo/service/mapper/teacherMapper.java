package cn.itcast.demo.service.mapper;

import cn.itcast.demo.pojo.entity.*;
import cn.itcast.demo.pojo.vo.AnswerSheetVO;
import org.apache.ibatis.annotations.*;

import java.time.LocalDateTime;
import java.util.List;

@Mapper
public interface teacherMapper {
    // 新建考试
    @Insert("insert into exam default values")
    void newExam();

//编辑考试
    //1、上传试卷

    void batchInsert(@Param("list")List<Question> list);
//2、添加学生
@Insert("insert into exam_student (exam_id, student_id) values (#{examId}, #{studentId})")
    void addStudent(Integer examId, Integer studentId);
//3、开启考试
    @Update("update exam set status = 1 , start_time = #{startTime} where id = #{examId}")
    void startExam(Integer examId, LocalDateTime startTime);
//4、批量添加学生
    void batchInsertStudents(List<examStudent> studentList);
//5、交卷人数
    @Select("select count(*) from exam_student where exam_id = #{examId} and status = 1")
    int submitCount(Integer examId);
//6、考试时长
    @Select("select duration from exam where id = #{examId}")
    int getExamDuration(Integer examId);
//7、考试开始时间
    @Select("select start_time from exam where id = #{examId}")
    LocalDateTime getExamStartTime(Integer examId);
//8、考试总人数
    @Select("select count(*) from exam_student where exam_id = #{examId}")
    int totalStudentInExam(Integer examId);
//9、题目完成人数
    @Select("select count(*) from question_student where exam_id = #{examId} and question_id = #{questionId} and status = 1")
    int questionCompletionStudentInExam(Integer examId, Integer questionId);
//10、题目分数
    @Select("select score from question where id = #{questionId}")
    int getQuestionScore(Integer questionId);
//11、考试某一个题目的总分
    @Select("select sum(score) from question_student where exam_id = #{examId} and question_id = #{questionId} and status = 1")
    Long totalCorrectScore(Integer examId, Integer questionId);
//12、获取进行中的未提醒的考试
    @Select("select * from exam where status = 1 and remind_15 = 0")
    List<exam> getOngoingUnremindedExams();
//13、获取考试学生
    @Select("select student_id from exam_student where exam_id = #{id}")
    List<Integer> getStudentIdsByExam(Integer id);
//14、标记考试已提醒
    @Update("update exam set remind_15 = 1 where id = #{id}")
    void markExamReminded(Integer id);
//15、获取进行中的未提醒的考试
    @Select("select * from exam where status = 1 and before_10 = 0")
    List<exam> getUpcomingUnremindedExams();
//16、标记考试已提醒
    @Update("update exam set before_10 = 1 where id = #{id}")
    void markExamBefore10Reminded(Integer id);
//17、解锁ip
    @Update("update student_ip set ip = null where student_id = #{studentId} and exam_id = #{examId}")
    void unlockIp(Integer studentId, Integer examId);
//18、获取超时考试
@Select("select * from exam where status = 1 and end_time < now()")
    List<exam> getTimedOutExams();
//19、更新考试结束时间
    @Update("update exam set end_time = now() where id = #{id}")
    void updateExamEnd(Integer id);
//20、获取某次考试某学生答案
    @Select("select a.question_id, a.answer, a.score, b.title from question_student a join question b on a.question_id = b.id where a.exam_id = #{examId} and a.student_id = #{studentId}")
    List<AnswerSheetVO> selectOneStudentAnswer(Integer examId, Integer studentId);
//21、清空question_student表
    @Delete("delete from question_student where exam_id = #{examId}")
    void cleanQuestionStudent(Integer examId);
//22、清空exam_student表
    @Delete("delete from exam_student where exam_id = #{examId}")
    void cleanExamStudent(Integer examId);
//23、清空exam表
    @Delete("delete from exam where id = #{examId}")
    void cleanExam(Integer examId);
}

