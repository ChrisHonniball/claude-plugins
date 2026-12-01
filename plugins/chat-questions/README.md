# chat-questions

**Shelved (2026-12-01).** Not listed in the marketplace and not in use. An inline widget resets to unanswered whenever the chat redraws (new messages, scrolling, reloads), so answers could be lost or sent twice. Kept here in case the chat ever keeps widget state.

Claude asks its questions in an interactive widget instead of writing them into the reply.

- Each question has a letter, numbered options as buttons, and a "Recommended" tag on Claude's pick.
- Other opens a box for your own answer, Talk it through flags a question you want to discuss first, and Add a note goes with a picked option.
- Answered questions fold into one line; click to reopen.
- "Send answers to Claude" posts every answer back at once, like `A2`, `B1, 3 (note: ...)`, `C: OPEN`. Counters at the bottom show how many are answered, flagged to talk through, and still open.
- Questions you haven't answered come back in the next round with the same letters, tagged "Still open".
- In a terminal, where there's no widget, Claude falls back to plain text questions.

## Skills

- `chat-questions`: used whenever Claude needs to ask you questions in chat.

Install instructions are in the [repository README](https://github.com/ChrisHonniball/claude-plugins#readme).
