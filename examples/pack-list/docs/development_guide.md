# Development Guide

**Status**: APPROVED

## Verification

From the example root, run `bash tests/pack-list-cases.sh`. The suite uses the checked-in weekend checklist and generates the other inputs in a temporary directory. It checks standard output and standard error byte for byte and verifies the exit status. Add new evidence to the Feature record when its behaviour changes.
