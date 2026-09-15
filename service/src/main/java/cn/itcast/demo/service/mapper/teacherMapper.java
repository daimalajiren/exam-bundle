package cn.itcast.demo.service.mapper;

import cn.itcast.demo.pojo.entity.Paper;
import cn.itcast.demo.pojo.entity.Question;
import cn.itcast.demo.pojo.entity.exam;
import cn.itcast.demo.pojo.entity.paperQuestion;
import org.apache.ibatis.annotations.Delete;
import org.apache.ibatis.annotations.Insert;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Update;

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
}

