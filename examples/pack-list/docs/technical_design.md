# Technical Design

**Status**: APPROVED

## Input and validation

Read one headerless, tab-separated text file. Each row has exactly two columns, the item state and a non-empty item name. Rows use LF line endings and the final newline is optional. Read each row literally so spaces and backslashes in an item name survive.

Validate the complete input while collecting pending names in memory. This uses memory proportional to the pending list and ensures a malformed row cannot leave a partial result on standard output.
