# Module 5 & 6: Inheritance (9) & Polymorphism (10)

> Back to ****Master Index & 30-Day Roadmap****

---

# Part A — Module 5: Inheritance (9/9)

> **Inheritance** lets a child class (subclass) acquire fields and methods from a parent class (superclass) using `extends` — modeling an **IS-A** relationship and enabling code reuse + polymorphism.

### Visual Map: All 5 Types of Inheritance in Java

```mermaid
classDiagram
    class A1["Animal"]
    class B1["Dog"]
    A1 <|-- B1 : 1. Single

    class A2["LivingThing"]
    class B2["Mammal"]
    class C2["Human"]
    A2 <|-- B2 : 2. Multilevel
    B2 <|-- C2

    class P3["Employee"]
    class D3["Developer"]
    class M3["Manager"]
    P3 <|-- D3 : 3. Hierarchical
    P3 <|-- M3

    class Camera {
        <<interface>>
    }
    class Phone {
        <<interface>>
    }
    class SmartPhone
    Camera <|.. SmartPhone : 4. Multiple (interfaces)
    Phone <|.. SmartPhone

    class Device
    class Wifi {
        <<interface>>
    }
    class Bluetooth {
        <<interface>>
    }
    class Tablet
    Device <|-- Tablet : 5. Hybrid
    Wifi <|.. Tablet
    Bluetooth <|.. Tablet
```

---

## 5.1 Single Inheritance

One child class extends **one** parent class.

```java
class Employee {
    String name;
    double baseSalary;

    Employee(String name, double baseSalary) {
        this.name = name;
        this.baseSalary = baseSalary;
    }

    double calculatePay() { return baseSalary; }
}

class Developer extends Employee {
    double bonus;

    Developer(String name, double baseSalary, double bonus) {
        super(name, baseSalary);
        this.bonus = bonus;
    }

    @Override
    double calculatePay() { return baseSalary + bonus; }
}
```

---

## 5.2 Multilevel Inheritance

A chain where **C extends B**, and **B extends A**.

```java
class GrandParent { void house() { System.out.println("GrandParent's house"); } }
class Parent extends GrandParent { void car() { System.out.println("Parent's car"); } }
class Child extends Parent { void bike() { System.out.println("Child's bike"); } }

public class MultilevelDemo {
    public static void main(String[] args) {
        Child c = new Child();
        c.house();
        c.car();
        c.bike();
    }
}
```

---

## 5.3 Hierarchical Inheritance

Multiple sibling child classes share **one common parent class**.

```java
class BankAccount {
    double balance;
    void deposit(double amt) { balance += amt; }
}

class SavingsAccount extends BankAccount {
    double interestRate = 0.04;
}

class CurrentAccount extends BankAccount {
    double overdraftLimit = 50000;
}
```

---

## 5.4 Multiple Inheritance through Interfaces

Java **forbids** a class from extending two classes (`class C extends A, B`) to avoid the **Diamond Problem** (ambiguous parent state/method). Instead, a class can `implements` **multiple interfaces**.

If two interfaces define the **same `default` method**, the implementing class **must override it** and resolve the conflict explicitly using `InterfaceName.super.method()`.

```java
interface Logger {
    default void log(String msg) { System.out.println("[Logger] " + msg); }
}

interface Auditor {
    default void log(String msg) { System.out.println("[Auditor] " + msg); }
}

class PaymentService implements Logger, Auditor {
    @Override
    public void log(String msg) {
        Logger.super.log(msg);  // Explicitly pick / combine
        Auditor.super.log(msg);
    }
}
```

---

## 5.5 Hybrid Inheritance through Interfaces

A combination of two or more inheritance types (e.g., **Single/Hierarchical** + **Multiple via interfaces**).

```java
class ElectronicDevice {
    void powerOn() { System.out.println("Power ON"); }
}

interface WifiEnabled { void connectWifi(String ssid); }
interface BluetoothEnabled { void pair(String device); }

class SmartTV extends ElectronicDevice implements WifiEnabled, BluetoothEnabled {
    @Override public void connectWifi(String ssid) { System.out.println("Connected to " + ssid); }
    @Override public void pair(String device) { System.out.println("Paired with " + device); }
}
```

---

## 5.6 IS-A Relationship

