# Module 7, 8 & 9: Abstraction (11), Modifiers & Packages (8) & Object Relationships (8)

> Back to ****Master Index & 30-Day Roadmap****

---

# Part A — Module 7: Abstraction (11/11)

> **Abstraction** = Exposing **what** an object can do while hiding **how** it works internally. Achieved in Java through **abstract classes** (0–100% abstraction) and **interfaces** (contract-first abstraction).

---

## 7.1 Abstract Classes, 7.2 Abstract Methods & 7.3 Concrete Methods

- **Abstract class:** Cannot be instantiated directly with `new`. Designed as a **shared base class** providing partial implementation + forcing subclasses to implement missing pieces.
- **Abstract method:** Declared with `abstract` and **no body** (`;`). Forces every concrete subclass to override it.
- **Concrete method:** Normal method **with a body** `{}` inside an abstract class, sharing common logic across all subclasses.

```java
abstract class RentalVehicle {
    protected String model;
    protected double baseRatePerDay;

    // Abstract classes CAN have constructors (called via super())
    RentalVehicle(String model, double baseRatePerDay) {
        this.model = model;
        this.baseRatePerDay = baseRatePerDay;
    }

    // Abstract method: subclass MUST define pricing rule
    abstract double calculateRent(int days);

    // Concrete method: shared across all vehicles
    void printReceipt(int days) {
        System.out.println("Vehicle: " + model + " | Days: " + days
                + " | Total: Rs." + calculateRent(days));
    }
}

class Car extends RentalVehicle {
    Car(String model, double baseRatePerDay) { super(model, baseRatePerDay); }

    @Override
    double calculateRent(int days) {
        return days * baseRatePerDay + 500; // flat insurance fee
    }
}
```

---

## 7.4 Interfaces & 7.5 Multiple Interfaces

An **interface** is a pure **behavioral contract** defining capabilities (`CAN-DO` relationship).
- All fields in an interface are implicitly **`public static final`** (constants).
- All bodyless methods are implicitly **`public abstract`**.
- A class can implement **multiple interfaces** (`class C implements A, B`).

```java
interface Rentable {
    int MIN_DAYS = 1; // implicitly public static final
    double rent(int days); // implicitly public abstract
}

interface Trackable {
    String getGpsLocation();
}

class DeliveryTruck implements Rentable, Trackable {
    @Override public double rent(int days) { return Math.max(days, MIN_DAYS) * 2500; }
    @Override public String getGpsLocation() { return "19.0760° N, 72.8777° E"; }
}
```

---

## 7.6 Default Methods (Java 8+)

Concrete method inside an interface marked `default`. Allows **evolving existing interfaces** without breaking legacy implementing classes (e.g., `Collection.stream()`).

## 7.7 Static Interface Methods (Java 8+)

Utility method belonging **only to the interface** — NOT inherited by implementing classes! Must be called as `InterfaceName.helper()`.

## 7.8 Private Interface Methods (Java 9+)

Internal helper method (`private` or `private static`) inside an interface to **share common code between `default` or `static` methods** without exposing it publicly.

```java
interface Notifier {
    void send(String message);

    default void sendUrgent(String message) {
        logInternal("URGENT");
        send("[URGENT] " + message);
    }

    default void sendInfo(String message) {
        logInternal("INFO");
        send("[INFO] " + message);
    }

    // Java 9+ private helper method (avoids duplication in defaults!)
    private void logInternal(String level) {
        System.out.println("Formatting notification level: " + level);
    }

    // Java 8+ static utility method
    static boolean isValidMessage(String msg) {
        return msg != null && !msg.isBlank();
    }
}
```

---

## 7.9 Functional Interfaces (Java 8+)

An interface with **exactly ONE abstract method** (SAM — Single Abstract Method). Annotated with `@FunctionalInterface` (optional but strongly recommended so compiler enforces the rule). May still have any number of `default`, `static`, or `private` methods.

**Foundation of Java Lambdas!**

```java
@FunctionalInterface
interface DiscountRule {
    double apply(double price);

    default void printRule() { System.out.println("Applying discount rule..."); }
}

public class FunctionalInterfaceDemo {
    public static void main(String[] args) {
        DiscountRule festival = price -> price * 0.80; // Lambda!
        DiscountRule member   = price -> price - 100;

        System.out.println("Festival: " + festival.apply(1000)); // 800.0
        System.out.println("Member:   " + member.apply(1000));   // 900.0
    }
}
```
> Built-in examples (`java.util.function`): `Predicate<T>`, `Function<T,R>`, `Consumer<T>`, `Supplier<T>`, `Runnable`, `Comparable<T>`, `Comparator<T>`.

---

## 7.10 Marker Interfaces

