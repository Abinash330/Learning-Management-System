package com.example.lms.config.seeder;

import com.example.lms.course.model.Course;
import com.example.lms.course.model.CourseNote;
import com.example.lms.course.repository.CourseNoteRepository;
import com.example.lms.course.repository.CourseRepository;
import com.example.lms.course.service.impl.CourseNoteServiceImpl;
import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.annotation.Order;
import org.springframework.core.io.ClassPathResource;

import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@Configuration
@ConditionalOnProperty(name = "app.seeder.enabled", havingValue = "true", matchIfMissing = true)
public class CourseNoteSeeder {

    private static final String TARGET_COURSE_TITLE = "Core Java & OOP Mastery";
    private static final String NOTES_BASE_PATH = "course-notes/core-java-oop/";
    private static final String INTERVIEW_FILE = "interview_questions_java_fundamentals.md";

    private record NoteFileSpec(String fileName, String fallbackSectionName, int baseSectionOrder) {}

    private static final List<NoteFileSpec> NOTE_FILES = List.of(
        new NoteFileSpec("00_master_index_and_roadmap.md", "0. Overview, Four Pillars & 30-Day Roadmap", 0),
        new NoteFileSpec("01_fundamentals_and_constructors.md", "1. Java Fundamentals", 1),
        new NoteFileSpec("02_keywords_and_encapsulation.md", "3. Java Keywords", 3),
        new NoteFileSpec("03_inheritance_and_polymorphism.md", "5. Inheritance", 5),
        new NoteFileSpec("04_abstraction_modifiers_relationships.md", "7. Abstraction", 7),
        new NoteFileSpec("05_advanced_oop.md", "10. Advanced OOP (16 Concepts)", 10),
        new NoteFileSpec("06_solid_and_design_patterns.md", "11. SOLID Principles", 11),
        new NoteFileSpec("07_supporting_core_java.md", "13. Supporting Core Java (8 Areas)", 13)
    );

    private static final Pattern PART_HEADING_PATTERN = Pattern.compile("^#\\s+Part\\s+[A-Z]\\s+[—–-]\\s+Module\\s+(\\d+):\\s+(.+)$");
    private static final Pattern SECTION_HEADING_PATTERN = Pattern.compile("^##\\s+(.+)$");

    @Bean
    @Order(12)
    CommandLineRunner seedCoreJavaOopNotes(CourseRepository courseRepository,
                                           CourseNoteRepository noteRepository) {
        return args -> {
            Optional<Course> courseOpt = courseRepository.findAll().stream()
                    .filter(c -> c.getTitle() != null && TARGET_COURSE_TITLE.equalsIgnoreCase(c.getTitle().trim()))
                    .findFirst();

            if (courseOpt.isEmpty()) {
                System.out.println("⚠️ CourseNoteSeeder: Course '" + TARGET_COURSE_TITLE + "' not found, skipping.");
                return;
            }

            Course course = courseOpt.get();

            // 1. Seed Study Notes (idempotent per category)
            long existingNotesCount = noteRepository.countStudyNotesByCourse(course);
            if (existingNotesCount > 0) {
                System.out.println("✅ CourseNoteSeeder: Study notes already seeded for '" + course.getTitle()
                        + "' (id=" + course.getId() + ", count=" + existingNotesCount + ").");
            } else {
                List<CourseNote> notesToSave = new ArrayList<>();
                for (NoteFileSpec spec : NOTE_FILES) {
                    String markdown = readResourceUtf8(NOTES_BASE_PATH + spec.fileName());
                    if (markdown == null || markdown.isBlank()) {
                        System.out.println("⚠️ CourseNoteSeeder: Missing resource " + spec.fileName());
                        continue;
                    }
                    notesToSave.addAll(parseMarkdownIntoNotes(course, spec, markdown));
                }
                if (!notesToSave.isEmpty()) {
                    noteRepository.saveAll(notesToSave);
                    System.out.println("✅ CourseNoteSeeder: Seeded " + notesToSave.size()
                            + " section-wise notes for '" + course.getTitle() + "' (id=" + course.getId() + ").");
                }
            }

            // 2. Seed Interview Questions (idempotent per category)
            long existingInterviewCount = noteRepository.countByCourseAndCategory(
                    course, CourseNoteServiceImpl.CATEGORY_INTERVIEW);
            if (existingInterviewCount > 0) {
                System.out.println("✅ CourseNoteSeeder: Interview Q&A already seeded for '" + course.getTitle()
                        + "' (id=" + course.getId() + ", count=" + existingInterviewCount + ").");
            } else {
                String interviewMd = readResourceUtf8(NOTES_BASE_PATH + INTERVIEW_FILE);
                if (interviewMd != null && !interviewMd.isBlank()) {
                    List<CourseNote> interviewNotes = parseInterviewMarkdown(course, interviewMd);
                    if (!interviewNotes.isEmpty()) {
                        noteRepository.saveAll(interviewNotes);
                        System.out.println("✅ CourseNoteSeeder: Seeded " + interviewNotes.size()
                                + " interview Q&A sections for '" + course.getTitle() + "' (id=" + course.getId() + ").");
                    }
                } else {
                    System.out.println("⚠️ CourseNoteSeeder: Missing resource " + INTERVIEW_FILE);
                }
            }
        };
    }

