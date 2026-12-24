# Tools

These scripts run the reference, [jsonata](https://www.npmjs.com/package/jsonata) 2.3.3 without any change, with Node 20 or later. The library does not need them. `package-lock.json` pins the package and its hash.

```bash
npm ci --prefix tools
```

## Compare with the reference on generated expressions

`generator.js` makes expressions and inputs from a seed. It knows the kinds of the values, so most expressions mean something; a few have a wrong type or a damaged text on purpose. `oracle.js` asks the reference for the result, as typed text, or for the code and the position of the error.

```bash
node tools/generate.js 1 10000 > cases.jsonl
```

`JSONataDifferentialTest` compares the library with this file when the environment variable `JSONATA_DIFFERENTIAL` holds its path. It always runs the smaller file `conformance/differential/sample.jsonl`, which `node tools/generate.js 7 1000` writes.

The generator uses no function whose result changes with the time or by chance: `$now`, `$millis`, `$random` and `$shuffle` have their own tests. The first line of the file lists the cases that were left out because the reference itself fails on them.

## Find the cause of a difference

Load the group `Tests` of the baseline in an image, then:

```
| differential |
differential := JSONataDifferential on: 'cases.jsonl' asFileReference.
differential problems collect: [ :each |
	(JSONataShrinker for: each key seed: differential seed) shrink ]
```

`JSONataShrinker` calls `shrink.js` until no smaller case shows a difference. Then:

- Correct the library, and add the small case to `conformance/differential/counterexamples.jsonl`.
- If the reference is wrong, or its result depends on chance, add the case with the fields `here`, which is what the library gives, and `reason`.
- For a generated case that must stay different, add its seed, its number and the reason to `conformance/differential/known.json`.

A line of `counterexamples.jsonl` needs an `expression` and an `input`. This command writes what the reference gives:

```bash
node tools/counterexamples.js conformance/differential/counterexamples.jsonl
```

With `--check`, it only tells whether the file is right.

## Measure

`node tools/benchmark.js` measures the reference on the workloads of `JSONataBenchmark`. Read [Speed](../docs/speed.md).
