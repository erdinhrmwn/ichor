import random
import signal
import time
import unittest

from pairs import count_pairs


# What is still slow after this long is slow enough to fail.
signal.alarm(20)


def slowly(numbers, target):
    return sum(a + b == target for i, a in enumerate(numbers) for b in numbers[i + 1 :])


class Pairs(unittest.TestCase):
    def test_same(self):
        self.assertEqual(count_pairs([], 1), 0)
        self.assertEqual(count_pairs([2], 4), 0)
        self.assertEqual(count_pairs([2, 2, 2, 2], 4), 6)
        random.seed(7)
        for _ in range(200):
            numbers = [random.randint(-5, 5) for _ in range(random.randint(0, 30))]
            target = random.randint(-10, 10)
            before = list(numbers)
            self.assertEqual(count_pairs(numbers, target), slowly(before, target))
            self.assertEqual(numbers, before)

    def test_fast(self):
        numbers = [i % 50000 for i in range(200000)]
        start = time.time()
        self.assertEqual(count_pairs(numbers, 49999), 400000)
        self.assertLess(time.time() - start, 2)


unittest.main()
