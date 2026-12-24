// node shrink.js seed number [choice ...] > candidates.jsonl
//
// Writes smaller variants of a generated case, smallest first, with what the
// reference gives for each: the lines are those of generate.js. The choices
// say which variant was taken in each earlier round, so the same arguments
// give the same variants. JSONataShrinker, in Pharo, makes the choices.
'use strict';

const { generate, render } = require('./generator');
const { evaluate } = require('./oracle');

const ATOMS = ['1', '"a"', 'true', '[]', '{}', '$'];

function parts(tree) {
  return Array.isArray(tree) ? [tree, ...tree.flatMap(parts)] : [];
}

// Every tree with one part replaced by something smaller: a part of itself, an
// atom, or itself without one of its pieces.
function* smallerTrees(tree) {
  if (!Array.isArray(tree)) return;
  yield* parts(tree).slice(1);
  yield* ATOMS.map(atom => [atom]);
  for (let i = 0; i < tree.length; i++) {
    yield tree.toSpliced(i, 1);
    for (const smaller of smallerTrees(tree[i])) yield tree.with(i, smaller);
  }
}

// Every input with one property or item less, or with one part instead of all.
function* smallerInputs(input) {
  if (Array.isArray(input)) {
    yield* input;
    for (let i = 0; i < input.length; i++) {
      yield input.toSpliced(i, 1);
      for (const smaller of smallerInputs(input[i])) yield input.with(i, smaller);
    }
  } else if (input !== null && typeof input === 'object') {
    yield* Object.values(input);
    for (const key of Object.keys(input)) {
      const { [key]: value, ...rest } = input;
      yield rest;
      for (const smaller of smallerInputs(value)) yield { ...input, [key]: smaller };
    }
  }
}

function smaller({ tree, input }) {
  const found = new Map();
  const add = variant => {
    const expression = render(variant.tree);
    const text = variant.input === undefined ? null : JSON.stringify(variant.input);
    const size = expression.length + (text || '').length;
    found.set(expression + '\n' + text, { ...variant, expression, text, size });
  };
  for (const candidate of smallerTrees(tree)) add({ tree: candidate, input });
  for (const candidate of smallerInputs(input)) add({ tree, input: candidate });
  const size = render(tree).length + (input === undefined ? '' : JSON.stringify(input)).length;
  return [...found.values()].filter(variant => variant.size < size).sort((a, b) => a.size - b.size);
}

async function main([seed, number, ...choices]) {
  let current = generate(seed, number);
  for (const choice of choices) current = smaller(current)[choice];
  const lines = [];
  for (const [index, { expression, text, input }] of smaller(current).entries()) {
    const outcome = await evaluate(expression, input);
    if (!outcome.failure) lines.push({ number: index, expression, input: text, ...outcome });
  }
  lines.unshift({ seed, count: lines.length });
  process.stdout.write(lines.map(line => JSON.stringify(line) + '\n').join(''));
}

main(process.argv.slice(2).map(Number));
