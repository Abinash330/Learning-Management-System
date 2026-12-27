package com.example.lms.course.repository;

import com.example.lms.course.model.Course;
import com.example.lms.course.model.CourseNote;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface CourseNoteRepository extends JpaRepository<CourseNote, Long> {
    List<CourseNote> findByCourseOrderBySectionOrderAscDisplayOrderAsc(Course course);

    @Query("SELECT n FROM CourseNote n WHERE n.course = :course AND (n.category IS NULL OR n.category = 'NOTE') ORDER BY n.sectionOrder ASC, n.displayOrder ASC")
    List<CourseNote> findStudyNotesByCourse(@Param("course") Course course);

    @Query("SELECT n FROM CourseNote n WHERE n.course = :course AND n.category = :category ORDER BY n.sectionOrder ASC, n.displayOrder ASC")
    List<CourseNote> findByCourseAndCategoryOrdered(@Param("course") Course course, @Param("category") String category);

    @Query("SELECT COUNT(n) FROM CourseNote n WHERE n.course = :course AND (n.category IS NULL OR n.category = 'NOTE')")
    long countStudyNotesByCourse(@Param("course") Course course);

    long countByCourseAndCategory(Course course, String category);

    Optional<CourseNote> findByCourseAndSectionNameAndTitle(Course course, String sectionName, String title);

    long countByCourse(Course course);
}
