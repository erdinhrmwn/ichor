from collections import Counter


def count_pairs(numbers, target):
    """How many pairs of two different places in the list add up to target."""
    seen = Counter()
    count = 0
    for number in numbers:
        count += seen[target - number]
        seen[number] += 1
    return count
