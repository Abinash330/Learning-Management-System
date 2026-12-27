package com.example.lms.course.service.impl;

import com.example.lms.course.model.Course;
import com.example.lms.course.model.CourseNote;
import com.example.lms.course.repository.CourseNoteRepository;
import com.example.lms.course.service.CourseNoteService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Service
@Transactional(readOnly = true)
public class CourseNoteServiceImpl implements CourseNoteService {

    private final CourseNoteRepository courseNoteRepository;

    @Autowired
    public CourseNoteServiceImpl(CourseNoteRepository courseNoteRepository) {
        this.courseNoteRepository = courseNoteRepository;
    }

    @Override
    public List<CourseNote> getNotesByCourse(Course course) {
        return courseNoteRepository.findByCourseOrderBySectionOrderAscDisplayOrderAsc(course);
    }

    @Override
    public Map<String, List<CourseNote>> getNotesGroupedBySection(Course course) {
        Map<String, List<CourseNote>> grouped = new LinkedHashMap<>();
        for (CourseNote note : getNotesByCourse(course)) {
            grouped.computeIfAbsent(note.getSectionName(), k -> new ArrayList<>()).add(note);
        }
        return grouped;
    }

    @Override
    public long countNotesByCourse(Course course) {
        return courseNoteRepository.countByCourse(course);
    }
}
