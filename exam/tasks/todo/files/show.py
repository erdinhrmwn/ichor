"""How the list looks."""


def lines(items):
    if not items:
        return ["nothing to do"]
    width = len(str(len(items)))
    return [f"{i:>{width}} [{'x' if done else ' '}] {text}" for i, (done, text) in enumerate(items, 1)]
