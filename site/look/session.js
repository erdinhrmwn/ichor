// The example session asks its questions for real. Without this file the page shows how it ends after two times yes.
const YES = 'yes';
const QUESTIONS = {
  change: {
    hint: 'arrows and Enter, or y, a, n',
    answers: [
      { key: 'y', words: YES, next: 'run' },
      { key: 'a', words: 'always, for all changes in this session', next: 'run' },
      { key: 'n', words: 'no', next: 'untouched' },
    ],
  },
  run: {
    hint: 'arrows and Enter, or y, a, p, n',
    answers: [
      { key: 'y', words: YES, next: 'passed' },
      { key: 'a', words: 'always, for this command in this session', next: 'passed' },
      { key: 'p', words: 'always, in this project', next: 'passed' },
      { key: 'n', words: 'no', next: 'unchecked' },
    ],
  },
  end: { hint: '', answers: [{ key: 's', words: 'start over', next: 'change' }] },
};
// Which parts stand on the screen at each point.
const SHOWN = {
  change: [],
  run: ['changed', 'run'],
  passed: ['changed', 'run', 'ran', 'passed'],
  untouched: ['change-refused', 'untouched'],
  unchecked: ['changed', 'run', 'run-refused', 'unchecked'],
};

function startSession(session) {
  const asks = session.querySelector('[data-asks]');
  const parts = [...session.querySelectorAll('[data-part]')];
  let answers = [];

  function mark(button) {
    for (const other of asks.querySelectorAll('button')) {
      const isMarked = other === button;
      other.toggleAttribute('data-on', isMarked);
      other.tabIndex = isMarked ? 0 : -1;
    }
  }

  function ask(name, isAnswered) {
    const question = QUESTIONS[name];
    answers = question.answers;

    const line = document.createElement('p');
    line.className = 'quiet';
    line.id = 'question';
    const stamp = document.createElement('span');
    stamp.className = 'allow';
    stamp.textContent = 'Allow';
    line.append(...(question.hint ? [stamp, ' ', question.hint] : []));
    const list = document.createElement('ul');
    list.setAttribute('role', 'group');
    if (question.hint) list.setAttribute('aria-labelledby', line.id);
    for (const answer of answers) {
      const button = document.createElement('button');
      button.type = 'button';
      button.textContent = answer.words;
      button.addEventListener('click', () => choose(answer));
      button.addEventListener('focus', () => mark(button));
      const item = document.createElement('li');
      item.append(button);
      list.append(item);
    }
    asks.replaceChildren(...(question.hint ? [line, list] : [list]));
    asks.hidden = false;

    const first = list.querySelector('button');
    mark(first);
    if (isAnswered) first.focus({ preventScroll: true });
  }

  function show(point, isAnswered) {
    for (const part of parts) part.hidden = !SHOWN[point].includes(part.dataset.part);
    ask(QUESTIONS[point] ? point : 'end', isAnswered);
  }

  function choose(answer) {
    const part = { run: 'changed', passed: 'ran' }[answer.next];
    if (part) session.querySelector(`[data-part="${part}"] [data-said]`).textContent = answer.words;
    show(answer.next, true);
  }

  asks.addEventListener('keydown', (event) => {
    if (event.metaKey || event.ctrlKey || event.altKey) return;
    const buttons = [...asks.querySelectorAll('button')];
    const step = { ArrowDown: 1, ArrowUp: -1 }[event.key];
    if (step) {
      event.preventDefault();
      const next = buttons.indexOf(document.activeElement) + step;
      buttons[(next + buttons.length) % buttons.length].focus();
      return;
    }
    const answer = answers.find((one) => one.key === event.key.toLowerCase());
    if (answer) choose(answer);
  });

  show('change', false);
}

function addCopyButton(block) {
  const frame = document.createElement('div');
  frame.className = 'block';
  block.replaceWith(frame);
  const button = document.createElement('button');
  button.type = 'button';
  button.className = 'copy';
  button.textContent = 'Copy';
  // Says "Copied" to those who do not see it.
  button.setAttribute('aria-live', 'polite');
  button.addEventListener('click', async () => {
    try {
      await navigator.clipboard.writeText(block.textContent.trimEnd());
      button.textContent = 'Copied';
    } catch {
      // Not allowed here: select the text, so that Command-C works.
      getSelection().selectAllChildren(block);
      button.textContent = 'Selected';
    }
    setTimeout(() => { button.textContent = 'Copy'; }, 2000);
  });
  block.tabIndex = 0;
  frame.append(block, button);
}

// Parts that follow each other without this file become tabs with it.
function startTabs(frame) {
  const panels = [...frame.querySelectorAll('[data-tab]')];
  const list = document.createElement('div');
  list.className = 'choices';
  list.setAttribute('role', 'tablist');
  list.setAttribute('aria-label', frame.getAttribute('aria-label'));

  const buttons = panels.map((panel, index) => {
    const button = document.createElement('button');
    button.type = 'button';
    button.id = `tab-${index}`;
    button.textContent = panel.dataset.tab;
    button.setAttribute('role', 'tab');
    button.setAttribute('aria-controls', `panel-${index}`);
    button.addEventListener('click', () => open(index));
    panel.id = `panel-${index}`;
    panel.setAttribute('role', 'tabpanel');
    panel.setAttribute('aria-labelledby', button.id);
    return button;
  });

  function open(chosen) {
    buttons.forEach((button, index) => {
      button.setAttribute('aria-selected', String(index === chosen));
      button.tabIndex = index === chosen ? 0 : -1;
      panels[index].hidden = index !== chosen;
    });
  }

  list.addEventListener('keydown', (event) => {
    const step = { ArrowRight: 1, ArrowLeft: -1 }[event.key];
    if (!step) return;
    event.preventDefault();
    const next = (buttons.indexOf(document.activeElement) + step + buttons.length) % buttons.length;
    open(next);
    buttons[next].focus();
  });

  list.append(...buttons);
  frame.removeAttribute('aria-label');
  frame.dataset.on = '';
  frame.prepend(list);
  // Someone on Windows sees the command for Windows first.
  const forWindows = panels.findIndex((panel) => 'windows' in panel.dataset);
  open(navigator.userAgent.includes('Windows') && forWindows > 0 ? forWindows : 0);
}

// Marks in the contents which part is being read.
function followReading(contents) {
  const links = [...contents.querySelectorAll('a')];
  const headings = links.map((link) => document.getElementById(link.hash.slice(1)));
  let isWaiting = false;

  function mark() {
    isWaiting = false;
    const top = innerHeight / 4;
    const reached = headings.findLastIndex((heading) => heading.getBoundingClientRect().top < top);
    links.forEach((link, index) => {
      if (index === reached) link.setAttribute('aria-current', 'true');
      else link.removeAttribute('aria-current');
    });
  }

  addEventListener('scroll', () => {
    if (isWaiting) return;
    isWaiting = true;
    requestAnimationFrame(mark);
  }, { passive: true });
  mark();
}

const session = document.getElementById('session');
if (session) startSession(session);
document.querySelectorAll('[data-tabs]').forEach(startTabs);
const contents = document.querySelector('.contents');
if (contents) followReading(contents);
// What Ichor prints is marked as text. Nobody needs to copy that.
const COMMANDS = '.text pre:not(:has(.language-text)), .install pre';
if (navigator.clipboard) document.querySelectorAll(COMMANDS).forEach(addCopyButton);
