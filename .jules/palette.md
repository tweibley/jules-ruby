## 2025-02-18 - Grouped Error Hints

**Learning:** Grouping errors by type and providing specific "Hints" separate from the error message helps guide users to a solution without cluttering the error log itself. Using distinct colors for the error label and the hint makes the output parseable by eye very quickly.
**Action:** Always check if `Thor` commands can leverage `shell.set_color` to improve error visibility, and look for opportunities to Map specific error classes to actionable hints.