An **empty interface** (zero methods, zero fields) used to tag/mark a class with metadata for the JVM or a framework.
- Built-in JDK examples: `Serializable`, `Cloneable`, `RandomAccess`.
- Modern alternative: **Custom Annotations** (`@Entity`, `@Deprecated`), which can carry parameters.

```java
interface Auditable {} // Custom marker interface

class FinancialRecord implements Auditable {
    double amount = 10000;
}

public class MarkerDemo {
    static void process(Object obj) {
        if (obj instanceof Auditable) {
            System.out.println("Writing audit trail for " + obj.getClass().getSimpleName());
        }
    }
}
```

---

## 7.11 Interface vs Abstract Class (Complete Comparison Matrix)

| Feature | Abstract Class | Interface |
| :--- | :--- | :--- |
| **Relationship** | **IS-A** (shared identity / family) | **CAN-DO** (shared capability / contract) |
| **Multiple Inheritance** | No (extend **1** class only) | **Yes** (implement **many** interfaces) |
| **Fields / State** | Instance, static, final, mutable — any modifier | **Only** `public static final` constants |
| **Constructors** | **Yes** (invoked via `super()`) | **No** |
| **Methods** | Abstract, concrete, static, final, private | Abstract, `default`, `static`, `private` (no `final`) |
| **Access Modifiers** | `public`, `protected`, default, `private` | Implicitly `public` (except `private` helpers) |
| **When to use?** | Sharing common code + state across tightly related classes (`BankAccount`, `Vehicle`) | Defining pluggable capabilities across unrelated classes (`Comparable`, `Payable`, `Closeable`) |

---

# Part B — Module 8: Modifiers and Packages (8/8)

## 8.1–8.4 Access Modifiers Visibility Matrix

| Modifier | Same Class | Same Package | Subclass (Diff Pkg) | World (Diff Pkg) |
| :--- | :---: | :---: | :---: | :---: |
| **`public`** | ✅ | ✅ | ✅ | ✅ |
| **`protected`** | ✅ | ✅ | ✅ *(via child ref!)* | ❌ |
| **Default (package-private)** | ✅ | ✅ | ❌ | ❌ |
| **`private`** | ✅ | ❌ | ❌ | ❌ |

```mermaid
flowchart LR
    PR["private\n(Narrowest: Class only)"] --> DF["default\n(Package-private)"]
    DF --> PT["protected\n(Package + Subclasses)"]
    PT --> PB["public\n(Widest: Everywhere)"]
```

> [!WARNING]
> **Subtle `protected` trap:** Inside a subclass in a *different package*, you can access a parent's `protected` member through a **subclass reference** (`this.field` or `sub.field`), **NOT** through a raw parent reference (`parentObj.field`).

```java
package com.app.security;

public class AccessDemo {
    public String pub = "Everyone";
    protected String prot = "Package + Subclasses";
    String pkg = "Same package only";        // Default access
    private String priv = "This class only";
}
```

---

## 8.5 Non-Access Modifiers

Modifiers that control **behavior/lifecycle** instead of visibility:

| Modifier | Applies To | Purpose |
| :--- | :--- | :--- |
| **`static`** | var, method, block, nested class | Belongs to class, shared across instances |
| **`final`** | var, method, class | Constant / no override / no inheritance |
| **`abstract`** | class, method | Incomplete blueprint requiring implementation |
| **`synchronized`** | method, block | Thread-safe mutual exclusion lock |
| **`volatile`** | var | Guarantees visibility across CPU threads (no caching) |
| **`transient`** | var | Excluded from Java serialization |
| **`native`** | method | Implemented in platform-specific C/C++ via JNI |
| **`strictfp`** | class, method | Consistent IEEE-754 floating point (legacy since Java 17) |

---

## 8.6 Packages

A **package** is a namespace organizing related classes/interfaces into folders — preventing name clashes (e.g., `java.util.Date` vs `java.sql.Date`) and enabling package-private encapsulation.
- Convention: **reversed domain name in lowercase** (`com.company.lms.service`).
- Must be the **very first statement** in a `.java` file.

```text
src/
└── com/company/banking/
    ├── model/      (Account.java, Customer.java)
    ├── service/    (TransferService.java)
    └── exception/  (InsufficientFundsException.java)
```

---

## 8.7 Import Statements

Bring types from other packages into scope without typing full qualified names.
- Single-type import (**preferred**): `import java.util.ArrayList;`
- Wildcard import: `import java.util.*;` (does **NOT** import subpackages!)
- `java.lang.*` is **automatically imported** (`String`, `Object`, `System`, `Math`, `Thread`).
- **Rule:** If two imported packages contain a class with the same name (`java.util.Date` and `java.sql.Date`), use the fully qualified class name for at least one.

