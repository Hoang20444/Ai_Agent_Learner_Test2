package com.hango.platform.repository;

import com.hango.platform.entity.Course;
import com.hango.platform.entity.SkillType;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface CourseRepository extends JpaRepository<Course, Long> {

    List<Course> findByPrimarySkillAndStatus(SkillType skillType, Course.CourseStatus status);

    List<Course> findByStatus(Course.CourseStatus status);
}