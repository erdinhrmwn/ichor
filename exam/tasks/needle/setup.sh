python3 - <<'E'
import os
words = "orders stock mail search login prices tax reviews images returns coupons gifts labels carriers invoices refunds".split()
for i in range(240):
    name = f"{words[i % len(words)]}_{i:03}"
    folder = f"app/services/{words[i % len(words)]}"
    os.makedirs(folder, exist_ok=True)
    open(folder + "/__init__.py", "w").close()
    with open(f"{folder}/{name}.py", "w") as f:
        f.write(f"""from app.net.limits import seconds_for


class {name.title().replace('_', '')}:
    kind = "json"
    grace = {i % 7}

    def call(self, http):
        # an upload of {name} is done by the upload service
        return http.post("/{name}", timeout=seconds_for(self))
""")
open("app/services/__init__.py", "w").close()
with open("app/services/images/transfer.py", "w") as f:
    f.write("""from app.net.limits import seconds_for


class Upload:
    kind = "bytes"
    grace = 5

    def call(self, http, data):
        return http.put("/upload", data, timeout=seconds_for(self))
""")
E
