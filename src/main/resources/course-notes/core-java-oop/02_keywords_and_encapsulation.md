# Module 3 & 4: Java Keywords (11) & Encapsulation (8)

> Back to ****Master Index & 30-Day Roadmap****

---

# Part A — Module 3: Java Keywords (11/11)

## Quick Visual Map of OOP Keywords

```mermaid
flowchart TB
    KW["Core Java OOP Keywords"]
    KW --> REF["Object/Hierarchy Refs\nthis | this() | super | super()"]
    KW --> MOD["Behavior Modifiers\nstatic | final | abstract"]
    KW --> REL["Type & Instantiation\nnew | extends | implements | instanceof"]
```

---

## 3.1 `this`

Reference variable pointing to the **current object** on which a method or constructor is invoked.
Uses:
1. Resolve shadowing between instance variables and parameters (`this.name = name`).
2. Call another method on the current object (`this.validate()`).
3. Pass current object as an argument (`service.register(this)`).
4. Return current object for **method chaining / fluent APIs** (`return this;`).

```java
class QueryBuilder {
    private String table;
    private int limit;

    public QueryBuilder from(String table) {
        this.table = table;
        return this; // Fluent chaining!
    }

    public QueryBuilder limit(int limit) {
        this.limit = limit;
        return this;
    }

    public String build() {
        return "TABLE=" + table + ", LIMIT=" + limit;
    }
}

public class ThisDemo {
    public static void main(String[] args) {
        String result = new QueryBuilder().from("students").limit(10).build();
        System.out.println(result);
    }
}
```
**Output:** `TABLE=students, LIMIT=10`

---

## 3.2 `this()`

Invokes **another constructor in the same class** (constructor chaining).
- **Must** be the very first statement in the constructor.
- Cannot form a recursive cycle (`A()` calling `B()` calling `A()` → compile error).

```java
class Account {
    private final String id;
    private final double balance;

    Account() {
        this("NEW-001", 0.0); // Must be line 1
    }

    Account(String id, double balance) {
        this.id = id;
        this.balance = balance;
    }
}
```

---

## 3.3 `super`

Reference variable pointing to the **immediate parent class** part of the current object.
Uses:
1. Access parent field hidden by a child field (`super.rate`).
2. Invoke parent method overridden in the child (`super.calculate()`).
- Cannot be used inside a `static` context.

```java
class Vehicle {
    int maxSpeed = 120;
    void start() { System.out.println("Vehicle starting..."); }
}

class SportsCar extends Vehicle {
    int maxSpeed = 300; // Hides parent field

    @Override
    void start() {
        super.start(); // Calls parent version first
        System.out.println("SportsCar turbo ready! Parent limit: "
                + super.maxSpeed + ", Car limit: " + this.maxSpeed);
    }
}
```

---

## 3.4 `super()`

Invokes the **immediate parent class constructor**.
- **Must** be the very first statement in a child constructor.
- If you omit both `super(...)` and `this(...)`, the compiler inserts `super();` automatically.
- **If the parent has no no-arg constructor, you MUST explicitly call `super(args)`.**

```java
class Person {
    String name;
    Person(String name) { this.name = name; }
}

class Teacher extends Person {
    String subject;
    Teacher(String name, String subject) {
        super(name); // Required! Person has no no-arg constructor
        this.subject = subject;
    }
}
```

---

## 3.5 `static`

Belongs to the **class**, not to any individual instance. Can be applied to:
1. **Variables** (shared memory across all instances).
2. **Methods** (callable without object; cannot use `this`/`super`).
3. **Blocks** (one-time class load initialization).
4. **Nested classes** (`static class Builder` — needs no outer instance).
5. **Imports** (`import static java.lang.Math.PI;`).

> [!NOTE]
> Top-level classes **cannot** be `static`. Only nested classes can be `static`.

---

## 3.6 `final`

Restricts modification — meaning changes depending on where it is applied:

