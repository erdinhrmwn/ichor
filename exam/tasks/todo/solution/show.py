"""How the list looks."""

import json


def lines(items, only_open=False):
    shown = numbered(items, only_open)
    if not shown:
        return ["nothing to do"]
    width = len(str(len(items)))
    return [f"{i:>{width}} [{'x' if done else ' '}] {text}" for i, done, text in shown]


def as_json(items, only_open=False):
    return json.dumps([{"id": i, "text": text, "done": done} for i, done, text in numbered(items, only_open)])


def numbered(items, only_open):
    return [(i, done, text) for i, (done, text) in enumerate(items, 1) if not (only_open and done)]
