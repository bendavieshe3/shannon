# FEAT-001 · List unpacked items

## Metadata

- **Status**: APPROVED
- **Activity**: STABLE
- **Type**: Feature
- **Vision Reference**: [Key Features → List unpacked items](../vision.md#key-features)
- **Initial Implementation**: Built through Shannon in the simulated cycle
- **Created**: 2026-01-05
- **Updated**: 2026-01-08

The decisions and lifecycle dates below are a worked example. The command and its cases are executable.

## Requirements

### Overview

A person packing for a trip can ask for a short list of what remains, use it directly and trust that a damaged input file will never appear to produce a complete list.

### Ideal State

The checklist remains the source of truth. One local command gives the user the outstanding item names in checklist order and points to any input they need to fix.

### User Story

As a person packing from a text checklist, I want to see only the items I still need, so I can double-check the bag quickly.

### Acceptance Criteria

- [x] **AC1** A valid checklist prints only `pending` item names, one per line and in source order. Item names can contain spaces.
- [x] **AC2** An empty checklist or a checklist with every item packed returns status `0` and emits no output.
- [x] **AC3** An invalid state, missing item name or extra column returns status `2`, identifies the row number on standard error and emits no item names.
- [x] **AC4** A missing input argument or an unreadable path returns status `2` with a diagnostic on standard error and no item names.

### Documents Consulted

- [Vision](../vision.md#key-features) sets the goal of an ordered, trustworthy list.
- [Conceptual Design](../conceptual_design.md#checklist-and-item-state) defines valid states and leaves checklist editing with the user.
- [UX Guide](../ux_guide.md#command-output) defines the success and error output.

### Gate 1 decision

**Directing party, 2026-01-05** — “I approve AC1–AC4. If one row is bad, stop and tell me which one so I never pack from an incomplete list.”

## Plan

### Documents Consulted

- [Technology Stack](../technology_stack.md#runtime) sets Bash as the sole application runtime.
- [Technical Design](../technical_design.md#input-and-validation) describes the input format and validation before output.
- [Development Guide](../development_guide.md#verification) requires checking the output streams and exit status.

### Approach

Deliver the Feature directly as [`bin/pack-list`](../../bin/pack-list). Accept a path to a two-column text file, collect pending item names while validating and print the names only after the last row passes. Buffering costs memory proportional to the pending list. The packing checklists in scope are small enough to favour reliability over streaming output.

Exercise the valid weekend example, then generate temporary inputs for the empty, malformed and missing-file cases. Link each case to its acceptance criterion in the [test script](../../tests/pack-list-cases.sh).

### Gate 2 decision

**Directing party, 2026-01-06** — “I approve the tab-separated format and Bash implementation. Keep the original item order and validate the entire file before printing.”

## Delivery Evidence

- **Implementation** — [`bin/pack-list`](../../bin/pack-list) and the [weekend checklist](../../fixtures/weekend.tsv).
- **Verification** — [Nine cases](../../tests/pack-list-cases.sh) cover AC1–AC4, including a valid row followed by an invalid one.
- **Independent review** — The [delivery review](../reviews/FEAT-001-delivery-review.md) records the simulated defect, its correction and the reviewer’s recheck.
- **Human acceptance** — The fictional directing party explicitly accepted AC1–AC4 at Gate 3 in the [decision record](../reviews/FEAT-001-delivery-review.md#gate-3-decision).

## Success Metrics

On the bundled fixture, one command identifies both outstanding items in checklist order. The smoke case verifies that result against exact output.

## Activity Log

- **2026-01-08** — REVIEW → APPROVED. The directing party accepted the Feature after reviewing the test results and independent verdict.
- **2026-01-08** — IMPLEMENTED → REVIEW. A separate reviewer confirmed that the corrected command withholds partial output.
- **2026-01-07** — REVIEW → IMPLEMENTED. The implementer addressed the reviewer’s late-row failure and added a test for it.
- **2026-01-07** — PLANNED → IMPLEMENTING → IMPLEMENTED → REVIEW. The command and initial cases were delivered and sent for review.
- **2026-01-06** — ELABORATED → PLANNED. The directing party approved the approach at Gate 2.
- **2026-01-05** — DRAFT → ELABORATED. The directing party approved the requirements at Gate 1.
- **2026-01-05** — DRAFT. Captured the need to see what still had to be packed.
