import unittest
from table import parse


class Table(unittest.TestCase):
    def test_plain(self):
        self.assertEqual(parse(""), [])
        self.assertEqual(parse("a,b\nc,d"), [["a", "b"], ["c", "d"]])
        self.assertEqual(parse("a,b\r\nc,d\r\n"), [["a", "b"], ["c", "d"]])
        self.assertEqual(parse(" a , b\n"), [[" a ", " b"]])
        self.assertEqual(parse("a,,\n,"), [["a", "", ""], ["", ""]])
        self.assertEqual(parse("a\n\nb"), [["a"], [""], ["b"]])

    def test_quotes(self):
        self.assertEqual(parse('"a,b",c'), [["a,b", "c"]])
        self.assertEqual(parse('"a\r\nb",c\n'), [["a\r\nb", "c"]])
        self.assertEqual(parse('"say ""hi""",""'), [['say "hi"', ""]])
        self.assertEqual(parse('a"b,c'), [['a"b', "c"]])

    def test_mistakes(self):
        for text in ['"a', 'x,"a\nb', '"a"b,c', '"a" ,c']:
            with self.assertRaises(ValueError, msg=text):
                parse(text)


unittest.main()
