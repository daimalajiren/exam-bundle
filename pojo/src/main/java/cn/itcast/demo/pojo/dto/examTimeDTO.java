package cn.itcast.demo.pojo.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class examTimeDTO {
    private Integer examId;
    private LocalDateTime startTime;
    private LocalDateTime duration;
}
