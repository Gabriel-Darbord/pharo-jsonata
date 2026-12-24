# Tests that come from the reference

- `test-suite/` is the test suite of the reference.
- `large/` has expressions for large inputs, with the hash of the result that the reference gives.
- `differential/` has expressions that a program generated, with what the reference gives for them. [`tools/README.md`](../tools/README.md) says how they are made, and how to add one.

## The test suite of the reference

`test-suite/` is a copy of the directory `test/test-suite` of [jsonata-js/jsonata](https://github.com/jsonata-js/jsonata/tree/b0e8c8b391ea95ad803430dc9b2b9696a603b326), version 2.3.3, commit `b0e8c8b391ea95ad803430dc9b2b9696a603b326`. No file was changed.

The files are under the MIT licence of that project, which is in [`LICENSE`](LICENSE). Its sources say: © Copyright IBM Corp. 2016 All Rights Reserved.

- `test-suite/groups/` has one directory for each subject. A JSON file holds one case, or an array of cases. Some cases keep their expression in a separate `.jsonata` file.
- `test-suite/datasets/` has the inputs that cases name.
- `test-suite/TESTSUITE.md` describes the format.
- `test-suite.sha256`, beside the directory, has the SHA-256 of each of its files. From `test-suite/`, `shasum -a 256 -c ../test-suite.sha256` checks them.

`JSONataSuiteTest` runs every case. It also counts the directories, the files, the cases and each kind of expectation, and compares the hashes, so a file that disappears or changes makes it fail. A case that says the same as another one makes it fail too, except the 8 that the reference has. Read [the compatibility report](../docs/compatibility.md) for what the runner does with the time limits.

### Take another version

1. Clone the reference at the new commit.
2. Replace `test-suite/groups`, `test-suite/datasets` and `test-suite/TESTSUITE.md` by its files.
3. Change the commit and the version in this file.
4. In `test-suite/`, write the hashes again:

   ```bash
   find TESTSUITE.md datasets groups -type f -print0 | LC_ALL=C sort -z | xargs -0 shasum -a 256 > ../test-suite.sha256
   ```

5. Change the counts in `JSONataSuiteTest>>testCount` and `testCountOfKinds`, and the names in `testNoDuplicate` if the reference has other cases twice.
6. Change the version in `tools/package.json`, and write the files of `differential/` again.
