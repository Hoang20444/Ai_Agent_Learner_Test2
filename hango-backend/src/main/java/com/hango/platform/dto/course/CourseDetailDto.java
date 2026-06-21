package com.hango.platform.dto.course;

import com.hango.platform.entity.DifficultyLevel;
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
public class CourseDetailDto {

    private Long id;
    private String title;
    private String description;
    private SkillType primarySkill;
    private DifficultyLevel targetDifficulty;
    private List<SectionDto> sections;
}
