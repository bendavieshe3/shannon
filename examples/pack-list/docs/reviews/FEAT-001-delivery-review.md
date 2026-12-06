# Delivery review · List unpacked items

This is a simulated review and acceptance record for [FEAT-001](../features/FEAT-001-list-unpacked-items.md). It illustrates a technical reviewer separate from the implementer and a directing party responsible for delivery acceptance.

## Independent technical review

**Example reviewer, 2026-01-07** — Changes requested. A draft implementation printed a pending item immediately. Given a valid first row and an invalid second row, it left the first item on standard output even though the command failed. That violates AC3 and could mislead a person or another command consuming the output.

**Example implementer** — Moved printing after validation and added the case “AC3 bad status gives the line and no partial list.” The case requires nothing on standard output, the line-two diagnostic on standard error and exit status `2`.

**Example reviewer, 2026-01-08** — Approved after recheck. The [final command](../../bin/pack-list) and [test suite](../../tests/pack-list-cases.sh) cover the finding. The checklist still preserves item order, valid empty results stay empty, and input failures return the documented diagnostic and status.

## Evidence offered for acceptance

| Criterion | What to look for in the tests |
| --- | --- |
| AC1 | The bundled checklist prints exactly the two pending items in order. A single pending row with a spaced item name works without a final newline. |
| AC2 | Both an empty file and an all-packed file return status `0` and empty output. |
| AC3 | A late invalid state, a missing name and an extra column all return status `2`. They identify the row and withhold the item list. |
| AC4 | Missing arguments and files return status `2` with a usage or file diagnostic. |

## Gate 3 decision

**Directing party, 2026-01-08** — “I accept the delivered Feature against AC1–AC4. The late-row case addresses my concern about an incomplete list, and the weekend example shows the output I asked for.”
