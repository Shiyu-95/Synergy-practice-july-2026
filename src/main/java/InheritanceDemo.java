import java.io.PrintStream;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;

/**
 * Кейс-задача №2.
 * Тестовая программа, демонстрирующая работу методов базового
 * и производного классов: наследование, переопределение методов
 * (override), вызов метода родителя через super, а также
 * полиморфизм (один и тот же вызов работает по-разному в зависимости
 * от реального типа объекта).
 *
 * Предметная область: геометрические фигуры.
 *   Base:      Shape        — общие поля/методы (name, describe(), calculateArea())
 *   Derived:   Circle        — фигура "круг"
 *   Derived:   Rectangle     — фигура "прямоугольник"
 *   Derived:   Square        — наследник Rectangle (частный случай)
 */
public class InheritanceDemo {
    public static void main(String[] args) {
        System.setOut(new PrintStream(System.out, true, StandardCharsets.UTF_8));

        List<Shape> shapes = new ArrayList<>();
        shapes.add(new Circle(3.0));
        shapes.add(new Rectangle(4.0, 5.0));
        shapes.add(new Square(2.5));

        System.out.println("=== Полиморфный вызов метода describe() ===");
        for (Shape s : shapes) {
            // Один и тот же вызов s.describe() выполняет РАЗНЫЙ код
            // в зависимости от фактического (runtime) типа объекта —
            // это и есть демонстрация полиморфизма и переопределения методов.
            System.out.println(s.describe());
        }

        System.out.println();
        System.out.println("=== Суммарная площадь всех фигур ===");
        double total = shapes.stream().mapToDouble(Shape::calculateArea).sum();
        System.out.printf("Итого: %.2f%n", total);

        System.out.println();
        System.out.println("=== Проверка instanceof и приведения типа ===");
        for (Shape s : shapes) {
            if (s instanceof Rectangle r) {
                System.out.println(s.name + " является прямоугольником (или его наследником)");
            } else {
                System.out.println(s.name + " не является прямоугольником");
            }
        }
    }
}

/** Базовый класс. */
abstract class Shape {
    protected final String name;

    protected Shape(String name) {
        this.name = name;
    }

    /** Метод базового класса — будет переопределён в наследниках. */
    public abstract double calculateArea();

    /**
     * Обычный (не абстрактный) метод базового класса.
     * Наследники могут либо использовать его как есть,
     * либо переопределить и вызвать через super.describe().
     */
    public String describe() {
        return String.format("Фигура: %s, площадь = %.2f", name, calculateArea());
    }
}

/** Производный класс №1. */
class Circle extends Shape {
    private final double radius;

    public Circle(double radius) {
        super("Круг");
        this.radius = radius;
    }

    /** Переопределение метода базового класса. */
    @Override
    public double calculateArea() {
        return Math.PI * radius * radius;
    }

    /** Переопределение describe() с вызовом родительской реализации через super. */
    @Override
    public String describe() {
        return super.describe() + String.format(" (радиус = %.2f)", radius);
    }
}

/** Производный класс №2. */
class Rectangle extends Shape {
    protected final double width;
    protected final double height;

    public Rectangle(double width, double height) {
        super("Прямоугольник");
        this.width = width;
        this.height = height;
    }

    @Override
    public double calculateArea() {
        return width * height;
    }

    @Override
    public String describe() {
        return super.describe() + String.format(" (%.2f x %.2f)", width, height);
    }
}

/** Ещё один производный класс — квадрат как частный случай прямоугольника. */
class Square extends Rectangle {
    public Square(double side) {
        super(side, side);
    }
}
