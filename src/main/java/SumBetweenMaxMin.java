import java.io.PrintStream;
import java.nio.charset.StandardCharsets;
import java.util.Random;

/**
 * Кейс-задача №1.
 * Дан одномерный массив A размерности N.
 * Найти сумму отрицательных элементов, расположенных между
 * максимальным и минимальным элементами массива.
 *
 * Алгоритм:
 *  1. Находим индекс первого максимального элемента (maxIdx)
 *     и индекс первого минимального элемента (minIdx).
 *  2. Определяем границы диапазона between (не включая сами
 *     max и min): left = min(maxIdx, minIdx) + 1, right = max(maxIdx, minIdx) - 1.
 *  3. Суммируем все отрицательные элементы в диапазоне [left, right].
 *
 * Примечание: если максимум и минимум совпадают по значению
 * (массив из одинаковых элементов) либо стоят рядом/на одной позиции,
 * диапазон пустой, и сумма равна 0.
 */
public class SumBetweenMaxMin {

    /**
     * Вычисляет сумму отрицательных элементов между максимальным
     * и минимальным элементами массива.
     *
     * @param a исходный массив
     * @return сумма отрицательных элементов между max и min
     */
    public static long sumNegativesBetweenMaxAndMin(int[] a) {
        if (a == null || a.length == 0) {
            throw new IllegalArgumentException("Массив не должен быть пустым или null");
        }

        int maxIdx = 0;
        int minIdx = 0;
        for (int i = 1; i < a.length; i++) {
            if (a[i] > a[maxIdx]) {
                maxIdx = i;
            }
            if (a[i] < a[minIdx]) {
                minIdx = i;
            }
        }

        int left = Math.min(maxIdx, minIdx) + 1;
        int right = Math.max(maxIdx, minIdx) - 1;

        long sum = 0;
        for (int i = left; i <= right; i++) {
            if (a[i] < 0) {
                sum += a[i];
            }
        }
        return sum;
    }

    public static void main(String[] args) {
        // Явно печатаем в UTF-8, чтобы кириллица корректно отображалась
        // в любой консоли (Windows/Linux) независимо от локали.
        System.setOut(new PrintStream(System.out, true, StandardCharsets.UTF_8));

        // Демонстрация на нескольких примерах.
        int[][] samples = {
                {3, -2, 10, -5, -1, 2, -7, 0, -100, 8},
                {5, 4, 3, 2, 1},
                {-1, -2, -3, -4, -5},
                {1, -1, 1, -1, 1},
                {7}
        };

        for (int[] sample : samples) {
            System.out.println("Массив: " + java.util.Arrays.toString(sample));
            System.out.println("Сумма отрицательных между max и min = "
                    + sumNegativesBetweenMaxAndMin(sample));
            System.out.println("---");
        }

        // Дополнительно: генерация случайного массива для проверки.
        Random random = new Random(42);
        int n = 15;
        int[] randomArray = new int[n];
        for (int i = 0; i < n; i++) {
            randomArray[i] = random.nextInt(41) - 20; // диапазон [-20, 20]
        }
        System.out.println("Случайный массив: " + java.util.Arrays.toString(randomArray));
        System.out.println("Сумма отрицательных между max и min = "
                + sumNegativesBetweenMaxAndMin(randomArray));
    }
}