    private String readResourceUtf8(String path) {
        ClassPathResource resource = new ClassPathResource(path);
        if (!resource.exists()) {
            return null;
        }
        try (InputStream in = resource.getInputStream()) {
            String text = new String(in.readAllBytes(), StandardCharsets.UTF_8);
            if (!text.isEmpty() && text.charAt(0) == '\uFEFF') {
                text = text.substring(1);
            }
            return text.replace("\r\n", "\n").replace("\r", "\n");
        } catch (IOException e) {
            System.out.println("⚠️ CourseNoteSeeder: Failed reading " + path + ": " + e.getMessage());
            return null;
        }
    }

    private List<CourseNote> parseMarkdownIntoNotes(Course course, NoteFileSpec spec, String markdown) {
        List<CourseNote> result = new ArrayList<>();
        String[] lines = markdown.split("\n", -1);

        String currentSection = spec.fallbackSectionName();
        int currentSectionOrder = spec.baseSectionOrder();
        int displayOrder = 1;

        String currentTitle = null;
        StringBuilder buffer = new StringBuilder();
        boolean inCodeFence = false;

        for (String line : lines) {
            String trimmed = line.trim();
            if (trimmed.startsWith("```")) {
                inCodeFence = !inCodeFence;
                buffer.append(line).append("\n");
                continue;
            }

            if (!inCodeFence) {
                if (trimmed.startsWith("> Back to ")) {
                    continue;
                }
                if (currentTitle == null && buffer.isEmpty() && trimmed.startsWith("# ")
                        && !PART_HEADING_PATTERN.matcher(trimmed).matches()) {
                    continue;
                }

                Matcher partMatcher = PART_HEADING_PATTERN.matcher(trimmed);
                if (partMatcher.matches()) {
                    displayOrder = flushNote(result, course, currentSection, currentSectionOrder,
                            displayOrder, currentTitle, buffer, "NOTE");
                    currentTitle = null;
                    buffer.setLength(0);

                    currentSectionOrder = Integer.parseInt(partMatcher.group(1));
                    currentSection = currentSectionOrder + ". " + partMatcher.group(2).trim()
                            .replaceAll("\\s*\\((\\d+)/\\1\\)", " ($1 Concepts)");
                    displayOrder = 1;
                    continue;
                }

                Matcher sectionMatcher = SECTION_HEADING_PATTERN.matcher(trimmed);
                if (sectionMatcher.matches()) {
                    displayOrder = flushNote(result, course, currentSection, currentSectionOrder,
                            displayOrder, currentTitle, buffer, "NOTE");
                    buffer.setLength(0);
                    currentTitle = cleanHeading(sectionMatcher.group(1));
                    continue;
                }
            }

            buffer.append(line).append("\n");
        }

        flushNote(result, course, currentSection, currentSectionOrder, displayOrder, currentTitle, buffer, "NOTE");
        return result;
    }

