# Module 10: Advanced OOP (16/16)

> Back to ****Master Index & 30-Day Roadmap****

---

## 10.1 `java.lang.Object` Class

The **root superclass** of every class in Java. If a class does not explicitly extend another class, it implicitly extends `Object`.

Key methods inherited by every object:
- `toString()`, `equals(Object)`, `hashCode()`, `getClass()`, `clone()`, `finalize()` *(deprecated since Java 9)*, `wait()`, `notify()`, `notifyAll()`.

```mermaid
classDiagram
    class Object {
        +equals(Object) boolean
        +hashCode() int
        +toString() String
        +getClass() Class
        #clone() Object
    }
    class String
    class BankAccount
    class ArrayList

    Object <|-- String
    Object <|-- BankAccount
    Object <|-- ArrayList
```

---

## 10.2 `equals()` & 10.3 `hashCode()` Contract

By default, `Object.equals()` behaves like `==` (compares **memory references**, NOT content!). Override **both** `equals()` and `hashCode()` together whenever objects represent logical equality (e.g., inside `HashMap`, `HashSet`).

**The Mandatory Contract:**
1. If `a.equals(b)` is `true` → `a.hashCode() == b.hashCode()` **MUST** be `true`.
2. If `a.hashCode() == b.hashCode()` → `a.equals(b)` may still be `false` (hash collision — handled by linked list/tree inside the bucket!).
3. Must be **reflexive, symmetric, transitive, consistent**, and `a.equals(null)` must return `false`.

```mermaid
flowchart LR
    Key["map.get(key)"] --> HC["1. Compute key.hashCode()\n(find bucket index)"]
    HC --> BK["2. Look inside Bucket #N"]
    BK --> EQ["3. Compare with key.equals(entryKey)"]
    EQ -->|"true"| Hit["Return Value"]
    EQ -->|"false"| Miss["Check next / return null"]
```

```java
import java.util.*;

class Book {
    private final String isbn;
    private final String title;

    Book(String isbn, String title) {
        this.isbn = isbn;
        this.title = title;
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof Book other)) return false;
        return Objects.equals(this.isbn, other.isbn);
    }

    @Override
    public int hashCode() {
        return Objects.hash(isbn); // Same field(s) used in equals()!
    }

    @Override
    public String toString() {
        return "Book{isbn='" + isbn + "', title='" + title + "'}";
    }
}

public class EqualsHashDemo {
    public static void main(String[] args) {
        Book b1 = new Book("978-0134685991", "Effective Java");
        Book b2 = new Book("978-0134685991", "Effective Java");

        System.out.println("== : " + (b1 == b2));         // false (different objects)
        System.out.println("equals: " + b1.equals(b2));   // true  (same ISBN)

        Set<Book> library = new HashSet<>();
        library.add(b1);
        library.add(b2);
        System.out.println("Set size: " + library.size()); // 1 (deduplicated!)
    }
}
```

---

## 10.4 `toString()`

Returns a human-readable string representation of an object. Default output is `ClassName@HexHashCode` — always override it for clean debugging and logging!

---

## 10.5 `getClass()`

`final` method returning the exact **runtime `Class<?>` metadata object** (used in reflection, frameworks, logging, and strict equality checks).

```java
Object obj = "Core Java";
Class<?> clazz = obj.getClass();
System.out.println(clazz.getName());       // java.lang.String
System.out.println(clazz.getSimpleName()); // String
```

---

## 10.6 `clone()`

Protected method on `Object` that performs a field-by-field copy. A class **must** implement the `Cloneable` marker interface, or `super.clone()` throws `CloneNotSupportedException`.

> [!TIP]
> Most senior Java developers prefer **copy constructors** or static factory methods over `clone()` because `clone()` bypasses constructors and has awkward checked-exception handling.

---

## 10.7 Shallow Copy vs 10.8 Deep Copy

```mermaid
flowchart LR
    subgraph Shallow["Shallow Copy (Shared Nested Ref)"]
        S1["orig: Person"] --> SA["Address @ 0x99\n'Delhi'"]
        S2["copy: Person"] --> SA
    end
    subgraph Deep["Deep Copy (Independent Nested Objects)"]
        D1["orig: Person"] --> DA1["Address @ 0x99\n'Delhi'"]
        D2["copy: Person"] --> DA2["Address @ 0xBB\n'Mumbai'"]
    end
```

```java
class Dept implements Cloneable {
    String name;
    Dept(String name) { this.name = name; }
    @Override protected Dept clone() throws CloneNotSupportedException {
        return (Dept) super.clone();
    }
}

class Worker implements Cloneable {
    String name;
    Dept dept;

    Worker(String name, Dept dept) { this.name = name; this.dept = dept; }

    // Shallow copy: copies 'dept' reference only
    Worker shallowCopy() throws CloneNotSupportedException {
        return (Worker) super.clone();
    }

    // Deep copy: also clones nested mutable object!
    Worker deepCopy() throws CloneNotSupportedException {
        Worker copy = (Worker) super.clone();
        copy.dept = this.dept.clone();
        return copy;
    }

    public static void main(String[] args) throws CloneNotSupportedException {
        Worker w1 = new Worker("Karan", new Dept("IT"));
        Worker shallow = w1.shallowCopy();
        Worker deep = w1.deepCopy();

        shallow.dept.name = "HR";    // Mutates w1.dept too!
        deep.dept.name = "Finance";  // Does NOT affect w1.dept!

        System.out.println("w1.dept (affected by shallow): " + w1.dept.name); // HR
        System.out.println("deep.dept (independent):       " + deep.dept.name); // Finance
    }
}
```