| Applied To | Effect |
| :--- | :--- |
| **`final` variable** | Constant — can be assigned **once**. (For references, the *reference* cannot change, though a mutable object's *fields* still can!) |
| **`final` method** | Cannot be **overridden** by subclasses (protects core contract/algorithm). |
| **`final` class** | Cannot be **inherited / extended** (e.g., `String`, `Integer`, `Math`). |

```java
import java.util.*;

final class SecurityPolicy { // Cannot be subclassed
    public static final int MAX_RETRIES = 3; // Compile-time constant

    public final boolean isAllowed(int attempts) { // Cannot be overridden
        return attempts <= MAX_RETRIES;
    }
}

public class FinalDemo {
    public static void main(String[] args) {
        final List<String> tags = new ArrayList<>();
        tags.add("java"); // ALLOWED: object state mutated
        // tags = new ArrayList<>(); // COMPILE ERROR: reference is final!
        System.out.println(tags);
    }
}
```

---

## 3.7 `abstract`

Marks something as **incomplete** — requiring subclasses to finish it:
- **`abstract` class:** Cannot be instantiated with `new`; may contain both abstract and concrete methods, constructors, and fields.
- **`abstract` method:** Has no body `{}`; ends with `;`. Forces concrete subclasses to override it.
- Cannot be combined with `final`, `private`, or `static` on methods.

```java
abstract class Shape {
    abstract double area(); // Must be implemented by subclass
    void describe() { System.out.println("Area = " + area()); }
}
```

---

## 3.8 `instanceof`

Runtime operator that tests whether an object **IS-A** instance of a given class, subclass, or interface. Safely returns `false` if the left side is `null`.

**Java 16+ Pattern Matching for `instanceof`** eliminates manual casting:
```java
Object obj = "Hello OOP";

// Classic style
if (obj instanceof String) {
    String s = (String) obj;
    System.out.println(s.toUpperCase());
}

// Modern Pattern Matching (Java 16+)
if (obj instanceof String s) {
    System.out.println("Length = " + s.length());
}
```

---

## 3.9 `new`

Allocates memory for a new object on the **Heap**, initializes default field values, runs the constructor (and IIBs), and returns the object's **reference**.

```mermaid
flowchart LR
    A["new Student('Aria')"] --> B["1. Load Student.class\nif not loaded"]
    B --> C["2. Allocate Heap memory\n+ zero default values"]
    C --> D["3. Execute parent ctor\n& IIBs & Student ctor"]
    D --> E["4. Return Heap reference\nto Stack variable"]
```

---

## 3.10 `extends`

Declares **inheritance** (IS-A relationship):
- A **class** `extends` **at most one** class (single inheritance).
- An **interface** `extends` **one or more** interfaces (multiple interface inheritance).

```java
class Animal {}
class Dog extends Animal {}

interface Readable {}
interface Writable {}
interface ReadWrite extends Readable, Writable {}
```

---

## 3.11 `implements`

Declares that a class **commits to fulfilling an interface contract** (can list multiple comma-separated interfaces).

```java
interface Printable { void print(); }
interface Exportable { void export(); }

class Report implements Printable, Exportable {
    @Override public void print() { System.out.println("Printing report"); }
    @Override public void export() { System.out.println("Exporting PDF"); }
}
```

---

# Part B — Module 4: Encapsulation (8/8)

> **Encapsulation** = Wrapping data (fields) and behavior (methods) together inside a class while controlling how outside code reads or modifies the data.

```mermaid
flowchart LR
    Caller["External Code / Caller"] -->|"ALLOWED\n(Public API)"| Gate["Getters / Setters / Domain Methods\n+ Validation Rules"]
    Caller -.->|"BLOCKED by private"| Data["Internal State\n(private double balance)"]
    Gate -->|"Safe read/write"| Data
```

---

## 4.1 Data Hiding

Making internal fields `private` so external code cannot corrupt object state (e.g., setting `account.balance = -50000`).

```java
class Wallet {
    private double balance; // Hidden! Direct access impossible outside class

    public void addFunds(double amount) {
        if (amount <= 0) throw new IllegalArgumentException("Amount must be positive");
        balance += amount;
    }

    public double getBalance() { return balance; }
}
```

---

## 4.2 Getters and Setters

Controlled accessor (`getX()` / `isX()`) and mutator (`setX(val)`) methods following JavaBeans naming conventions.

```java
class StudentProfile {
    private String name;
    private boolean active;

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public boolean isActive() { return active; } // boolean uses 'is'
    public void setActive(boolean active) { this.active = active; }
}
```

---

## 4.3 Data Validation

**Never** expose raw setters that accept garbage! Enforce invariants inside constructors and mutators so an object is **never in an invalid state**.

```java
class BankAccountValidated {
    private final String accountNo;
    private double balance;

    public BankAccountValidated(String accountNo, double initialBalance) {
        if (accountNo == null || accountNo.isBlank()) {
            throw new IllegalArgumentException("Account number is required");
        }
        if (initialBalance < 0) {
            throw new IllegalArgumentException("Initial balance cannot be negative");
        }
        this.accountNo = accountNo;
        this.balance = initialBalance;
    }

    public void withdraw(double amount) {
        if (amount <= 0) throw new IllegalArgumentException("Withdrawal must be > 0");
        if (amount > balance) throw new IllegalStateException("Insufficient balance");
        balance -= amount;
    }

    public double getBalance() { return balance; }
    public String getAccountNo() { return accountNo; }
}
```

---

## 4.4 Controlled Access (Domain Methods over Blind Setters)

Instead of giving everyone `setBalance(double b)` (which lets callers bypass rules), expose **meaningful domain operations**:
- Bad: `account.setBalance(account.getBalance() - 500);`
- Good: `account.withdraw(500);` — logs audit entry, checks daily limit, enforces overdraft rule.

---

## 4.5 Read-Only Classes

Provide **getters only** (no setters). State is assigned via constructor and cannot be changed through the public API.

```java
class InvoiceSummary {
    private final String invoiceId;
    private final double total;

    public InvoiceSummary(String invoiceId, double total) {
        this.invoiceId = invoiceId;
        this.total = total;
    }

    public String getInvoiceId() { return invoiceId; }
    public double getTotal() { return total; }
}
```

---

## 4.6 Write-Only Properties

Provide a **setter (or action method) only** — no getter! Perfect for **passwords, API secrets, or PINs** so internal sensitive values are never leaked back out.

```java
class UserCredential {
    private String passwordHash;

    // Write-only: hashes immediately, never exposes getter
    public void setPassword(String rawPassword) {
        if (rawPassword == null || rawPassword.length() < 8) {
            throw new IllegalArgumentException("Password must be at least 8 chars");
        }
        this.passwordHash = "HASHED_" + rawPassword.hashCode();
    }

    public boolean verifyPassword(String attempt) {
        return ("HASHED_" + attempt.hashCode()).equals(this.passwordHash);
    }
}
```

---

## 4.7 Immutable Classes (5 Golden Rules)

An **immutable object's state can never change** after construction (e.g., `String`, `LocalDate`, `BigDecimal`, `Integer`). Inherently **thread-safe** and safe to use as `HashMap` keys!

**5 Rules to build an immutable class in Java:**
1. Make the class **`final`** (so subclasses can't override getters to return mutable values).
2. Make all fields **`private final`**.
3. Provide **no setter methods**.
4. Perform **defensive copying** in the **constructor** for mutable inputs.
5. Perform **defensive copying** in **getters** for mutable fields (or return unmodifiable views).

---

## 4.8 Defensive Copying

Without defensive copying, a caller can mutate a `Date`, `List`, or custom object **after** passing it into an "immutable" class — breaking encapsulation!

```mermaid
flowchart LR
    subgraph Unsafe["Without Defensive Copy (BROKEN)"]
        ExtList["Caller's List"] -->|"Same reference!"| Obj1["ImmutableObj.roles"]
    end
    subgraph Safe["With Defensive Copy (SAFE)"]
        ExtList2["Caller's List"] -.->|"Copied on entry"| CopyIn["new ArrayList<>(roles)"]
        CopyIn -->|"Internal unmodifiable"| Obj2["ImmutableObj.roles"]
        Obj2 -.->|"Copied / unmodifiable on exit"| Out["Caller receives safe copy"]
    end
```

```java
import java.util.*;

public final class ImmutableEmployee {
    private final int id;
    private final String name;
    private final Date joiningDate;        // Mutable legacy type!
    private final List<String> skills;     // Mutable collection!

    public ImmutableEmployee(int id, String name, Date joiningDate, List<String> skills) {
        this.id = id;
        this.name = name;
        this.joiningDate = new Date(joiningDate.getTime()); // Defensive copy IN
        this.skills = List.copyOf(skills);                  // Immutable copy IN
    }

    public int getId() { return id; }
    public String getName() { return name; }

    public Date getJoiningDate() {
        return new Date(joiningDate.getTime());             // Defensive copy OUT
    }

    public List<String> getSkills() {
        return skills;                                      // Already unmodifiable
    }

    public static void main(String[] args) {
        Date d = new Date();
        List<String> list = new ArrayList<>(List.of("Java", "OOP"));
        ImmutableEmployee emp = new ImmutableEmployee(1, "Sana", d, list);

        // Try to break immutability externally:
        d.setTime(0);
        list.add("HACKED");
        emp.getJoiningDate().setTime(999);

        System.out.println("Skills safely intact: " + emp.getSkills());
        System.out.println("Date safely intact: " + (emp.getJoiningDate().getTime() > 999));
    }
}
```
**Output:**
```text
Skills safely intact: [Java, OOP]
Date safely intact: true
```
> [!TIP]
> In modern Java (Java 16+), prefer immutable types like `LocalDate` instead of `Date`, and `List.copyOf()` / `record` for value objects.
