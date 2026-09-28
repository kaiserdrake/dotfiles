---
name: Docs
interaction: chat
description: Add documentation to the selected code.
opts:
  alias: docs
  auto_submit: true
  intro_message: "⏳ Waiting for response..."
---

## user

Add documentation to the selected code. Use the format of a code block with the language of the file. Do not add documentation to self-evident code, especially where name of enumerations or variables are self-explanatory.

```${context.filetype}
${context.code}
```
