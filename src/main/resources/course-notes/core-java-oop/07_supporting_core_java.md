# Supporting Core Java Concepts (Complete Project Toolkit)

> Back to ****Master Index & 30-Day Roadmap****

These 8 Core Java areas work hand-in-hand with OOP to build production-grade backend applications without SQL or Spring Boot.

---

## 1. Exception Handling

```mermaid
classDiagram
    class Throwable
    class Error["Error\n(JVM failures: OutOfMemoryError)"]
    class Exception
    class RuntimeException["RuntimeException (Unchecked)\n(NPE, IllegalArgument, IndexOutOfBounds)"]
    class Checked["Checked Exceptions\n(IOException, SQLException)"]

    Throwable <|-- Error
    Throwable <|-- Exception
    Exception <|-- RuntimeException
    Exception <|-- Checked
```

- **`try-catch-finally`:** Handle errors safely; `finally` always runs for cleanup.
- **`try-with-resources` (Java 7+):** Auto-closes any `AutoCloseable` resource (files, streams).
- **`throw`:** Actually throw an exception instance inside a method.
- **`throws`:** Declare that a method may propagate checked exception(s).
- **Custom Exception:** Domain-specific meaningful error class.

```java
class InsufficientBalanceException extends RuntimeException {
    public InsufficientBalanceException(String msg) { super(msg); }
}

public class ExceptionDemo {
    static void withdraw(double balance, double amt) {
        if (amt > balance) {
            throw new InsufficientBalanceException("Short by: " + (amt - balance));
        }
    }

    public static void main(String[] args) {
        try {
            withdraw(500, 1200);
        } catch (InsufficientBalanceException e) {
            System.out.println("Handled: " + e.getMessage());
        } finally {
            System.out.println("Transaction attempt logged.");
        }
    }
}
```

---

## 2. Collections Framework

```mermaid
flowchart TB
    IT["Iterable (of T)"] --> COL["Collection (of T)"]
    COL --> LST["List\n(Ordered, duplicates allowed)\nArrayList | LinkedList"]
    COL --> SET["Set\n(No duplicates)\nHashSet | LinkedHashSet | TreeSet"]
    COL --> QUE["Queue / Deque\n(FIFO / Priority)\nArrayDeque | PriorityQueue"]

    MAP["Map (Key to Value — Separate hierarchy!)\nHashMap | LinkedHashMap | TreeMap"]
```

| Use Case | Best Choice | Why |
| :--- | :--- | :--- |
| Fast random index lookup | `ArrayList` | Backed by dynamic array — O(1) `get(i)` |
| Fast unique membership check | `HashSet` | O(1) average lookup via `hashCode()`/`equals()` |
| Sorted unique elements | `TreeSet` | Red-Black tree — O(log n), sorted order |
| Key-value lookup cache | `HashMap` | O(1) average `get`/`put` |
| Preserve insertion order map | `LinkedHashMap` | Doubly-linked buckets |
| FIFO queue / stack | `ArrayDeque` | Faster than legacy `Stack` / `LinkedList` |

---

## 3. Generics Deep Dive (Classes, Methods & Wildcards)

```java
import java.util.*;

public class GenericsWildcardDemo {
    // ? extends Number: safe to READ as Number (Producer Extends)
    static double total(List<? extends Number> numbers) {
        return numbers.stream().mapToDouble(Number::doubleValue).sum();
    }

    // ? super Integer: safe to WRITE Integers (Consumer Super)
    static void addDefaults(List<? super Integer> target) {
        target.add(10);
        target.add(20);
    }

    public static void main(String[] args) {
        List<Integer> ints = new ArrayList<>(List.of(1, 2, 3));
        addDefaults(ints);
        System.out.println("Total = " + total(ints)); // 36.0
    }
}
```

---

## 4. Java 8+ (Lambdas, Stream API & Optional)

```mermaid
flowchart LR
    SRC["Source\nlist.stream()"] --> F["Intermediate (Lazy)\n.filter(...)"]
    F --> M["Intermediate (Lazy)\n.map(...)"]
    M --> S["Intermediate (Lazy)\n.sorted()"]
    S --> T["Terminal (Triggers pipeline)\n.toList() / .sum() / .findFirst()"]
```

