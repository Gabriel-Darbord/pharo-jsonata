// node generate.js [seed] [count] > cases.jsonl
//
// Writes a first line about the file, then `count` cases, one on each line:
//   number      the number that gives the case again, with the seed
//   expression  its text
//   input       the text of the JSON input, or null when there is none
//   value       the typed text of the result, or
//   code        the code of the error, with its position
//
// No expression comes twice, and two of three cases without a result are left
// out, because there would be too many of them. So is a case on which the
// reference itself fails: the first line lists their numbers by reason.
'use strict';

const { generate, render } = require('./generator');
const { evaluate, version } = require('./oracle');

async function main(seed, count) {
  const cases = [];
  const seen = new Set();
  const failures = {};
  for (let number = 0; cases.length < count; number++) {
    const { tree, input } = generate(seed, number);
    const expression = render(tree);
    if (seen.has(expression)) continue;
    seen.add(expression);
    const text = input === undefined ? null : JSON.stringify(input);
    const outcome = await evaluate(expression, input);
    if (outcome.failure) (failures[outcome.failure] ??= []).push(number);
    else if (outcome.value !== 'undefined' || number % 3 === 0) cases.push({ number, expression, input: text, ...outcome });
  }
  const lines = [{ reference: 'jsonata ' + version, seed, count, failures }, ...cases];
  process.stdout.write(lines.map(line => JSON.stringify(line) + '\n').join(''));
}

main(Number(process.argv[2] || 1), Number(process.argv[3] || 10000));
