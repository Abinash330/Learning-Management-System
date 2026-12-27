# Module 11 & 12: SOLID Principles (5) & Design Patterns (9)

> Back to ****Master Index & 30-Day Roadmap****

---

# Part A — Module 11: SOLID Principles (5/5)

```mermaid
flowchart TB
    S["S — Single Responsibility\nOne class, one reason to change"]
    O["O — Open/Closed\nOpen for extension, closed for modification"]
    L["L — Liskov Substitution\nSubtypes must honor parent contracts"]
    I["I — Interface Segregation\nSmall, focused interfaces"]
    D["D — Dependency Inversion\nDepend on abstractions, not concretions"]
    S --> O --> L --> I --> D
```

---

## 11.1 Single Responsibility Principle (SRP)

> A class should have **only ONE reason to change** (one cohesive job).

- **Bad:** `Invoice` computes total + prints PDF + saves to file + sends email.
- **Good:** Split into focused classes:

```java
class Invoice {
    double amount;
    Invoice(double amount) { this.amount = amount; }
    double totalWithTax() { return amount * 1.18; }
}
class InvoicePrinter { void print(Invoice inv) { System.out.println("Total: " + inv.totalWithTax()); } }
class InvoiceRepository { void save(Invoice inv) { System.out.println("Saved invoice"); } }
```

---

## 11.2 Open/Closed Principle (OCP)

> Open for **extension**, closed for **modification** — add new behavior by adding a new class instead of editing a huge `if-else` chain.

```java
// GOOD: Adding CryptoDiscount never modifies CheckoutService!
interface Discount { double apply(double amount); }

class NoDiscount implements Discount { public double apply(double a) { return a; } }
class VipDiscount implements Discount { public double apply(double a) { return a * 0.85; } }

class CheckoutService {
    double finalPrice(double amount, Discount discount) {
        return discount.apply(amount);
    }
}
```

---

## 11.3 Liskov Substitution Principle (LSP)

> Any subclass object must be safely substitutable for its parent **without breaking expected behavior**.

- **Classic Violation:** `Square extends Rectangle` — calling `setWidth(5); setHeight(4);` surprises code expecting `area() == 20` (gets `16`!).
- **Classic Violation 2:** `Ostrich extends Bird` throwing `UnsupportedOperationException` in `fly()`.
- **Fix:** Split the hierarchy cleanly!

```java
interface Bird { void eat(); }
interface FlyingBird extends Bird { void fly(); }

class Sparrow implements FlyingBird {
    public void eat() {}
    public void fly() { System.out.println("Flying high!"); }
}
class Ostrich implements Bird {
    public void eat() {} // No broken fly() method!
}
```

---

## 11.4 Interface Segregation Principle (ISP)

> Clients should **never be forced to implement methods they don't use**. Prefer small, role-specific interfaces over one "fat" interface.

```java
// BAD: interface Worker { void code(); void manageTeam(); void attendMeeting(); }
// GOOD: Split into focused interfaces
interface Workable { void work(); }
interface Codable { void writeCode(); }
interface Manageable { void conductReview(); }

class SoftwareEngineer implements Workable, Codable {
    public void work() {}
    public void writeCode() {}
}
```

---

## 11.5 Dependency Inversion Principle (DIP)

> High-level business modules should **depend on interfaces (abstractions)**, NOT low-level concrete classes. *(This is the exact foundation of Spring Dependency Injection!)*

```java
interface Database { void save(String data); }

class FileDatabase implements Database {
    public void save(String data) { System.out.println("Saved to file: " + data); }
}

class UserService {
    private final Database db; // Depends on abstraction!

    UserService(Database db) { // Constructor Injection
        this.db = db;
    }

    void register(String user) { db.save(user); }
}
```

---

# Part B — Module 12: Design Patterns (9/9)

| Category | Patterns Covered | Core Intent |
| :--- | :--- | :--- |
| **Creational** (how objects are built) | **Singleton**, **Factory**, **Abstract Factory**, **Builder** | Decouple & control object creation |
| **Structural** (how objects compose) | **Adapter**, **Decorator** | Combine interfaces & add features flexibly |
| **Behavioral** (how objects collaborate) | **Strategy**, **Observer**, **Template Method** | Organize runtime behavior & communication |

---

## 12.1 Singleton Pattern (Thread-Safe Bill Pugh / Double-Checked)

Ensures **only ONE instance** of a class exists across the entire JVM with a global access point.

```java
public final class AppConfig {
    private final String env = "PROD";
    private AppConfig() {} // Prevent external new

    // Bill Pugh Static Holder: lazy, thread-safe, zero synchronization overhead!
    private static final class Holder {
        private static final AppConfig INSTANCE = new AppConfig();
    }

    public static AppConfig getInstance() {
        return Holder.INSTANCE;
    }

    public String getEnv() { return env; }
}
```
> [!TIP]
> For serialization-safe and reflection-proof singletons, a single-element `enum Singleton { INSTANCE; }` is the simplest approach recommended in *Effective Java*.

---

## 12.2 Factory Method Pattern

Centralizes object creation so callers ask for an **interface**, not `new ConcreteClass()`.

```mermaid
flowchart LR
    Client --> F["NotificationFactory.create('SMS')"]
    F --> E["EmailNotification"]
    F --> S["SmsNotification"]
    F --> P["PushNotification"]
```

```java
interface Notification { void send(String msg); }
class EmailNotification implements Notification { public void send(String m) { System.out.println("Email: " + m); } }
class SmsNotification implements Notification { public void send(String m) { System.out.println("SMS: " + m); } }

class NotificationFactory {
    static Notification create(String type) {
        return switch (type.toUpperCase()) {
            case "EMAIL" -> new EmailNotification();
            case "SMS"   -> new SmsNotification();
            default -> throw new IllegalArgumentException("Unknown type: " + type);
        };
    }
}
```

