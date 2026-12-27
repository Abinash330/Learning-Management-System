package com.example.lms.course.model;

import jakarta.persistence.*;

@Entity
@Table(name = "course_notes")
public class CourseNote {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "course_id", nullable = false)
    private Course course;

    @Column(name = "section_name", nullable = false)
    private String sectionName;

    @Column(name = "section_order", nullable = false)
    private Integer sectionOrder = 0;

    @Column(name = "display_order", nullable = false)
    private Integer displayOrder = 0;

    @Column(nullable = false)
    private String title;

    @Column(columnDefinition = "TEXT")
    private String summary;

    @Column(columnDefinition = "LONGTEXT", nullable = false)
    private String content;

    @Column(length = 32)
    private String category = "NOTE";

    public CourseNote() {}

    public CourseNote(Course course, String sectionName, Integer sectionOrder, Integer displayOrder,
                      String title, String summary, String content) {
        this(course, sectionName, sectionOrder, displayOrder, title, summary, content, "NOTE");
    }

    public CourseNote(Course course, String sectionName, Integer sectionOrder, Integer displayOrder,
                      String title, String summary, String content, String category) {
        this.course = course;
        this.sectionName = sectionName;
        this.sectionOrder = sectionOrder;
        this.displayOrder = displayOrder;
        this.title = title;
        this.summary = summary;
        this.content = content;
        this.category = (category != null && !category.isBlank()) ? category : "NOTE";
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public Course getCourse() { return course; }
    public void setCourse(Course course) { this.course = course; }

    public String getSectionName() { return sectionName; }
    public void setSectionName(String sectionName) { this.sectionName = sectionName; }

    public Integer getSectionOrder() { return sectionOrder; }
    public void setSectionOrder(Integer sectionOrder) { this.sectionOrder = sectionOrder; }

    public Integer getDisplayOrder() { return displayOrder; }
    public void setDisplayOrder(Integer displayOrder) { this.displayOrder = displayOrder; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getSummary() { return summary; }
    public void setSummary(String summary) { this.summary = summary; }

    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }

    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }
}