    private List<CourseNote> parseInterviewMarkdown(Course course, String markdown) {
        List<CourseNote> result = new ArrayList<>();
        String[] lines = markdown.split("\n", -1);

        String currentTitle = null;
        StringBuilder buffer = new StringBuilder();
        boolean inCodeFence = false;
        int order = 1;

        for (String line : lines) {
            String trimmed = line.trim();
            if (trimmed.startsWith("```")) {
                inCodeFence = !inCodeFence;
                buffer.append(line).append("\n");
                continue;
            }

            if (!inCodeFence) {
                Matcher sectionMatcher = SECTION_HEADING_PATTERN.matcher(trimmed);
                if (sectionMatcher.matches()) {
                    if (currentTitle != null) {
                        String group = currentTitle.startsWith("19.")
                                ? "Final Revision — Top 20 Questions"
                                : "Core Java Fundamentals (Q1–Q113)";
                        int secOrder = currentTitle.startsWith("19.") ? 2 : 1;
                        order = flushNote(result, course, group, secOrder, order, currentTitle,
                                buffer, CourseNoteServiceImpl.CATEGORY_INTERVIEW);
                    }
                    buffer.setLength(0);
                    currentTitle = cleanHeading(sectionMatcher.group(1));
                    continue;
                }
            }

            buffer.append(line).append("\n");
        }

        if (currentTitle != null) {
            String group = currentTitle.startsWith("19.")
                    ? "Final Revision — Top 20 Questions"
                    : "Core Java Fundamentals (Q1–Q113)";
            int secOrder = currentTitle.startsWith("19.") ? 2 : 1;
            flushNote(result, course, group, secOrder, order, currentTitle,
                    buffer, CourseNoteServiceImpl.CATEGORY_INTERVIEW);
        }

        return result;
    }

    private int flushNote(List<CourseNote> out, Course course, String sectionName, int sectionOrder,
                          int displayOrder, String title, StringBuilder buffer, String category) {
        String body = trimHorizontalRules(buffer.toString()).trim();
        if (body.isBlank()) {
            return displayOrder;
        }
        String finalTitle = (title != null && !title.isBlank()) ? title : "Section Overview & Visual Map";
        String summary = buildSummary(body);
        out.add(new CourseNote(course, sectionName, sectionOrder, displayOrder, finalTitle, summary, body, category));
        return displayOrder + 1;
    }

    private String cleanHeading(String raw) {
        return raw.replaceAll("^[^\\p{L}\\p{N}`]+", "").trim();
    }

    private String trimHorizontalRules(String text) {
        String s = text.trim();
        while (s.startsWith("---")) {
            s = s.substring(3).trim();
        }
        while (s.endsWith("---")) {
            s = s.substring(0, s.length() - 3).trim();
        }
        return s;
    }

    private String buildSummary(String markdown) {
        boolean inFence = false;
        StringBuilder keywords = new StringBuilder();
        for (String line : markdown.split("\n")) {
            String t = line.trim();
            if (t.startsWith("```")) {
                inFence = !inFence;
                continue;
            }
            if (inFence || t.isEmpty() || t.startsWith("|") || t.startsWith("---")
                    || t.startsWith("> [!") || t.equals(">")) {
                continue;
            }
            String clean = t.replaceAll("^#+\\s*", "")
                    .replaceAll("^[-*>]+\\s*", "")
                    .replace("**", "")
                    .replace("`", "")
                    .trim();
            if (clean.length() >= 10) {
                if (keywords.length() > 0) keywords.append(" | ");
                keywords.append(clean);
                if (keywords.length() > 260) {
                    return keywords.substring(0, 257) + "...";
                }
            }
        }
        return keywords.length() > 0 ? keywords.toString() : "Detailed concept notes with code examples and diagrams.";
    }
}