---

## 12.3 Abstract Factory Pattern

A **factory of factories** that creates **families of related objects** that must work together (e.g., Dark UI Theme vs Light UI Theme components).

```java
interface Button { void render(); }
interface Checkbox { void render(); }

interface UiFactory {
    Button createButton();
    Checkbox createCheckbox();
}

class DarkFactory implements UiFactory {
    public Button createButton() { return () -> System.out.println("Dark Button"); }
    public Checkbox createCheckbox() { return () -> System.out.println("Dark Checkbox"); }
}

class LightFactory implements UiFactory {
    public Button createButton() { return () -> System.out.println("Light Button"); }
    public Checkbox createCheckbox() { return () -> System.out.println("Light Checkbox"); }
}
```

---

## 12.4 Builder Pattern

Constructs complex **immutable objects step-by-step**, avoiding unreadable "telescoping constructors" with 8+ parameters.

```java
class UserAccount {
    private final String username; // required
    private final String email;    // required
    private final String phone;    // optional
    private final boolean active;  // optional

    private UserAccount(Builder b) {
        this.username = b.username;
        this.email = b.email;
        this.phone = b.phone;
        this.active = b.active;
    }

    static class Builder {
        private final String username;
        private final String email;
        private String phone = "N/A";
        private boolean active = true;

        Builder(String username, String email) {
            this.username = username;
            this.email = email;
        }
        Builder phone(String p) { this.phone = p; return this; }
        Builder active(boolean a) { this.active = a; return this; }
        UserAccount build() { return new UserAccount(this); }
    }

    public static void main(String[] args) {
        UserAccount u = new UserAccount.Builder("rohan", "rohan@mail.com")
                .phone("9999999999")
                .active(true)
                .build();
        System.out.println("Built: " + u.username + " (" + u.phone + ")");
    }
}
```

---

## 12.5 Strategy Pattern

Encapsulates interchangeable algorithms behind a common interface so behavior can be **swapped dynamically at runtime**.

```java
interface PaymentStrategy { void pay(double amount); }

class CardStrategy implements PaymentStrategy {
    public void pay(double a) { System.out.println("Paid " + a + " via Card"); }
}
class UpiStrategy implements PaymentStrategy {
    public void pay(double a) { System.out.println("Paid " + a + " via UPI"); }
}

class ShoppingCart {
    private PaymentStrategy strategy;
    void setStrategy(PaymentStrategy strategy) { this.strategy = strategy; }
    void checkout(double total) { strategy.pay(total); }
}
```

---

## 12.6 Observer Pattern

One **Subject (Publisher)** notifies **multiple Observers (Subscribers)** automatically whenever its state changes (foundation of event listeners & pub-sub!).

```mermaid
sequenceDiagram
    participant Pub as OrderPublisher
    participant O1 as EmailListener
    participant O2 as SmsListener

    Pub->>Pub: placeOrder("ORD-101")
    Pub->>O1: onOrderPlaced("ORD-101")
    Pub->>O2: onOrderPlaced("ORD-101")
```

```java
import java.util.*;

interface OrderListener { void onOrderPlaced(String orderId); }

class OrderPublisher {
    private final List<OrderListener> listeners = new ArrayList<>();
    void subscribe(OrderListener l) { listeners.add(l); }

    void placeOrder(String orderId) {
        System.out.println("Order placed: " + orderId);
        listeners.forEach(l -> l.onOrderPlaced(orderId));
    }
}
```

---

## 12.7 Adapter Pattern

Converts an **incompatible interface** into the interface your client expects (just like a travel power plug adapter!).

```java
interface MediaPlayer { void play(String file); }

class LegacyAudioPlayer { // Incompatible third-party API
    void playWavFile(String path) { System.out.println("Playing WAV: " + path); }
}

class AudioAdapter implements MediaPlayer {
    private final LegacyAudioPlayer legacy = new LegacyAudioPlayer();
    @Override
    public void play(String file) { legacy.playWavFile(file); }
}
```

---

## 12.8 Decorator Pattern

Wraps an object inside another object implementing the **same interface** to dynamically **stack extra behavior** without subclass explosion (e.g., `new BufferedInputStream(new FileInputStream(...))`).

```java
interface Coffee { double cost(); String desc(); }

class SimpleCoffee implements Coffee {
    public double cost() { return 50; }
    public String desc() { return "Coffee"; }
}

abstract class CoffeeDecorator implements Coffee {
    protected final Coffee wrapped;
    CoffeeDecorator(Coffee wrapped) { this.wrapped = wrapped; }
}

class MilkDecorator extends CoffeeDecorator {
    MilkDecorator(Coffee c) { super(c); }
    public double cost() { return wrapped.cost() + 15; }
    public String desc() { return wrapped.desc() + " + Milk"; }
}

// Usage: Coffee c = new MilkDecorator(new SimpleCoffee()); -> "Coffee + Milk", 65.0
```

---

## 12.9 Template Method Pattern

Defines the **fixed skeleton of an algorithm** in an abstract base class (`final` method), letting subclasses customize **specific steps** without changing the overall sequence.

```java
abstract class DataExporter {
    // Template method (final so sequence cannot be broken!)
    public final void export() {
        readData();
        formatData();
        writeOutput();
    }

    protected void readData() { System.out.println("Reading raw records..."); }
    protected abstract void formatData();  // Subclass step
    protected void writeOutput() { System.out.println("Writing file to disk."); }
}

class CsvExporter extends DataExporter {
    @Override protected void formatData() { System.out.println("Formatting as CSV rows."); }
}

class JsonExporter extends DataExporter {
    @Override protected void formatData() { System.out.println("Formatting as JSON array."); }
}
```
