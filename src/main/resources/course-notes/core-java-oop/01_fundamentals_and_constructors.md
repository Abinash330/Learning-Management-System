# Module 1 & 2: Java Fundamentals (8) & Constructors (10)

> Back to ****Master Index & 30-Day Roadmap****

---

# Part A — Module 1: Java Fundamentals (8/8)

## 1.1 Class and Object

- **Class:** A logical **blueprint / template** that defines what data (fields) and behavior (methods) its instances will have. It occupies **no heap space** for instance data until instantiated.
- **Object:** A real **runtime instance** created from a class in **Heap memory**.
- **Real-world analogy:** An architect's house blueprint is a **class**; the actual houses built from that blueprint are **objects**.

```mermaid
classDiagram
    class Student {
        +int id
        +String name
        +double gpa
        +study() void
        +displayInfo() void
    }
    note for Student "Blueprint (Class)\nLoaded into Method Area"
```

```java
class Student {
    int id;
    String name;
    double gpa;

    void study() {
        System.out.println(name + " is studying.");
    }

    void displayInfo() {
        System.out.println("ID: " + id + ", Name: " + name + ", GPA: " + gpa);
    }
}

public class ClassAndObjectDemo {
    public static void main(String[] args) {
        Student s1 = new Student(); // Object #1
        s1.id = 101;
        s1.name = "Aarav";
        s1.gpa = 8.9;

        Student s2 = new Student(); // Object #2
        s2.id = 102;
        s2.name = "Maya";
        s2.gpa = 9.4;

        s1.study();
        s1.displayInfo();
        s2.displayInfo();
    }
}
```
**Output:**
```text
Aarav is studying.
ID: 101, Name: Aarav, GPA: 8.9
ID: 102, Name: Maya, GPA: 9.4
```

---

## 1.2 State, Behaviour and Identity

Every object in Java has **three fundamental characteristics**:

| Characteristic | Meaning | Example (`BankAccount`) |
| :--- | :--- | :--- |
| **State** | Data / attributes stored in fields | `accountNumber = "AC01"`, `balance = 5000.0` |
| **Behaviour** | Actions / operations defined by methods | `deposit(amount)`, `withdraw(amount)` |
| **Identity** | Unique memory address / internal identity managed by JVM | `System.identityHashCode(obj)` — distinguishes two objects even with identical state |

```java
class BankAccount {
    String owner;
    double balance;

    BankAccount(String owner, double balance) {
        this.owner = owner;
        this.balance = balance;
    }

    void deposit(double amount) { // Behaviour modifies State
        balance += amount;
    }
}

public class IdentityDemo {
    public static void main(String[] args) {
        BankAccount a1 = new BankAccount("Ravi", 1000);
        BankAccount a2 = new BankAccount("Ravi", 1000);

        System.out.println("Same reference (==)? " + (a1 == a2));
        System.out.println("a1 identity: " + System.identityHashCode(a1));
        System.out.println("a2 identity: " + System.identityHashCode(a2));
    }
}
```
**Output:**
```text
Same reference (==)? false
a1 identity: 918221580
a2 identity: 2055281021
```

---

## 1.3 Object Creation Methods (All 5 Ways in Java)

1. **`new` keyword** (most common — invokes constructor).
2. **Factory method** (e.g., `LocalDate.now()`, `Integer.valueOf(10)`, custom `create()`).
3. **Reflection** (`Class.forName(...).getDeclaredConstructor().newInstance()`).
4. **`clone()`** (duplicates an existing `Cloneable` object without running a constructor).
5. **Deserialization** (`ObjectInputStream.readObject()` reconstructs an object from bytes without running its constructor).

```java
import java.io.*;

class Product implements Cloneable, Serializable {
    private static final long serialVersionUID = 1L;
    String name;

    Product() { this.name = "Default"; }
    Product(String name) { this.name = name; }

    // 2. Static Factory Method
    public static Product of(String name) {
        return new Product(name);
    }

    @Override
    protected Object clone() throws CloneNotSupportedException {
        return super.clone();
    }

    @Override
    public String toString() { return "Product{name='" + name + "'}"; }
}

public class ObjectCreationDemo {
    public static void main(String[] args) throws Exception {
        // 1. new keyword
        Product p1 = new Product("Laptop");

        // 2. Factory method
        Product p2 = Product.of("Phone");

        // 3. Reflection
        Product p3 = Product.class.getDeclaredConstructor(String.class).newInstance("Tablet");

        // 4. clone()
        Product p4 = (Product) p1.clone();

        // 5. Deserialization
        ByteArrayOutputStream bos = new ByteArrayOutputStream();
        try (ObjectOutputStream oos = new ObjectOutputStream(bos)) {
            oos.writeObject(p2);
        }
        Product p5;
        try (ObjectInputStream ois = new ObjectInputStream(
                new ByteArrayInputStream(bos.toByteArray()))) {
            p5 = (Product) ois.readObject();
        }

        System.out.println(p1 + " | " + p2 + " | " + p3 + " | " + p4 + " | " + p5);
    }
}
```
**Output:**
```text
Product{name='Laptop'} | Product{name='Phone'} | Product{name='Tablet'} | Product{name='Laptop'} | Product{name='Phone'}
```

