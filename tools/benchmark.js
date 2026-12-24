// node benchmark.js [--write]
//
// Measures the reference on the workloads of conformance/large/workloads.json:
// the best of five runs of a prepared expression, or of as many as "runs"
// says. JSONataBenchmark does the same in Pharo, on the same data. With
// --write, it also writes the hash of each result in that file, for the tests
// of the library.
'use strict';

const { createHash } = require('crypto');
const { readFileSync, writeFileSync } = require('fs');
const { join } = require('path');
const { jsonata, textOf } = require('./oracle');

const file = join(__dirname, '..', 'conformance', 'large', 'workloads.json');
const numbers = count => Array.from({ length: count }, (_, index) => index + 1);

// JSONataBenchmark has a method for each of these.
const makers = {
  rows: () => ({
    rows: numbers(100000).map(i => ({ id: i, customer: 'c' + i % 1000, region: 'r' + i % 10, quantity: i % 7 + 1, price: i % 100 + 0.5 }))
  }),
  orders: () => ({
    orders: numbers(1000).map(i => ({ id: i, lines: numbers(100).map(j => ({ id: i * 1000 + j, quantity: j % 7 + 1 })) }))
  }),
  join: () => ({
    orders: numbers(500).map(i => ({ id: i, customer: i % 200 })),
    customers: numbers(200).map(i => ({ id: i, name: 'c' + i }))
  }),
  deep: () => numbers(1000).reduceRight((child, i) => {
    const node = { value: i, items: numbers(50).map(value => ({ value })) };
    return child ? { ...node, child } : node;
  }, null)
};

async function run(workload, input) {
  const expression = jsonata(workload.expression);
  if (!workload.each) return expression.evaluate(input);
  const results = [];
  for (const row of input.rows) results.push(await expression.evaluate(row));
  return results;
}

async function main(isWrite) {
  const workloads = JSON.parse(readFileSync(file, 'utf8'));
  const inputs = Object.fromEntries(Object.entries(makers).map(([name, make]) => [name, make()]));
  for (const workload of workloads) {
    const times = [];
    let result;
    for (let i = 0; i < (workload.runs || 5); i++) {
      const start = performance.now();
      result = await run(workload, inputs[workload.data]);
      times.push(performance.now() - start);
    }
    workload.sha256 = createHash('sha256').update(textOf(result, false)).digest('hex');
    console.log(`| ${workload.name} | ${Math.min(...times).toFixed(0)} ms |`);
  }
  if (isWrite) writeFileSync(file, '[\n' + workloads.map(workload => '  ' + JSON.stringify(workload)).join(',\n') + '\n]\n');
}

main(process.argv[2] === '--write');
