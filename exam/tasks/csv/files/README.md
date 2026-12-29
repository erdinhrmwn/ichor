# Tables

`parse(text)` reads a table and returns a list of rows, each of which is a list of texts.

- Rows end with `\n` or `\r\n`. An end after the last row makes no further row. An empty text has no rows.
- Fields are divided by commas. Space around a field belongs to it.
- A field that begins with `"` goes on until the next `"`, and may have commas and line ends in it.
- In such a field `""` stands for one `"`.
- When a field in quotes is not closed, or something other than a comma or the end of the row follows its closing quote, `parse` raises `ValueError`.