---

## 1.4 Object References (Stack vs Heap Workflow)

A variable of class type does **NOT** hold the object itself — it holds a **reference (pointer)** to the object in the Heap.

```mermaid
flowchart LR
    subgraph Stack["Stack Memory (main frame)"]
        r1["s1 (0x4A10)"]
        r2["s2 (0x4A10)"]
        r3["s3 (null)"]
    end
    subgraph Heap["Heap Memory"]
        o1["Student Object @ 0x4A10\nname = 'Kiran'\nmarks = 95"]
    end

    r1 --> o1
    r2 --> o1
```

> [!WARNING]
> **Aliasing trap:** Doing `Student s2 = s1;` does **NOT** copy the object. Both variables point to the **same** object on the heap! Mutating via `s2` mutates what `s1` sees. Setting `s1 = null` only clears `s1`; the object stays alive while `s2` still points to it.

```java
class Box { int value; }

public class ReferenceDemo {
    static void changeValue(Box b) {
        b.value = 99; // Modifies heap object seen by caller
    }

    static void reassignRef(Box b) {
        b = new Box(); // Only changes local copy of reference (Java is Pass-by-Value!)
        b.value = 500;
    }

    public static void main(String[] args) {
        Box b1 = new Box();
        b1.value = 10;

        Box b2 = b1; // Aliasing: same heap object
        b2.value = 25;
        System.out.println("After alias edit, b1.value = " + b1.value); // 25

        changeValue(b1);
        System.out.println("After changeValue, b1.value = " + b1.value); // 99

        reassignRef(b1);
        System.out.println("After reassignRef, b1.value = " + b1.value); // Still 99!
    }
}
```
> [!IMPORTANT]
> **Interview Gold:** Java is **strictly pass-by-value**. For objects, the *value* being passed is the *reference address* copied into the method parameter.

---

## 1.5 Anonymous Objects

An object created **without storing its reference in a variable**. Useful for **one-time method calls**; eligible for Garbage Collection immediately after the statement finishes.

```java
class Greeter {
    void greet(String user) {
        System.out.println("Welcome, " + user + "!");
    }
}

public class AnonymousObjectDemo {
    public static void main(String[] args) {
        // Anonymous object — used once, cannot be reused
        new Greeter().greet("Dev Team");

        // Common real-world use: passing inline helper or exception
        throw new IllegalArgumentException("Sample anonymous exception");
    }
}
```

---

## 1.6 Instance and Static Variables

| Feature | Instance Variable | Static Variable (`class` variable) |
| :--- | :--- | :--- |
| **Declared** | Inside class, outside methods, no `static` | Inside class, outside methods, with `static` |
| **Memory Location** | **Heap** (inside each object) | **Method Area / Metaspace** (single shared copy per class) |
| **Copies** | One per object | **One shared copy** across all objects |
| **Lifetime** | Created with object, destroyed by GC | Created when class loads, destroyed when class unloads |
| **Default Value** | Yes (`0`, `0.0`, `false`, `null`) | Yes (`0`, `0.0`, `false`, `null`) |

```java
class Employee {
    int id;                                 // Instance variable (per object)
    String name;                            // Instance variable (per object)
    static String company = "TechCorp";     // Static variable (shared!)
    static int count = 0;                   // Shared counter

    Employee(String name) {
        this.id = ++count;
        this.name = name;
    }

    void info() {
        System.out.println(id + " | " + name + " | " + company);
    }
}

public class VariablesDemo {
    public static void main(String[] args) {
        Employee e1 = new Employee("Anil");
        Employee e2 = new Employee("Priya");
        Employee.company = "CloudCorp"; // Affects ALL instances!

        e1.info();
        e2.info();
        System.out.println("Total employees: " + Employee.count);
    }
}
```
**Output:**
```text
1 | Anil | CloudCorp
2 | Priya | CloudCorp
Total employees: 2
```

---

## 1.7 Instance and Static Methods

