// Evaluates an expression with the reference, unmodified, and writes what it
// gives as text. JSONataCanonicalText writes the same text in Pharo:
// undefined, null, an array of one item and the item itself all differ, and
// everything outside ASCII is written as units of UTF-16.
'use strict';

// Dates that JavaScript reads itself depend on the time zone of the computer.
process.env.TZ = 'UTC';

const jsonata = require('jsonata');
const { version } = require('jsonata/package.json');

function textOfString(string) {
  let text = '"';
  for (let i = 0; i < string.length; i++) {
    const code = string.charCodeAt(i);
    if (code === 34 || code === 92) text += '\\' + string[i];
    else if (code >= 32 && code <= 126) text += string[i];
    else text += '\\u' + code.toString(16).padStart(4, '0');
  }
  return text + '"';
}

// An undefined item of an array is written as JSON writes it, and so is a
// property without a value.
function textOf(value, isNested) {
  if (value === undefined) return isNested ? 'null' : 'undefined';
  if (value === null) return 'null';
  if (typeof value === 'boolean' || typeof value === 'number') return String(value);
  if (typeof value === 'string') return textOfString(value);
  if (typeof value === 'function' || value._jsonata_lambda || value._jsonata_function) return 'function';
  if (Array.isArray(value)) return '[' + Array.from(value, item => textOf(item, true)).join(',') + ']';
  return '{' + Object.keys(value)
    .filter(key => value[key] !== undefined)
    .map(key => textOfString(key) + ':' + textOf(value[key], true)).join(',') + '}';
}

// The reference copies the left side of `?:` through JSON, which loses the
// patterns in it: `$match("b", /a/) ?: 1` then fails, or never ends.
function hasLostPattern(node, seen = new Set()) {
  if (node === null || typeof node !== 'object' || seen.has(node)) return false;
  seen.add(node);
  if (node.type === 'regex' && !(node.value instanceof RegExp)) return true;
  return Object.values(node).some(value => hasLostPattern(value, seen));
}

// Answers how many characters come before the error, or null when the
// reference gives no position of its own. The reference counts units of UTF-16.
// It also keeps the position of the last call on the function itself: what
// `~>` applies then has the position of an earlier call, even one of another
// expression. The text before a real position ends with the token.
function positionOf(error, expression) {
  if (error.position === undefined) return null;
  const before = expression.slice(0, error.position);
  const isCall = !error.code.startsWith('S') && /^\w+$/.test(error.token);
  if (isCall && !before.endsWith(error.token + '(')) return null;
  return Array.from(before).length;
}

// Answers { value: text }, { code, position }, or { failure: reason } when the
// reference itself fails: an exception of JavaScript is no error of the
// language, and an evaluation must leave its input as it was.
async function evaluate(expression, input) {
  const before = JSON.stringify(input);
  let outcome;
  try {
    const prepared = jsonata(expression);
    if (hasLostPattern(prepared.ast())) return { failure: 'pattern lost' };
    outcome = { value: textOf(await prepared.evaluate(input, undefined), false) };
  } catch (error) {
    if (typeof error.code !== 'string' || !/^[STD]\d{4}$/.test(error.code)) return { failure: 'exception' };
    outcome = { code: error.code, position: positionOf(error, expression) };
  }
  return JSON.stringify(input) === before ? outcome : { failure: 'input changed' };
}

module.exports = { evaluate, textOf, version, jsonata };
