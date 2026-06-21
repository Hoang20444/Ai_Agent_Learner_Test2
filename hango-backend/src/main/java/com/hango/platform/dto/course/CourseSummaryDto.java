package com.hango.platform.dto.course;

import com.hango.platform.entity.DifficultyLevel;
import com.hango.platform.entity.SkillType;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class CourseSummaryDto {

    private Long id;
    private String title;
    private String description;
    private SkillType primarySkill;
    private DifficultyLevel targetDifficulty;
    private Integer lessonCount;
}
