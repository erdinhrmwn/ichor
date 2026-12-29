import os
import sys

import show
import store

PATH = os.environ.get("TODO_FILE", "todo.txt")


def main(args):
    items = store.load(PATH)
    if args[:1] == ["add"] and len(args) == 2:
        store.save(PATH, items + [(False, args[1])])
    elif args[:1] == ["done"] and len(args) == 2 and args[1].isdigit() and 0 < int(args[1]) <= len(items):
        items[int(args[1]) - 1] = (True, items[int(args[1]) - 1][1])
        store.save(PATH, items)
    elif args == ["list"]:
        print("\n".join(show.lines(items)))
    else:
        print("usage: todo.py add TEXT | done ID | list", file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