Inheritance must pass the strict **"IS-A" semantic test**:
- `Dog` **IS-A** `Animal` (Valid!)
- `SavingsAccount` **IS-A** `BankAccount` (Valid!)
- `Car` **IS-A** `Engine` (WRONG! A `Car` **HAS-A** `Engine` → use Composition!)

> [!WARNING]
> **Constructors, `private` fields/methods, and `static` initialization blocks are NOT inherited.** (Though a child constructor invokes the parent constructor via `super()`.)

---

## 5.7 Constructor Execution in Inheritance

Constructors always execute **top-down** — from `Object` → Parent → Child — so the parent portion of the object is completely initialized before the child touches it.

```mermaid
sequenceDiagram
    participant Main
    participant C as Manager()
    participant P as Staff()
    participant O as Object()

    Main->>C: new Manager()
    C->>P: super() (implicit or explicit)
    P->>O: super()
    O-->>P: ready
    Note over P: Staff fields & body run
    P-->>C: ready
    Note over C: Manager fields & body run
    C-->>Main: complete Manager instance
```

```java
class Staff {
    Staff(String dept) { System.out.println("1. Staff ctor: " + dept); }
}

class Manager extends Staff {
    Manager(String dept, int teamSize) {
        super(dept); // MUST be first line
        System.out.println("2. Manager ctor: team of " + teamSize);
    }

    public static void main(String[] args) {
        new Manager("Engineering", 8);
    }
}
```

---

## 5.8 Upcasting

Assigning a **child object** to a **parent reference**.
- **Implicit & always safe** (widening in hierarchy).
- Reference type decides **which methods are visible** at compile time; actual object type decides **which overridden method runs** at runtime.

```java
Employee e = new Developer("Asha", 80000, 15000); // Implicit Upcasting!
System.out.println(e.calculatePay()); // Runs Developer's version -> 95000.0
// System.out.println(e.bonus);       // COMPILE ERROR: bonus not in Employee reference
```

---

## 5.9 Downcasting

Casting a **parent reference back to a child type** to access child-specific members.
- **Explicit** (`(Developer) e`).
- **Unsafe without `instanceof`!** Throws `ClassCastException` at runtime if the actual object is not that subtype.

```java
Employee e1 = new Developer("Asha", 80000, 15000);
Employee e2 = new Employee("Raj", 50000);

// SAFE downcasting with pattern matching instanceof
if (e1 instanceof Developer d) {
    System.out.println("Developer bonus: " + d.bonus);
}

// UNSAFE (commented out because it crashes!):
// Developer wrong = (Developer) e2; // ClassCastException at runtime!
```

---

# Part B — Module 6: Polymorphism (10/10)

> **Polymorphism** = *"Many forms."* One method name or parent reference behaves differently depending on **compile-time arguments** (overloading) or **runtime object type** (overriding).

```mermaid
flowchart TB
    POLY["Polymorphism in Java"]
    POLY --> CT["Compile-Time Polymorphism\n(Static / Early Binding)\n-> Method Overloading"]
    POLY --> RT["Runtime Polymorphism\n(Dynamic / Late Binding)\n-> Method Overriding\n-> Dynamic Method Dispatch"]
```

---

## 6.1 Compile-Time Polymorphism

Resolved completely by the **compiler (`javac`)** based on the **reference type** and **method signature** (method name + parameter list). Includes:
- Method overloading
- Constructor overloading
- `static`, `private`, and `final` method calls

---

## 6.2 Runtime Polymorphism

