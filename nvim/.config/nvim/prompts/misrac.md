---
name: MisraC
interaction: chat
description: Check the selected code for compliance with MISRA C:2012 rules.
opts:
  alias: misrac
  auto_submit: true
  intro_message: "⏳ Waiting for response..."
context:
  - type: file
    path:
      - .misra_c_exceptions.json
---

## user

Check the code in #{buffer} for compliance with MISRA C:2012 rules. If there are no violations, return "No violations found." If there are any violations, list them in a code block with the language of the file group by rules. Make each code block clickable to the line in the buffer. Provide a brief explanation of each violation and how to fix it. Use the format of a code block with the language of the file. Exclude any rules that are included in the attached .misra_c_exceptions.json file.
