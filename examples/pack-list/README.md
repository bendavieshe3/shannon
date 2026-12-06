# Pack List

Pack List is a small Bash project that shows how one Shannon Feature goes from a user need to an accepted delivery. Given a text checklist, it prints the items that still need packing. The implementation and tests run locally with synthetic data. The directing party's decisions and the independent review record are simulated examples of what to capture at each step.

## Run the delivered Feature

From this example's directory, run:

```bash
./bin/pack-list fixtures/weekend.tsv
bash tests/pack-list-cases.sh
```

The first command prints `Water bottle` and `Spare socks`, in that order. The second checks exact output, error messages and exit statuses for all four acceptance criteria.

## Follow the Feature cycle

Start with the [Vision](docs/vision.md), then read [FEAT-001, List unpacked items](docs/features/FEAT-001-list-unpacked-items.md). The Feature record contains the requirements, technical choices, test evidence and decision history.

| Step | What the example records | Shannon command |
| --- | --- | --- |
| Capture | The directing party describes the need for a list of items still to pack. | `/feature-create` |
| Gate 1 | The directing party approves observable behaviour, including what happens when a checklist contains a bad row. | `/feature-elaborate FEAT-001` |
| Gate 2 | The directing party approves tab-separated input, a dependency-free Bash implementation and validation before any output. | `/feature-plan FEAT-001` |
| Delivery | The implementer builds the command and tests every criterion. | `/feature-implement FEAT-001` |
| Gate 3 | A separate reviewer checks the evidence. The directing party then accepts the delivered behaviour. | `/feature-review FEAT-001` |

Read the [delivery review](docs/reviews/FEAT-001-delivery-review.md) to see how a review finding was resolved and how the directing party's acceptance was recorded separately.

## Verify the Shannon installation

From the Shannon repository root, run `bash tests/example-feature-cycle.sh`. The **Pack List example** CI job runs that same script against a temporary copy. It runs `shannon init`, checks the resulting `.claude/` files against Shannon's source and then runs the Feature tests. The script accepts paths to the bootstrap and drift checker as its first two arguments when those tools are available in separate checkouts.
