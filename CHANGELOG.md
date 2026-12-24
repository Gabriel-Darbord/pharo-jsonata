# Changelog

## Unreleased

### Added

- **The language JSONata**, as version 2.3.3 of the JavaScript implementation defines it: `JSONata compile:` reads an expression once, and `evaluate:` gives its value for as many inputs as needed. The whole test suite of that version passes.
- **The standard functions**, with formats of numbers and dates, and regular expressions that follow JavaScript.
- **Variables and blocks of the program.** An expression can use only what was given to it. A signature checks the arguments of a block.
- **Errors with their place**: a `JSONataError` has the code of the reference, the part of the expression that failed, and an excerpt.
- **Limits** on steps, depth, length and time, for expressions that never end or that somebody else wrote.
- **Traces**: `trace:` keeps what each stage of a path selected, and the inspector shows it without a second evaluation.
- **Examples** in `JSONataExamples`: totals of orders, a grouped report, a join, and an update that does not change its input.
- **A comparison with the reference** on generated expressions and large inputs, with a tool that makes a counterexample smaller.
