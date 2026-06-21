package com.hango.platform.service;

import com.hango.platform.dto.course.CourseDetailDto;
import com.hango.platform.dto.course.CourseSummaryDto;
import com.hango.platform.dto.course.LessonDto;
import com.hango.platform.dto.course.SectionDto;
import com.hango.platform.entity.Course;
import com.hango.platform.entity.Lesson;
import com.hango.platform.entity.Section;
import com.hango.platform.exception.ApiException;
import com.hango.platform.repository.CourseRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Comparator;
import java.util.List;

@Service
@RequiredArgsConstructor
public class CourseService {

    private final CourseRepository courseRepository;

    @Transactional(readOnly = true)
    public List<CourseSummaryDto> listPublishedCourses() {
        return courseRepository.findByStatus(Course.CourseStatus.PUBLISHED)
                .stream()
                .map(this::toSummaryDto)
                .toList();
    }

    @Transactional(readOnly = true)
    public CourseDetailDto getPublishedCourse(Long courseId) {
        Course course = courseRepository.findById(courseId)
                .orElseThrow(() -> new ApiException("Khong tim thay khoa hoc", HttpStatus.NOT_FOUND));

        if (course.getStatus() != Course.CourseStatus.PUBLISHED) {
            throw new ApiException("Khoa hoc nay chua duoc cong bo", HttpStatus.FORBIDDEN);
        }

        return toDetailDto(course);
    }

    private CourseSummaryDto toSummaryDto(Course course) {
        int lessonCount = course.getSections().stream()
                .mapToInt(section -> section.getLessons().size())
                .sum();

        return CourseSummaryDto.builder()
                .id(course.getId())
                .title(course.getTitle())
                .description(course.getDescription())
                .primarySkill(course.getPrimarySkill())
                .targetDifficulty(course.getTargetDifficulty())
                .lessonCount(lessonCount)
                .build();
    }

    private CourseDetailDto toDetailDto(Course course) {
        List<SectionDto> sections = course.getSections().stream()
                .sorted(Comparator.comparing(Section::getOrderIndex))
                .map(section -> SectionDto.builder()
                        .id(section.getId())
                        .title(section.getTitle())
                        .orderIndex(section.getOrderIndex())
                        .lessons(section.getLessons().stream()
                                .sorted(Comparator.comparing(Lesson::getOrderIndex))
                                .map(lesson -> LessonDto.builder()
                                        .id(lesson.getId())
                                        .title(lesson.getTitle())
                                        .contentText(lesson.getContentText())
                                        .orderIndex(lesson.getOrderIndex())
                                        .build())
                                .toList())
                        .build())
                .toList();

        return CourseDetailDto.builder()
                .id(course.getId())
                .title(course.getTitle())
                .description(course.getDescription())
                .primarySkill(course.getPrimarySkill())
                .targetDifficulty(course.getTargetDifficulty())
                .sections(sections)
                .build();
    }
}
