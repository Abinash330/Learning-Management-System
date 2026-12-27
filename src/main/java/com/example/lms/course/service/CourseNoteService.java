package com.example.lms.course.service;

import com.example.lms.course.model.Course;
import com.example.lms.course.model.CourseNote;

import java.util.List;
import java.util.Map;

public interface CourseNoteService {
    List<CourseNote> getNotesByCourse(Course course);
    Map<String, List<CourseNote>> getNotesGroupedBySection(Course course);
    long countNotesByCourse(Course course);

    List<CourseNote> getInterviewQuestionsByCourse(Course course);
    Map<String, List<CourseNote>> getInterviewQuestionsGroupedBySection(Course course);
    long countInterviewQuestionsByCourse(Course course);
}
