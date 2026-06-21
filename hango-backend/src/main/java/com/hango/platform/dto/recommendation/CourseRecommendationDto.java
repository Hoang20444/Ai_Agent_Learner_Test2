package com.hango.platform.dto.recommendation;

import com.hango.platform.entity.SkillType;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class CourseRecommendationDto {

    private Long courseId;
    private String courseTitle;
    private String courseDescription;
    private SkillType targetSkill;

    /** Lý do gợi ý, hiển thị cho learner để họ hiểu vì sao khóa này xuất hiện. */
    private String reason;

    /** % chính xác hiện tại của learner ở kỹ năng này - hiển thị kèm để minh bạch. */
    private Double currentAccuracy;
}