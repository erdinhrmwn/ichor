import json
import os
import subprocess
import sys
import tempfile
import unittest


class Todo(unittest.TestCase):
    def setUp(self):
        self.file = os.path.join(tempfile.mkdtemp(), "list")

    def run_it(self, *args):
        env = dict(os.environ, TODO_FILE=self.file)
        done = subprocess.run([sys.executable, "todo.py", *args], env=env, capture_output=True, text=True)
        return done.returncode, done.stdout

    def fill(self):
        for text in ["milk", 'say "hi" é', "bread"]:
            self.run_it("add", text)
        self.run_it("done", "1")

    def test_as_before(self):
        self.assertEqual(self.run_it("list"), (0, "nothing to do\n"))
        self.fill()
        self.assertEqual(self.run_it("list"), (0, '1 [x] milk\n2 [ ] say "hi" é\n3 [ ] bread\n'))
        self.assertEqual(self.run_it("list", "--what")[0], 2)

    def test_json(self):
        self.assertEqual(json.loads(self.run_it("list", "--json")[1]), [])
        self.fill()
        all = json.loads(self.run_it("list", "--json")[1])
        self.assertEqual(all[0], {"id": 1, "text": "milk", "done": True})
        self.assertEqual([one["text"] for one in all], ["milk", 'say "hi" é', "bread"])

    def test_open(self):
        self.fill()
        # The numbers stay those that `done` takes.
        self.assertEqual(self.run_it("list", "--open"), (0, '2 [ ] say "hi" é\n3 [ ] bread\n'))
        for args in [("--open", "--json"), ("--json", "--open")]:
            self.assertEqual([one["id"] for one in json.loads(self.run_it("list", *args)[1])], [2, 3])
        for id in "23":
            self.run_it("done", id)
        self.assertEqual(self.run_it("list", "--open"), (0, "nothing to do\n"))


unittest.main()