---

## 10.9–10.12 Nested Classes (All 4 Types)

| Type | Declared | Needs Outer Instance? | Can Access Outer `private` Members? | Best Use Case |
| :--- | :--- | :---: | :---: | :--- |
| **10.9 Inner (Non-static nested)** | Inside class, no `static` | **Yes** (`outer.new Inner()`) | **Yes** (instance & static) | Tightly bound helper (e.g., `HashMap.Node` / iterator) |
| **10.10 Static Nested** | Inside class, with `static` | **No** (`new Outer.Nested()`) | Static members only | **Builder pattern** (`User.Builder`), grouping helper types |
| **10.11 Local Inner** | Inside a **method/block** | Scope-bound | Yes + effectively `final` locals | One-method specialized helper class |
| **10.12 Anonymous Inner** | Inline without a class name | Scope-bound | Yes + effectively `final` locals | One-off override of interface/abstract class |

```java
class Outer {
    private String secret = "OuterSecret";
    private static String tag = "TAG";

    // 10.9 Member Inner Class
    class Inner {
        void show() { System.out.println("Inner sees: " + secret); }
    }

    // 10.10 Static Nested Class (No hidden ref to Outer -> no memory leak!)
    static class StaticNested {
        void show() { System.out.println("StaticNested sees: " + tag); }
    }

    void demoLocalAndAnonymous() {
        int factor = 10; // Must be effectively final!

        // 10.11 Local Inner Class
        class LocalHelper {
            int multiply(int x) { return x * factor; }
        }
        System.out.println("Local: " + new LocalHelper().multiply(5));

        // 10.12 Anonymous Inner Class
        Runnable task = new Runnable() {
            @Override public void run() { System.out.println("Anonymous Runnable running!"); }
        };
        task.run();
    }

    public static void main(String[] args) {
        Outer outer = new Outer();
        outer.new Inner().show();
        new Outer.StaticNested().show();
        outer.demoLocalAndAnonymous();
    }
}
```

---

## 10.13 Enum Classes

A type-safe class representing a **fixed set of named constants**. Implicitly extends `java.lang.Enum` (cannot extend another class, **can** implement interfaces, have fields, constructors, and methods!).

```java
enum OrderStatus {
    PENDING("Awaiting payment"),
    PAID("Payment verified"),
    SHIPPED("On the way"),
    DELIVERED("Completed");

    private final String description;

    OrderStatus(String description) { // Always implicitly private!
        this.description = description;
    }

    public String getDescription() { return description; }
    public boolean isFinal() { return this == DELIVERED; }
}
```

---

## 10.14 Records (Java 16+)

Concise, **immutable data-carrier classes**! One line automatically generates:
- `private final` fields
- Canonical constructor (plus optional compact constructor for validation)
- Accessor methods (`point.x()`, `point.y()`)
- `equals()`, `hashCode()`, and `toString()`
- Class is implicitly `final` (cannot be extended, **can** implement interfaces).

```java
public record UserDto(int id, String name, String email) {
    // Compact constructor for validation
    public UserDto {
        if (id <= 0) throw new IllegalArgumentException("ID must be positive");
        if (email == null || !email.contains("@")) {
            throw new IllegalArgumentException("Invalid email");
        }
    }

    public static void main(String[] args) {
        UserDto u = new UserDto(1, "Meera", "meera@example.com");
        System.out.println(u.name()); // accessor without 'get'
        System.out.println(u);        // UserDto[id=1, name=Meera, email=meera@example.com]
    }
}
```

---

## 10.15 Sealed Classes (Java 17+)

Restricts **exactly which classes or interfaces** are allowed to extend or implement a type — giving you **exhaustive pattern matching** and strict domain modeling.
Permitted subtypes must be marked **`final`**, **`sealed`**, or **`non-sealed`**.

```java
sealed interface PaymentMethod permits Card, Upi, Cash {}

final class Card implements PaymentMethod { String last4 = "4242"; }
final class Upi implements PaymentMethod { String vpa = "user@upi"; }
non-sealed class Cash implements PaymentMethod {} // Re-opens inheritance if desired

public class SealedDemo {
    static String describe(PaymentMethod pm) {
        return switch (pm) { // Exhaustive switch (Java 21+) — no default needed!
            case Card c -> "Card ending " + c.last4;
            case Upi u  -> "UPI ID " + u.vpa;
            case Cash c -> "Cash on delivery";
        };
    }

    public static void main(String[] args) {
        System.out.println(describe(new Upi()));
    }
}
```

---

## 10.16 Generics (Intro + Wildcards / PECS)

**Generics** give you **compile-time type safety** without casting (`ClassCastException` prevention). Type parameters are erased at runtime (**Type Erasure**).

```java
// Generic class
class Repository<T> {
    private T item;
    public void save(T item) { this.item = item; }
    public T find() { return item; }
}

// Generic bounded method
class StatsUtil {
    public static <T extends Number> double sum(java.util.List<T> nums) {
        double total = 0;
        for (T n : nums) total += n.doubleValue();
        return total;
    }
}
```
> [!IMPORTANT]
> **PECS Rule (Producer Extends, Consumer Super):**
> - Reading from a collection? Use `List<? extends Number>` (**Producer**).
> - Writing into a collection? Use `List<? super Integer>` (**Consumer**).
