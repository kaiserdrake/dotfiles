---
name: Tests
interaction: chat
description: Write a test for the selected code.
opts:
  alias: tests
  auto_submit: true
  intro_message: "⏳ Waiting for response..."
---

## user

Write a test for the selected code. Use the format of a code block with the language of the file. If the code is self-evident, do not write a test. When applicable, use cmocka for C code, and pytest for Python code. If the code is a function, write a test for the function.

```${context.filetype}
${context.code}
```
