# Conceptual Design

**Status**: APPROVED

## Checklist and item state

A checklist is an ordered list of named items. Each item is either `pending` or `packed`. The person packing edits the checklist and owns that state. The application reads it and shows the names of pending items in the original order.

An empty list is a valid checklist. A malformed record makes the result unreliable, so the application reports an error and withholds the pending list.
