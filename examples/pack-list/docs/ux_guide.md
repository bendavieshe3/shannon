# UX Guide

**Status**: APPROVED

## Command output

Print pending item names one per line on standard output, so people can read or pipe them directly. An empty successful result produces no output. Put diagnostic messages on standard error and return exit status `2`. A malformed row's message identifies its one-based line number.