```java
import java.util.*;

record Emp(String name, String dept, double salary) {}

public class StreamsAndOptionalDemo {
    public static void main(String[] args) {
        List<Emp> emps = List.of(
            new Emp("Amit", "IT", 90000),
            new Emp("Neha", "HR", 60000),
            new Emp("Sara", "IT", 120000)
        );

        List<String> highPaidIt = emps.stream()
            .filter(e -> "IT".equals(e.dept()))
            .filter(e -> e.salary() > 80000)
            .sorted(Comparator.comparingDouble(Emp::salary).reversed())
            .map(Emp::name)
            .toList();

        System.out.println("High-paid IT: " + highPaidIt); // [Sara, Amit]

        Optional<Emp> found = emps.stream().filter(e -> e.name().equals("Bob")).findFirst();
        System.out.println(found.map(Emp::name).orElse("Employee not found"));
    }
}
```

---

## 5. File Handling & Modern NIO (`java.nio.file`)

Prefer **`Path` + `Files` (NIO.2)** over legacy `File` / manual `BufferedReader` loops!

```java
import java.io.IOException;
import java.nio.file.*;
import java.util.List;

public class NioDemo {
    public static void main(String[] args) throws IOException {
        Path file = Path.of("notes.txt");
        Files.writeString(file, "Core Java OOP\nSolid Foundation\n");
        List<String> lines = Files.readAllLines(file);
        lines.forEach(System.out::println);
        Files.deleteIfExists(file);
    }
}
```

---

## 6. Multithreading & Thread Lifecycle

```mermaid
stateDiagram-v2
    [*] --> NEW : new Thread(r)
    NEW --> RUNNABLE : start()
    RUNNABLE --> BLOCKED : waiting for monitor lock
    BLOCKED --> RUNNABLE : lock acquired
    RUNNABLE --> WAITING : wait() / join()
    WAITING --> RUNNABLE : notify() / target ends
    RUNNABLE --> TIMED_WAITING : sleep(ms)
    TIMED_WAITING --> RUNNABLE : timeout elapsed
    RUNNABLE --> TERMINATED : run() finishes
```

```java
class SafeCounter {
    private int count = 0;

    public synchronized void increment() { // Prevents race condition!
        count++;
    }

    public int getCount() { return count; }

    public static void main(String[] args) throws InterruptedException {
        SafeCounter counter = new SafeCounter();
        Runnable job = () -> { for (int i = 0; i < 1000; i++) counter.increment(); };

        Thread t1 = new Thread(job);
        Thread t2 = new Thread(job);
        t1.start(); t2.start();
        t1.join(); t2.join();
        System.out.println("Final count: " + counter.getCount()); // Always 2000!
    }
}
```

---

## 7. Testing with JUnit 5

Write fast, isolated unit tests following the **AAA Pattern** (**Arrange → Act → Assert**).

```java
import org.junit.jupiter.api.*;
import static org.junit.jupiter.api.Assertions.*;

class BankAccountTest {
    private BankAccount account;

    @BeforeEach
    void setup() {
        account = new BankAccount("AC-1", 1000.0); // Arrange
    }

    @Test
    @DisplayName("Deposit increases balance correctly")
    void shouldIncreaseBalanceOnDeposit() {
        account.deposit(500.0);                    // Act
        assertEquals(1500.0, account.getBalance()); // Assert
    }

    @Test
    @DisplayName("Overdraft throws IllegalStateException")
    void shouldRejectOverdraft() {
        assertThrows(IllegalStateException.class, () -> account.withdraw(5000.0));
    }
}
```

---

## 8. Java Memory Model & Garbage Collection (GC)

```mermaid
flowchart TB
    subgraph Heap["JVM Heap (Managed by Garbage Collector)"]
        subgraph Young["Young Generation"]
            ED["Eden Space\n(new objects start here)"]
            S0["Survivor S0"]
            S1["Survivor S1"]
        end
        OLD["Old / Tenured Generation\n(long-lived objects)"]
        ED -->|"Minor GC (surviving objs)"| S0
        S0 <-->|"Copy surviving objs"| S1
        S1 -->|"Promoted after N cycles"| OLD
    end
    STACK["Thread Stacks\n(Local vars & refs -> GC Roots)"] --> Heap
    META["Metaspace (Native Memory)\nClass metadata & bytecode"]
```

- **GC Roots:** Active local variables on Stack, `static` references, active threads.
- **Unreachable objects** (no path from any GC Root) are automatically reclaimed by GC (e.g., G1GC / ZGC).
- **`System.gc()`** is only a *suggestion* — never rely on it for program logic.
- **Common Memory Leak in Java:** Storing objects forever in a `static List/Map`, forgetting to close streams/listeners, or using mutable keys inside a `HashMap`.
