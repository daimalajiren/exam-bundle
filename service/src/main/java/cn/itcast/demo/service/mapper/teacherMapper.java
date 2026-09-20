package cn.itcast.demo.service.mapper;

import cn.itcast.demo.pojo.entity.*;
import org.apache.ibatis.annotations.*;

import java.util.List;

@Mapper
public interface teacherMapper {
    // 新建考试
    void newExam(exam exam);

    void newPaper(Paper paper);

    @Insert("INSERT INTO paper_question (paper_id, question_id,sort,score) VALUES (#{paperId}, #{questionId}, #{sort}, #{score})")
    void addQuestion(paperQuestion paperQuestion);

    void newQuestion(Question question);

    @Update("UPDATE exam SET status = 1 WHERE id = #{id}")
    void startExam(Integer id);
    @Update("UPDATE exam SET status = 0 WHERE id = #{id}")
    void closeExam(Integer id);
    @Delete("DELETE FROM exam WHERE id = #{id}")
    void deleteExam(Integer id);
    @Delete("DELETE FROM paper WHERE id = #{id}")
    void deletePaper(Integer id);
    @Delete("DELETE FROM question WHERE id = #{id}")
    void deleteQuestion(Integer id);
    
    @Delete("DELETE FROM paper_question WHERE paper_id = #{id}")
    void deletePaperQuestion(Integer id);
    @Delete("DELETE FROM paper_question WHERE question_id = #{id}")
    void deletePaperQuestionByQuestionId(Integer id);

    void updateExam(exam exam);

    void updatePaper(Paper paper);

    void updateQuestion(Question question);

    Object queryExam(exam exam);

    Object queryPaper(Paper paper);

    Object queryQuestion(Question question);
    @Select("SELECT COUNT(*) FROM exam")
    int numberOfExam();
    @Select("SELECT * FROM exam")
    List<exam> queryAllExam();
    @Select("SELECT * FROM paper")
    List<Paper> queryAllPaper();
    @Select("SELECT * FROM question")
    List<Question> queryAllQuestion();
    @Select("SELECT * FROM paper WHERE exam_id = #{id}")
    List<Paper> queryExamAllPaper(exam exam);
    @Select("SELECT * FROM question WHERE paper_id = #{id}")
    List<Question> queryPaperAllQuestion(Paper paper);
    @Select("SELECT * FROM exam WHERE teacher_id = #{id}")
    List<exam> queryTeacherAllExam(int id);
    @Select("SELECT * FROM paper WHERE teacher_id = #{id}")
    List<Paper> queryTeacherAllPaper(int id);
    @Insert(
            "INSERT INTO student (id, name, password, teacher_id) VALUES (#{id}, #{name}, #{password}, #{teacherId})"
    )
    void addStudent(student student);
}

