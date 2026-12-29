import importlib
import os


def load(mode=None):
    return importlib.import_module("app.config." + (mode or os.environ.get("MODE", "base")))
