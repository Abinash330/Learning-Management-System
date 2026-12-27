package com.example.lms.config.seeder;

import com.example.lms.course.model.Course;
import com.example.lms.course.repository.CourseRepository;
import com.example.lms.user.model.User;
import com.example.lms.user.repository.UserRepository;
import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.annotation.Order;

import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

@Configuration
@ConditionalOnProperty(name = "app.seeder.enabled", havingValue = "true", matchIfMissing = true)
public class CourseSeeder {

    private record SeedCourse(String title, String description) {}

    private static final List<SeedCourse> DEFAULT_COURSES = List.of(
        new SeedCourse(
            "Core Java & OOP Mastery",
            "Complete 113-concept Core Java OOP roadmap: Fundamentals, Constructors, Keywords, Encapsulation, Inheritance, Polymorphism, Abstraction, Modifiers, Object Relationships, Advanced OOP, SOLID Principles, and 9 Design Patterns."
        ),
        new SeedCourse(
            "Advanced Java Programming",
            "Learn advanced Streams, Lambdas, Generics, Collections, Multithreading, and NIO file handling."
        ),
        new SeedCourse(
            "Spring Boot Microservices",
            "Learn how to build scalable REST APIs and microservices using Spring Boot."
        ),
        new SeedCourse(
            "Modern JavaScript (ES6+)",
            "Master async/await, promises, modules, ES6 syntax, and DOM manipulation."
        ),
        new SeedCourse(
            "React JS for Beginners",
            "Introduction to React components, props, state, hooks, and modern frontend architecture."
        )
    );

    @Bean
    @Order(8)
    CommandLineRunner seedDefaultCourses(CourseRepository courseRepository, UserRepository userRepository) {
        return args -> {
            User defaultInstructor = userRepository.findByEmail("faculty@lms.com")
                    .or(() -> userRepository.findByRoleIgnoreCase("Faculty").stream().findFirst())
                    .orElse(null);

            Set<String> existingTitles = courseRepository.findAll().stream()
                    .map(Course::getTitle)
                    .filter(t -> t != null && !t.isBlank())
                    .map(t -> t.trim().toLowerCase())
                    .collect(Collectors.toSet());

            int added = 0;
            for (SeedCourse seed : DEFAULT_COURSES) {
                if (!existingTitles.contains(seed.title().toLowerCase())) {
                    Course course = new Course();
                    course.setTitle(seed.title());
                    course.setDescription(seed.description());
                    course.setInstructor(defaultInstructor);
                    courseRepository.save(course);
                    existingTitles.add(seed.title().toLowerCase());
                    added++;
                }
            }

            if (added > 0) {
                System.out.println("✅ CourseSeeder: Added " + added + " course(s) to catalog.");
            } else {
                System.out.println("✅ CourseSeeder: Default course catalog already present.");
            }
        };
    }
}