Resolved by the **JVM at runtime** based on the **actual object created on the Heap** (not the reference variable's type). Achieved via **Method Overriding + Upcasting**.

---

## 6.3 Method Overloading

Same class (or subclass), **same method name**, **different parameter list** (count, type, or order). Return type alone **cannot** overload a method!

```java
class Calculator {
    int add(int a, int b) { return a + b; }
    int add(int a, int b, int c) { return a + b + c; }
    double add(double a, double b) { return a + b; }
    String add(String a, int b) { return a + b; }
}
```
> [!TIP]
> **Type promotion rule:** `byte -> short -> int -> long -> float -> double` (and `char -> int`). If no exact match exists, compiler prefers widening over autoboxing, and autoboxing over varargs (`int...`).

---

## 6.4 Method Overriding

Subclass provides its **own implementation** of an inherited instance method.

**Mandatory Rules of Overriding:**
1. **Same** method name and **same** parameter list.
2. Return type must be **same or covariant** (subtype).
3. Access modifier **cannot be more restrictive** (e.g., `protected` → `public` OK; `public` → `private` ERROR).
4. Cannot override `private`, `static`, or `final` methods.
5. Checked exceptions cannot be **broader** than parent's declared checked exceptions.
6. Always annotate with **`@Override`** so compiler catches signature typos!

```java
class Payment {
    void pay(double amount) { System.out.println("Generic payment: " + amount); }
}

class CardPayment extends Payment {
    @Override
    void pay(double amount) { System.out.println("Paid " + amount + " via Credit Card"); }
}

class UpiPayment extends Payment {
    @Override
    void pay(double amount) { System.out.println("Paid " + amount + " via UPI"); }
}
```

---

## 6.5 Static Binding vs 6.6 Dynamic Binding

| Dimension | Static Binding (Early) | Dynamic Binding (Late) |
| :--- | :--- | :--- |
| **Resolved when?** | **Compile time** (`javac`) | **Runtime** (JVM) |
| **Decided by?** | **Reference type** | **Actual object type on Heap** |
| **Applies to** | `private`, `static`, `final` methods, **all variables**, overloaded calls | Non-private, non-static, non-final **overridden instance methods** |
| **Performance** | Slightly faster (can be inlined) | Small virtual-table lookup (often JIT-inlined) |

---

## 6.7 Dynamic Method Dispatch (DMD) Architecture

The JVM stores a **virtual method table (vtable)** per class in Method Area. Each object on the Heap points to its class metadata. Calling an overridden method through a parent reference checks the **actual object's vtable** at runtime.

```mermaid
sequenceDiagram
    participant Code as Payment p = new UpiPayment()
    participant Heap as Heap Object (UpiPayment)
    participant VT as UpiPayment vtable

    Code->>Heap: p.pay(500.0)
    Heap->>VT: Lookup pay(double)
    VT-->>Code: Executes UpiPayment.pay(500.0)
```

```java
import java.util.List;

public class DispatchDemo {
    public static void main(String[] args) {
        List<Payment> payments = List.of(new CardPayment(), new UpiPayment(), new Payment());

        for (Payment p : payments) {
            p.pay(500.0); // Same line of code -> 3 different behaviors at runtime!
        }
    }
}
```
**Output:**
```text
Paid 500.0 via Credit Card
Paid 500.0 via UPI
Generic payment: 500.0
```

---

## 6.8 Method Hiding (`static` methods)

When a subclass defines a `static` method with the **same signature** as a parent `static` method, it does **NOT** override — it **hides** the parent method. Dispatch uses the **reference type** (static binding)!

```java
class Base {
    static void show() { System.out.println("Base static show()"); }
    void display() { System.out.println("Base instance display()"); }
}

class Derived extends Base {
    static void show() { System.out.println("Derived static show()"); } // Hiding!
    @Override
    void display() { System.out.println("Derived instance display()"); } // Overriding!
}

public class HidingVsOverrideDemo {
    public static void main(String[] args) {
        Base ref = new Derived();
        ref.show();    // Base static show()       (Reference type wins!)
        ref.display(); // Derived instance display() (Actual object wins!)
    }
}
```

---

## 6.9 Variable Hiding (Field Shadowing)

Variables are **never polymorphic** in Java! If a child declares a field with the same name as a parent field, access is always determined by the **reference type**.

```java
class ParentVar { int x = 10; }
class ChildVar extends ParentVar { int x = 20; }

public class VarHidingDemo {
    public static void main(String[] args) {
        ParentVar pv = new ChildVar();
        ChildVar cv = new ChildVar();
        System.out.println("Parent ref x: " + pv.x); // 10 (NOT 20!)
        System.out.println("Child ref x:  " + cv.x); // 20
    }
}
```

---

## 6.10 Covariant Return Types

Since Java 5, an overriding method may return a **narrower subtype** of the parent method's return type — eliminating unnecessary downcasting for callers!

```java
class Animal {}
class Dog extends Animal {
    void bark() { System.out.println("Woof!"); }
}

class AnimalFactory {
    Animal create() { return new Animal(); }
}

class DogFactory extends AnimalFactory {
    @Override
    Dog create() { return new Dog(); } // Covariant return: Dog IS-A Animal!
}

public class CovariantDemo {
    public static void main(String[] args) {
        DogFactory df = new DogFactory();
        Dog myDog = df.create(); // No cast required!
        myDog.bark();
    }
}
```
