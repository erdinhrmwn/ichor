def parse(text):
    rows, row, i = [], [], 0
    if not text:
        return rows
    while True:
        if text[i : i + 1] == '"':
            field, i = quoted(text, i + 1)
        else:
            end = i
            while end < len(text) and text[end] not in ",\n":
                end += 1
            field = text[i:end]
            if text[end : end + 1] == "\n" and field.endswith("\r"):
                field = field[:-1]
            i = end
        row.append(field)
        if text[i : i + 2] == "\r\n":
            i += 1
        sign = text[i : i + 1]
        i += 1
        if sign == ",":
            continue
        if sign not in ("", "\n"):
            raise ValueError("something follows the closing quote")
        rows.append(row)
        row = []
        if i >= len(text):
            return rows


def quoted(text, i):
    out = []
    while True:
        end = text.find('"', i)
        if end < 0:
            raise ValueError("a quote is not closed")
        out.append(text[i:end])
        if text[end + 1 : end + 2] != '"':
            return "".join(out), end + 1
        out.append('"')
        i = end + 2
