# The website

Builds a website out of [the documentation](../docs), [the exam](../exam/README.md) and a first page. In this folder:

```bash
blood build site.main -o site
./site
open dist/index.html
```

GitHub does the same and publishes the result whenever `docs/`, `exam/README.md` or `site/` change on `main`: see
[the workflow](../.github/workflows/site.yml).

The result in `dist/` is plain files, which any web server can offer. The build stops when a link between pages leads nowhere.

| | |
|---|---|
| `main.blood` | the pages and their order, and how they are built |
| `look/frame.html` | what all pages share |
| `look/home.html` | the first page |
| `look/reading.html` | how a page to read is laid out |
| `look/style.css`, `look/session.js` | how it looks, the example session, tabs and copy buttons |
| `look/fonts/` | IBM Plex Mono, under the SIL Open Font License beside it |

A new page is a Markdown file in `docs/` and an entry in `pages()`.
