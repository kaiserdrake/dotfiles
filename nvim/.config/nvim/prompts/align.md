---
name: Align
interaction: chat
description: Align the selected code block by adding whitespaces
opts:
  alias: align
  auto_submit: true
  intro_message: "⏳ Waiting for response..."
---

## user

Align the components of the selected code by adding whitespaces following recommended suggestion based on filetype.

```${context.filetype}
${context.code}
```