| Feature | Instance Method | Static Method |
| :--- | :--- | :--- |
| **Called on** | Object reference (`obj.method()`) | Class name (`ClassName.method()`) |
| **Can access instance members?** | **Yes** | **No** (no `this` reference!) |
| **Can access static members?** | **Yes** | **Yes** |
| **Can use `this` / `super`?** | **Yes** | **No** |
| **Overridable?** | **Yes** (Runtime Polymorphism) | **No** (Method Hiding only) |

```java
class MathHelper {
    int multiplier = 10; // instance

    // Instance method: needs object state
    int scale(int x) {
        return x * multiplier;
    }

    // Static method: stateless utility
    static int add(int a, int b) {
        // Cannot access 'multiplier' or 'this' here!
        return a + b;
    }
}

public class MethodsDemo {
    public static void main(String[] args) {
        System.out.println("Sum: " + MathHelper.add(4, 6));
        MathHelper helper = new MathHelper();
        System.out.println("Scaled: " + helper.scale(5));
    }
}
```

---

## 1.8 Local Variables

Declared **inside a method, constructor, or block** `{ }`.
- Stored on the **Stack frame** (for primitives/references; objects they point to live on Heap).
- **NO default value** — compiler rejects uninitialized local variables!
- Cannot have access modifiers (`public`, `private`, `protected`) or `static`.
- Scope ends immediately at the closing brace `}`.

```java
public class LocalVarDemo {
    public static void main(String[] args) {
        int total;
        // System.out.println(total); // COMPILE ERROR: variable total might not have been initialized
        total = 100;

        if (total > 50) {
            int bonus = 20; // Block-scoped local variable
            System.out.println("Inside if: " + (total + bonus));
        }
        // System.out.println(bonus); // COMPILE ERROR: cannot find symbol 'bonus'
    }
}
```

---

# Part B — Module 2: Constructors (10/10)

A **constructor** is a special block invoked automatically when an object is created using `new`. Its job is to **initialize the object's state**.
- Name **must match** the class name exactly.
- **No return type** (not even `void`).
- Cannot be `abstract`, `static`, `final`, or `synchronized`.

---

## 2.1 Default Constructor

If you write **zero** constructors in a class, the **Java compiler (`javac`) automatically inserts** a hidden default constructor with:
- Same visibility as the class.
- Zero parameters.
- First line `super();`.

```java
class Book {
    String title;
    int pages;
    // Compiler secretly adds:
    // Book() { super(); }
}

public class DefaultCtorDemo {
    public static void main(String[] args) {
        Book b = new Book();
        System.out.println(b.title + ", " + b.pages); // null, 0
    }
}
```
> [!WARNING]
> As soon as you define **any** constructor (even parameterized), the compiler **stops** generating the default constructor!

---

## 2.2 No-Argument Constructor

Explicitly written by the programmer with `0` parameters — lets you set custom defaults or run setup logic.

```java
class Config {
    String env;
    int timeoutMs;

    Config() { // Explicit no-arg constructor
        this.env = "DEV";
        this.timeoutMs = 3000;
    }
}
```

---

## 2.3 Parameterized Constructor

Accepts arguments so every object starts in a **valid, meaningful state**.

```java
class User {
    String username;
    String role;

    User(String username, String role) {
        this.username = username;
        this.role = role;
    }
}
```

---

## 2.4 Copy Constructor Pattern

Java does not provide a built-in C++ style copy constructor, so you **write one manually** taking an object of the same class. Safer and cleaner than `clone()`.

```java
class Address {
    String city;
    Address(String city) { this.city = city; }
    Address(Address other) { this.city = other.city; } // Deep copy helper
}

class Customer {
    String name;
    Address address;

    Customer(String name, Address address) {
        this.name = name;
        this.address = address;
    }

    // Copy Constructor (performs deep copy of Address!)
    Customer(Customer other) {
        this.name = other.name;
        this.address = new Address(other.address);
    }
}

public class CopyCtorDemo {
    public static void main(String[] args) {
        Customer c1 = new Customer("Neha", new Address("Pune"));
        Customer c2 = new Customer(c1);
        c2.address.city = "Mumbai";

        System.out.println("c1 city: " + c1.address.city); // Pune (independent!)
        System.out.println("c2 city: " + c2.address.city); // Mumbai
    }
}
```

---

## 2.5 Constructor Overloading

Multiple constructors in the same class with **different parameter lists** (number, type, or order of parameters).

```java
class Rectangle {
    double width, height;

    Rectangle() { this(1, 1); }                       // Unit square
    Rectangle(double side) { this(side, side); }      // Square
    Rectangle(double width, double height) {          // General rectangle
        this.width = width;
        this.height = height;
    }

    double area() { return width * height; }
}
```

---

## 2.6 Constructor Chaining

Calling one constructor from another to **eliminate duplicated initialization logic**:
- **Same class:** `this(...)` (must be the **first statement**).
- **Parent class:** `super(...)` (must be the **first statement**).
- You **cannot** use both `this()` and `super()` in the same constructor.