---

## 8.8 Static Imports

Import `static` fields or methods directly so you can call them **without the class prefix**. Use sparingly so code stays readable!

```java
import static java.lang.Math.PI;
import static java.lang.Math.sqrt;

public class StaticImportDemo {
    public static void main(String[] args) {
        double radius = 5;
        System.out.println("Area = " + (PI * radius * radius));
        System.out.println("Sqrt(16) = " + sqrt(16));
    }
}
```

---

# Part C — Module 9: Object Relationships (8/8)

```mermaid
classDiagram
    class Student
    class Course
    class Department
    class Professor
    class House
    class Room
    class ReportService
    class PdfPrinter

    Student "1..*" -- "1..*" Course : Association (knows)
    Department o-- Professor : Aggregation (HAS-A, weak)
    House *-- Room : Composition (PART-OF, strong)
    ReportService ..> PdfPrinter : Dependency (uses temporarily)
```

---

## 9.1 Association

A general **"knows-a" / peer link** where two independent classes interact. Both have their **own independent lifecycles**. (Can be 1-to-1, 1-to-many, or many-to-many.)

---

## 9.2 Aggregation (Weak HAS-A)

Container holds a reference to another object, **but the child can survive independently** if the container is destroyed. (UML: hollow diamond `o--`.)
- Example: `Department` **has** `Professor`s. If the department closes, the professors still exist!

```java
class Professor {
    String name;
    Professor(String name) { this.name = name; }
}

class Department {
    String name;
    Professor lead; // Passed IN from outside -> independent lifecycle!

    Department(String name, Professor lead) {
        this.name = name;
        this.lead = lead;
    }
}
```

---

## 9.3 Composition (Strong HAS-A / PART-OF)

Container **owns and creates** the child object. If the container is destroyed, the child **ceases to exist**. (UML: filled diamond `*--`.)
- Example: `House` **owns** `Room`s. If the house is demolished, its rooms are gone!

```java
class Engine {
    void ignite() { System.out.println("Engine running!"); }
}

class Car {
    private final Engine engine; // Created internally & exclusively owned

    Car() {
        this.engine = new Engine(); // Lifecycle tied to Car
    }

    void drive() { engine.ignite(); }
}
```

---

## 9.4 Dependency (USES-A)

Temporary, weak relationship where Class A uses Class B **inside a method parameter, return type, or local variable** — without storing it as a field. (UML: dashed arrow `..>`.)

```java
class Document { String text = "Invoice #42"; }

class Printer {
    // Dependency: Printer only uses Document during print()
    void print(Document doc) {
        System.out.println("Printing: " + doc.text);
    }
}
```

---

## 9.5 IS-A vs 9.6 HAS-A Relationship

| Criterion | IS-A (Inheritance) | HAS-A (Composition / Aggregation) |
| :--- | :--- | :--- |
| **Syntax** | `class Dog extends Animal` | `class Car { private Engine engine; }` |
| **Coupling** | **Tight** (parent change can break child) | **Loose** (can swap parts at runtime!) |
| **Flexibility** | Fixed at compile time | Dynamic — swap strategies/engines anytime |
| **Best Practice** | Use only for true subtype hierarchies | **"Favor Composition over Inheritance"** |

---

## 9.7 Loose Coupling

Classes depend on **abstractions (interfaces)** rather than concrete implementations, so changing one module requires minimal/zero changes in others.

```java
// TIGHTLY COUPLED (Bad): NotificationManager creates EmailSender directly
class TightManager {
    private EmailSender sender = new EmailSender(); // Hardwired!
}

// LOOSELY COUPLED (Good): Depends on interface, injected via constructor
interface MessageChannel { void send(String msg); }

class LooseManager {
    private final MessageChannel channel;

    LooseManager(MessageChannel channel) { // Swap Email/SMS/WhatsApp freely!
        this.channel = channel;
    }

    void notifyUser(String msg) { channel.send(msg); }
}
```

---

## 9.8 High Cohesion

Each class has **one clear, tightly focused responsibility** — all its fields and methods work together toward that single purpose.

```mermaid
flowchart LR
    subgraph Bad["Low Cohesion (God Class)"]
        G["OrderManager\n- validateOrder()\n- saveToFile()\n- sendEmail()\n- generatePdf()\n- calculateTax()"]
    end
    subgraph Good["High Cohesion (Focused Classes)"]
        O1["OrderValidator"]
        O2["OrderRepository"]
        O3["EmailNotifier"]
        O4["InvoiceGenerator"]
        O5["TaxCalculator"]
    end
```
> **Golden Rule of Software Architecture:** Aim for **High Cohesion** (inside each class) and **Loose Coupling** (between classes)!
