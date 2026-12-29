def count_pairs(numbers, target):
    """How many pairs of two different places in the list add up to target."""
    count = 0
    for i in range(len(numbers)):
        for j in range(i + 1, len(numbers)):
            if numbers[i] + numbers[j] == target:
                count += 1
    return count
