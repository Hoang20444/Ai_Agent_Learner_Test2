package com.hango.platform.controller;

import com.hango.platform.dto.course.CourseDetailDto;
import com.hango.platform.dto.course.CourseSummaryDto;
import com.hango.platform.service.CourseService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/courses")
@RequiredArgsConstructor
public class CourseController {

    private final CourseService courseService;

    @GetMapping
    public ResponseEntity<List<CourseSummaryDto>> listCourses() {
        return ResponseEntity.ok(courseService.listPublishedCourses());
    }

    @GetMapping("/{courseId}")
    public ResponseEntity<CourseDetailDto> getCourse(@PathVariable Long courseId) {
        return ResponseEntity.ok(courseService.getPublishedCourse(courseId));
    }
}
