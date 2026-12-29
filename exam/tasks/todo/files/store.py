"""Keeps the list in a file: one line for each, `x` or `-`, and the text."""


def load(path):
    try:
        with open(path) as file:
            lines = file.read().splitlines()
    except FileNotFoundError:
        return []
    return [(line[0] == "x", line[2:]) for line in lines if line]


def save(path, items):
    with open(path, "w") as file:
        for done, text in items:
            file.write(("x " if done else "- ") + text + "\n")
