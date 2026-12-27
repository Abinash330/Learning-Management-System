package com.example.lms.controller;

import com.example.lms.assignment.service.AssignmentService;
import com.example.lms.course.model.Course;
import com.example.lms.course.model.CourseNote;
import com.example.lms.course.service.CourseNoteService;
import com.example.lms.course.service.CourseService;
import com.example.lms.doubt.service.DoubtService;
import com.example.lms.enrollment.model.Enrollment;
import com.example.lms.enrollment.service.EnrollmentService;
import com.example.lms.exam.service.ExamService;
import com.example.lms.notice.service.NoticeService;
import com.example.lms.student.controller.StudentController;
import com.example.lms.student.dto.StudentDashboardDTO;
import com.example.lms.student.service.StudentService;
import com.example.lms.user.model.User;
import com.example.lms.user.service.UserService;
import com.example.lms.video.service.VideoService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.mockito.junit.jupiter.MockitoSettings;
import org.mockito.quality.Strictness;
import org.springframework.security.test.context.support.WithMockUser;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.servlet.view.InternalResourceViewResolver;

import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@ExtendWith(MockitoExtension.class)
@MockitoSettings(strictness = Strictness.LENIENT)
public class StudentControllerTest {

    @InjectMocks
    private StudentController controller;

    private MockMvc mockMvc;

    @Mock
    private UserService userService;
    @Mock
    private CourseService courseService;
    @Mock
    private CourseNoteService courseNoteService;
    @Mock
    private EnrollmentService enrollmentService;
    @Mock
    private AssignmentService assignmentService;
    @Mock
    private ExamService examService;
    @Mock
    private NoticeService noticeService;
    @Mock
    private VideoService videoService;
    @Mock
    private DoubtService doubtService;
    @Mock
    private StudentService studentService;

    @BeforeEach
    void setup() {
        InternalResourceViewResolver viewResolver = new InternalResourceViewResolver();
        viewResolver.setPrefix("/WEB-INF/views/");
        viewResolver.setSuffix(".jsp");
        mockMvc = MockMvcBuilders.standaloneSetup(controller).setViewResolvers(viewResolver).build();
    }

    @Test
    @WithMockUser(username = "student@test.com")
    void testSDashboard() throws Exception {
        User user = new User();
        user.setEmail("student@test.com");
        user.setName("Student");
        when(userService.getUserByEmail("student@test.com")).thenReturn(Optional.of(user));

        StudentDashboardDTO dto = new StudentDashboardDTO();
        dto.setStudentName("Student");
        dto.setEnrolledCount(1);
        when(studentService.getStudentDashboard(user)).thenReturn(dto);

        mockMvc.perform(get("/sdashboard").principal(() -> "student@test.com"))
                .andExpect(status().isOk())
                .andExpect(view().name("student/dashboard"))
                .andExpect(model().attributeExists("name", "enrolledCount"));
    }

    @Test
    @WithMockUser(username = "student@test.com")
    void testSCourses() throws Exception {
        User user = new User();
        user.setEmail("student@test.com");
        when(userService.getUserByEmail("student@test.com")).thenReturn(Optional.of(user));
        when(enrollmentService.getEnrollmentsByStudent(user)).thenReturn(Collections.emptyList());

        mockMvc.perform(get("/s-courses").principal(() -> "student@test.com"))
                .andExpect(status().isOk())
                .andExpect(view().name("student/courses"));
    }

