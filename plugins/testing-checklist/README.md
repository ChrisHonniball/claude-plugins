# testing-checklist

Say **"let's test this"** to get an interactive, nested pass/fail checklist for any change or PR. Say **"let's keep testing"** to bring the list back with your progress carried over.

- Every check has Pass, Fail, Skip and Later buttons. Fail, Skip and Later each open a note box that grows as you type.
- A step folds itself once every check in it is passed or skipped.
- "Send results to Claude" posts the results back into the chat, and Claude works through each failure.
- When the list comes back, fixed failures are marked "Needs retest", Later items carry over as reminders, and new checks are tagged "New".

## Skills

- `test-checklist`: builds and continues the checklist. It's triggered by "let's test this", "test the PR", "let's keep testing" and similar phrases. You can also run it as `/testing-checklist:test-checklist`.

Install instructions, and the rules for editing the checklist's widget template, are in the [repository README](https://github.com/ChrisHonniball/claude-plugins#readme).