```mermaid
sequenceDiagram
    participant Main
    participant C1 as Order()
    participant C2 as Order(String)
    participant C3 as Order(String, int, String)
    participant Obj as Object()

    Main->>C1: new Order()
    C1->>C2: this("UNKNOWN")
    C2->>C3: this("UNKNOWN", 1, "INR")
    C3->>Obj: super()
    Obj-->>C3: returns
    C3-->>C2: initializes fields
    C2-->>C1: returns
    C1-->>Main: ready Order object
```

```java
class Order {
    String item;
    int qty;
    String currency;

    Order() {
        this("UNKNOWN");
    }

    Order(String item) {
        this(item, 1, "INR");
    }

    Order(String item, int qty, String currency) {
        super(); // Optional, implicitly inserted if omitted
        this.item = item;
        this.qty = qty;
        this.currency = currency;
        System.out.println("Order created: " + item + " x" + qty + " (" + currency + ")");
    }
}
```

---

## 2.7 Private Constructor

Restricts object creation from outside the class. Used for:
1. **Singleton pattern** (only one instance exists).
2. **Utility classes** (e.g., `java.lang.Math`, `java.util.Collections`) that hold only static methods.
3. **Static factory methods** where creation must be controlled.

```java
final class AppConstants {
    public static final String APP_NAME = "CoreJavaLMS";

    private AppConstants() {
        throw new AssertionError("Cannot instantiate utility class");
    }
}
```

---

## 2.8 Instance Initialization Block (IIB)

An unnamed block `{ ... }` directly inside a class body.
- Runs **every time** an object is created.
- Compiler copies IIB code into the beginning of **every constructor** right after `super()`.
- Runs in **top-to-bottom order** in the source file.

```java
class Session {
    String id;

    { // Instance Initialization Block
        System.out.println("IIB: Preparing session resources...");
    }

    Session() { System.out.println("Constructor: Session()"); }
    Session(String id) { this.id = id; System.out.println("Constructor: Session(id)"); }
}
```

---

## 2.9 Static Initialization Block (SIB)

A block marked `static { ... }` directly inside a class body.
- Runs **exactly ONCE** when the class is first loaded into JVM memory.
- Used to initialize complex `static` data (e.g., loading config properties, initializing static maps).
- Cannot access instance members.

```java
import java.util.*;

class CurrencyRegistry {
    static final Map<String, String> SYMBOLS = new HashMap<>();

    static {
        SYMBOLS.put("INR", "₹");
        SYMBOLS.put("USD", "$");
        SYMBOLS.put("EUR", "€");
        System.out.println("SIB: CurrencyRegistry loaded once.");
    }
}
```

---

## 2.10 Object Initialization Order (Exact JVM Execution Order!)

> [!IMPORTANT]
> This is one of the **most frequently asked Java interview questions**!

```mermaid
flowchart TD
    A["1. Parent Static Variables & Static Blocks\n(top-to-bottom, ONCE on class load)"] --> B["2. Child Static Variables & Static Blocks\n(top-to-bottom, ONCE on class load)"]
    B --> C["3. Parent Instance Variables & Instance Blocks\n(top-to-bottom, EVERY 'new')"]
    C --> D["4. Parent Constructor Body"]
    D --> E["5. Child Instance Variables & Instance Blocks\n(top-to-bottom, EVERY 'new')"]
    E --> F["6. Child Constructor Body"]
```

```java
class Parent {
    static int pStatic = print("1. Parent static var");
    static { print("2. Parent static block"); }

    int pInst = print("5. Parent instance var");
    { print("6. Parent instance block"); }

    Parent() { print("7. Parent constructor"); }

    static int print(String msg) {
        System.out.println(msg);
        return 1;
    }
}

class Child extends Parent {
    static int cStatic = print("3. Child static var");
    static { print("4. Child static block"); }

    int cInst = print("8. Child instance var");
    { print("9. Child instance block"); }

    Child() { print("10. Child constructor"); }

    public static void main(String[] args) {
        System.out.println("--- Creating first Child ---");
        new Child();
        System.out.println("--- Creating second Child ---");
        new Child(); // Static blocks do NOT run again!
    }
}
```
**Output:**
```text
1. Parent static var
2. Parent static block
3. Child static var
4. Child static block
--- Creating first Child ---
5. Parent instance var
6. Parent instance block
7. Parent constructor
8. Child instance var
9. Child instance block
10. Child constructor
--- Creating second Child ---
5. Parent instance var
6. Parent instance block
7. Parent constructor
8. Child instance var
9. Child instance block
10. Child constructor
```