    @Test
    @WithMockUser(username = "student@test.com")
    void testSBrowseCoursesShowsCatalogAndHandlesNullEnrollmentCourse() throws Exception {
        User user = new User();
        user.setEmail("student@test.com");
        user.setName("Student");

        Course enrolledCourse = new Course(1, "Java Full Stack Development", "Desc", null, 0);
        Course otherCourse = new Course(2, "Core Java & OOP Mastery", "OOP Course", null, 0);

        Enrollment validEnrollment = new Enrollment(1, user, enrolledCourse, 0);
        Enrollment orphanedEnrollment = new Enrollment(2, user, null, 0);

        when(userService.getUserByEmail("student@test.com")).thenReturn(Optional.of(user));
        when(courseService.getAllCourses()).thenReturn(List.of(enrolledCourse, otherCourse));
        when(enrollmentService.getEnrollmentsByStudent(user)).thenReturn(List.of(validEnrollment, orphanedEnrollment));

        mockMvc.perform(get("/s-browse-courses").principal(() -> "student@test.com"))
                .andExpect(status().isOk())
                .andExpect(view().name("student/browse-courses"))
                .andExpect(model().attribute("allCourses", List.of(enrolledCourse, otherCourse)))
                .andExpect(model().attribute("enrolledCourseIds", List.of(1)))
                .andExpect(model().attribute("name", "Student"));
    }

    @Test
    void testSBrowseCoursesPopulatesCoursesWithoutPrincipal() throws Exception {
        Course course = new Course(1, "Core Java & OOP Mastery", "OOP Course", null, 0);
        when(courseService.getAllCourses()).thenReturn(List.of(course));

        mockMvc.perform(get("/s-browse-courses"))
                .andExpect(status().isOk())
                .andExpect(view().name("student/browse-courses"))
                .andExpect(model().attribute("allCourses", List.of(course)))
                .andExpect(model().attribute("enrolledCourseIds", Collections.emptyList()));
    }

    @Test
    void testSStartCourseLoadsSectionWiseNotes() throws Exception {
        Course course = new Course(30001, "Core Java & OOP Mastery", "OOP Course", null, 0);
        CourseNote note = new CourseNote(course, "1. Java Fundamentals", 1, 1, "1.1 Class and Object", "Summary", "## Body");
        CourseNote interviewNote = new CourseNote(course, "Core Java Fundamentals (Q1–Q113)", 1, 1,
                "1. What is Java? (Q1–Q6)", "Java basics", "### Q1. What is Java?", "INTERVIEW");
        Map<String, List<CourseNote>> grouped = new LinkedHashMap<>();
        grouped.put("1. Java Fundamentals", List.of(note));
        Map<String, List<CourseNote>> interviewGrouped = new LinkedHashMap<>();
        interviewGrouped.put("Core Java Fundamentals (Q1–Q113)", List.of(interviewNote));

        when(courseService.getCourseById(30001)).thenReturn(Optional.of(course));
        when(courseNoteService.getNotesByCourse(course)).thenReturn(List.of(note));
        when(courseNoteService.getNotesGroupedBySection(course)).thenReturn(grouped);
        when(courseNoteService.getInterviewQuestionsByCourse(course)).thenReturn(List.of(interviewNote));
        when(courseNoteService.getInterviewQuestionsGroupedBySection(course)).thenReturn(interviewGrouped);
        when(videoService.getVideosByCourse(course)).thenReturn(Collections.emptyList());
        when(assignmentService.getAssignmentsByCourseOrderByCreatedAtDesc(course)).thenReturn(Collections.emptyList());
        when(examService.getExamsByCourse(course)).thenReturn(Collections.emptyList());

        mockMvc.perform(get("/s-start-course").param("id", "30001"))
                .andExpect(status().isOk())
                .andExpect(view().name("student/start-course"))
                .andExpect(model().attribute("notesCount", 1))
                .andExpect(model().attribute("notesBySection", grouped))
                .andExpect(model().attribute("notes", List.of(note)))
                .andExpect(model().attribute("interviewCount", 1))
                .andExpect(model().attribute("interviewBySection", interviewGrouped))
                .andExpect(model().attribute("interviewNotes", List.of(interviewNote)));
    }

    @Test
    @WithMockUser(username = "student@test.com")
    void testSubmitAssignment() throws Exception {
        User user = new User();
        user.setEmail("student@test.com");
        when(userService.getUserByEmail("student@test.com")).thenReturn(Optional.of(user));

        mockMvc.perform(post("/s-submit").principal(() -> "student@test.com")
                        .param("assignment_id", "1")
                        .param("answer", "My answer"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/s-assignments"));

        verify(assignmentService).submitAssignment(1, "My answer", user);
    }
}
