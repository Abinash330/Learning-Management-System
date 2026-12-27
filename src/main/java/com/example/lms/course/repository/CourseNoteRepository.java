package com.example.lms.course.repository;

import com.example.lms.course.model.Course;
import com.example.lms.course.model.CourseNote;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface CourseNoteRepository extends JpaRepository<CourseNote, Long> {
    List<CourseNote> findByCourseOrderBySectionOrderAscDisplayOrderAsc(Course course);
    Optional<CourseNote> findByCourseAndSectionNameAndTitle(Course course, String sectionName, String title);
    long countByCourse(Course course);
}
