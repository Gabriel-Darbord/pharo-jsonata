// node counterexamples.js [--check] file
//
// A line of the file has an expression and an input, which a person writes,
// and what the reference gives for them, which this script writes. A line may
// also have what this library gives instead (`here`) and why (`reason`).
// With --check, the file is not written: a line that would change is an error.
'use strict';

const { readFileSync, writeFileSync } = require('fs');
const { evaluate, version } = require('./oracle');

async function main(file, isCheck) {
  const [, ...lines] = readFileSync(file, 'utf8').trim().split('\n').map(line => JSON.parse(line));
  const result = [{ reference: 'jsonata ' + version, count: lines.length }];
  for (const [index, { expression, input, here, reason }] of lines.entries()) {
    const outcome = await evaluate(expression, input === null ? undefined : JSON.parse(input));
    result.push({ number: index + 1, expression, input, ...outcome, here, reason });
  }
  const text = result.map(line => JSON.stringify(line) + '\n').join('');
  if (!isCheck) return writeFileSync(file, text);
  if (text === readFileSync(file, 'utf8')) return console.log(`${lines.length} counterexamples are what ${result[0].reference} gives`);
  const before = readFileSync(file, 'utf8').split('\n');
  console.error(`${file} is not what ${result[0].reference} gives:`);
  text.split('\n').forEach((line, index) => {
    if (line !== before[index]) console.error(`- ${before[index]}\n+ ${line}`);
  });
  process.exitCode = 1;
}

const [file, isCheck] = process.argv[2] === '--check' ? [process.argv[3], true] : [process.argv[2], false];
main(file, isCheck);
