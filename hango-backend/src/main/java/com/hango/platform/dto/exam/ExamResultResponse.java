package com.hango.platform.dto.exam;

import com.hango.platform.entity.SkillType;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ExamResultResponse {

    private Long examResultId;
    private Double totalScore;       // thang điểm 0-10
    private Integer totalQuestions;
    private Integer correctCount;

    /** Chi tiết % đúng theo từng kỹ năng - đây là phần "điểm yếu" hiển thị lên UI. */
    private List<SkillBreakdownDto> skillBreakdowns;

    /** Danh sách SkillType được xác định là điểm yếu (dưới ngưỡng), sắp từ yếu nhất. */
    private List<SkillType> weakSkills;

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class SkillBreakdownDto {
        private SkillType skillType;
        private Integer totalQuestions;
        private Integer correctCount;
        private Double accuracyPercentage;
    }
}