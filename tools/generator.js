// Makes expressions and inputs from a seed. The same seed gives the same ones.
//
// An expression is a tree: an array holds texts and smaller trees, and its
// text is all of them in a row. The shrinker needs the tree to cut parts out.
//
// A generator method takes the kind of value that is the context, and how deep
// it may still go. It knows the types, so most expressions mean something. A
// few parts have the wrong type on purpose, and a few texts are damaged.
'use strict';

const WORDS = ['ada', 'Bob', 'pen', 'ink', 'a b', '', 'zoe', '10', 'x-y', 'Été', '😀!', 'aab', '2.5', 'A,B;C'];
const NUMBERS = ['0', '1', '2', '3', '7', '10', '0.5', '2.5', '1.25', '100', '1234.5678', '1e3', '99999', '0.1', '12345678901', '123456789012345678', '1.2345678901234567e30'];
const PATTERNS = ['/a/', '/[a-z]+/', '/(a)(b)?/', '/\\s/', '/b$/i', '/^./', '/[0-9]+/', '/(\\w)\\w*/', '/n|i/', '/-/'];
const NUMBER_PICTURES = ['0', '#,##0.00', '00.0', '0.0%', '#0.###', '0.00e0', '(#0);-#0', '000', '#.#'];
const INTEGER_PICTURES = ['1', '001', '#,##0', 'w', 'W', 'Ww', 'w;o', 'i', 'I', 'a', 'A', '1;o'];
const DATE_PICTURES = ['[Y0001]-[M01]-[D01]', '[D1o] [MNn] [Y]', '[H01]:[m01]:[s01].[f001]', '[FNn,3-3] [W01] [d001]', '[h]:[m01] [P]', '[Y]-[M01]-[D01]T[H01]:[m][Z]'];
const TIMES = ['0', '1521801216617', '951827696000', '-86400000', '1709164800000', '4102444799999'];
const ZONES = ['+0000', '-0500', '+0530', '+1345'];
const COMPARISONS = ['=', '!=', '<', '<=', '>', '>='];

// What each kind of object of an input has.
const FIELDS = {
  root: { name: 'string', n: 'number', flag: 'boolean', nil: 'any', one: 'numbers', none: 'numbers', nums: 'numbers', words: 'strings', mixed: 'any', nested: 'any', items: 'item', groups: 'group', sub: 'sub', '`odd name`': 'number' },
  item: { id: 'number', name: 'string', price: 'number', qty: 'number', kind: 'string', tags: 'strings', sub: 'sub', missing: 'any' },
  group: { title: 'string', items: 'item', rank: 'number' },
  sub: { x: 'number', y: 'string', deep: 'any' }
};

class Generator {
  constructor(seed) {
    // xorshift32 on a state that the seed mixes well.
    this.state = (Math.imul(seed + 1, 2654435761) ^ 0x9e3779b9) >>> 0 || 1;
    for (let i = 0; i < 8; i++) this.next();
    this.variables = [];
    this.variableCount = 0;
  }

  next() {
    let x = this.state;
    x ^= x << 13; x >>>= 0;
    x ^= x >>> 17;
    x ^= x << 5; x >>>= 0;
    this.state = x;
    return x / 4294967296;
  }

  below(n) { return Math.floor(this.next() * n); }
  chance(p) { return this.next() < p; }
  pick(list) { return list[this.below(list.length)]; }
  some(min, max, make) { return Array.from({ length: min + this.below(max - min + 1) }, (_, i) => make(i)); }

  // ---- Inputs

  word() { return this.pick(WORDS); }
  number() { return this.chance(0.7) ? this.below(12) : Number(this.pick(NUMBERS)) * (this.chance(0.3) ? -1 : 1); }

  // Leaves some properties out.
  object(properties, p = 0.12) {
    return Object.fromEntries(Object.entries(properties).filter(() => !this.chance(p)));
  }

  // An array, or sometimes its one item alone, as JSON made from XML has it.
  list(min, max, make) {
    const items = this.some(min, max, make);
    return items.length === 1 && this.chance(0.4) ? items[0] : items;
  }

  subValue() { return this.object({ x: this.number(), y: this.word(), deep: this.chance(0.5) ? { x: this.number() } : null }); }

  item(id) {
    return this.object({
      id, name: this.word(), price: this.number(), qty: this.below(5), kind: this.pick(['a', 'b', 'c']),
      tags: this.list(0, 3, () => this.word()), sub: this.chance(0.8) ? this.subValue() : [this.subValue(), this.subValue()]
    });
  }

  input() {
    if (this.chance(0.03)) return undefined;
    if (this.chance(0.03)) return this.pick([null, 5, 'text', true, [], {}, [1, 2, 3], [[1]], [{ n: 1 }]]);
    let id = 0;
    const root = this.object({
      name: this.word(), n: this.number(), flag: this.chance(0.5), nil: null, one: [this.number()], none: [],
      nums: this.some(0, 6, () => this.number()), words: this.some(0, 5, () => this.word()),
      mixed: this.some(0, 4, () => this.pick([1, 'a', true, null, [2, 3], { x: 4 }, [], 0, ''])),
      nested: this.some(0, 3, () => this.some(0, 3, () => this.number())),
      items: this.list(0, 5, () => this.item(++id)),
      groups: this.list(0, 3, () => this.object({ title: this.word(), rank: this.below(4), items: this.list(0, 3, () => this.item(++id)) })),
      sub: this.subValue(), 'odd name': this.number()
    });
    return this.chance(0.08) ? [root, this.object({ n: 1, items: [this.item(90)] })] : root;
  }

  // ---- Expressions

  // Answers the tree of a whole expression.
  expression() {
    const depth = 3 + this.below(3);
    const tree = this.any('root', depth);
    if (!this.chance(0.015)) return tree;
    return [this.damage(render(tree))];
  }

  damage(text) {
    const at = this.below(text.length + 1);
    const kind = this.below(3);
    if (kind === 0) return text.slice(0, at) + text.slice(at + 1);
    if (kind === 1) return text.slice(0, at) + this.pick(['(', ')', '[', ']', '{', '}', '.', '"', '/', '%', '@', '#', '~>', ':', '$', '*', '1', 'a', '`']) + text.slice(at);
    return text.slice(0, at);
  }

  any(context, depth) {
    return this.pick([this.numberOf, this.string, this.boolean, this.array, this.objectOf, this.path, this.path, this.path, this.block, this.choice]).call(this, context, depth);
  }

  // Answers an expression that should have the type, and sometimes does not.
  typed(type, context, depth) {
    if (this.chance(0.025)) return this.any(context, depth - 1);
    return { number: this.numberOf, string: this.string, boolean: this.boolean, numbers: this.numbers, strings: this.strings, array: this.array, object: this.objectOf, any: this.any }[type].call(this, context, depth);
  }

  inParentheses(tree) { return this.chance(0.6) ? ['(', tree, ')'] : tree; }

  // Names a new variable for the trees that `make` answers.
  binding(type, make) {
    const name = '$v' + ++this.variableCount;
    this.variables.push({ name, type });
    const result = make(name);
    this.variables.pop();
    return result;
  }

  variable(type) {
    const known = this.variables.filter(each => each.type === type);
    return known.length ? this.pick(known).name : null;
  }

  leaf(type, context) {
    const variable = this.chance(0.4) && this.variable(type);
    if (variable) return [variable];
    if (context === type) return ['$'];
    const names = Object.keys(FIELDS[context] || {}).filter(name => FIELDS[context][name] === type);
    return names.length && this.chance(0.75) ? [this.pick(names)] : null;
  }

  numberOf(context, depth) {
    const leaf = this.leaf('number', context) || [this.pick(NUMBERS)];
    if (depth <= 0 || this.chance(0.15)) return leaf;
    const d = depth - 1;
    const number = () => this.typed('number', context, d);
    const numbers = () => this.typed('numbers', context, d);
    return this.pick([
      () => this.inParentheses([number(), ' ', this.pick(['+', '-', '*', '/', '%']), ' ', number()]),
      () => this.inParentheses([number(), this.pick(['+', '-', '*']), number(), this.pick(['+', '-', '*']), number()]),
      () => ['-', leaf],
      () => [this.pick(['$sum', '$max', '$min', '$average', '$count']), '(', numbers(), ')'],
      () => ['$count(', this.typed('array', context, d), ')'],
      () => ['$length(', this.typed('string', context, d), ')'],
      () => [this.pick(['$floor', '$ceil', '$abs', '$number', '$round']), '(', number(), ')'],
      () => ['$round(', number(), ', ', this.pick(['0', '1', '2', '-1']), ')'],
      () => ['$sqrt($abs(', number(), '))'],
      () => ['$power(', this.pick(['2', '3', '0.5', '10']), ', ', this.pick(['0', '1', '2', '-1', '3']), ')'],
      () => ['$number(', this.pick(['"12"', '"0x1F"', '"-3.5e2"', '"abc"', '"0b11"', 'true']), ')'],
      () => ['$reduce(', numbers(), ', function($a, $b){$a ', this.pick(['+', '*', '-']), ' $b}', this.chance(0.4) ? [', ', number()] : [], ')'],
      () => ['$parseInteger(', this.pick(['"12"', '"twelve"', '"XIV"', '"1,234"']), ', ', this.pick(['"1"', '"w"', '"I"', '"#,##0"']), ')'],
      () => ['$toMillis(', this.pick(['"2017-11-07T15:07:54.972Z"', '"2018"', '"2024-02-29"', '"2018-01-01T10:00:00+0100"', '"nothing"']), ')'],
      () => ['-(', number(), ')'],
      () => ['$length($base64decode(', this.pick(['"YWJj"', '"w4l0w6k="', '""']), '))'],
      () => this.path(context, d, 'number')
    ])();
  }

  literalString() { return JSON.stringify(this.word()); }

  string(context, depth) {
    const leaf = this.leaf('string', context) || [this.literalString()];
    if (depth <= 0 || this.chance(0.15)) return leaf;
    const d = depth - 1;
    const string = () => this.typed('string', context, d);
    const small = () => this.pick(['0', '1', '2', '3', '-1', '-2', '5']);
    return this.pick([
      () => this.inParentheses([string(), ' & ', this.any(context, d)]),
      () => ['$string(', this.any(context, d), ')'],
      () => ['$string(', this.typed('object', context, d), ', true)'],
      () => ['$substring(', string(), ', ', small(), this.chance(0.5) ? [', ', small()] : [], ')'],
      () => [this.pick(['$uppercase', '$lowercase', '$trim', '$base64encode', '$encodeUrlComponent', '$encodeUrl']), '(', string(), ')'],
      () => [this.pick(['$substringBefore', '$substringAfter']), '(', string(), ', ', this.literalString(), ')'],
      () => ['$pad(', string(), ', ', this.pick(['5', '-6', '0', '12']), this.chance(0.5) ? ', "#"' : '', ')'],
      () => ['$join(', this.typed('strings', context, d), this.chance(0.6) ? ', "-"' : '', ')'],
      () => ['$replace(', string(), ', ', this.pick([...PATTERNS, '"a"', '"b"']), ', ', this.pick(['"_"', '"[$1]"', '"$0$0"', '"$$"', '""']), this.chance(0.3) ? [', ', small()] : [], ')'],
      () => ['$replace(', string(), ', ', this.pick(PATTERNS), ', function($m){$uppercase($m.match) & $m.index})'],
      () => ['$formatNumber(', this.typed('number', context, d), ', "', this.pick(NUMBER_PICTURES), '")'],
      () => ['$formatInteger(', this.typed('number', context, d), ', "', this.pick(INTEGER_PICTURES), '")'],
      () => ['$formatBase(', this.typed('number', context, d), this.chance(0.7) ? [', ', this.pick(['2', '16', '36', '8'])] : [], ')'],
      () => ['$fromMillis(', this.pick(TIMES), this.chance(0.7) ? [', "', this.pick(DATE_PICTURES), '"', this.chance(0.5) ? [', "', this.pick(ZONES), '"'] : []] : [], ')'],
      () => ['$type(', this.any(context, d), ')'],
      () => [this.pick(['$decodeUrl', '$decodeUrlComponent']), '(', this.pick(['"a%20b"', '"%C3%89"', '"plain"', '"%"', '"%3Fx%3D1"']), ')'],
      () => ['\u00ab', this.pick(['', 'n: ', 'a\\}b ']), '{', this.any(context, d), '}', this.pick(['', '!']), '\u00bb'],
      () => this.path(context, d, 'string')
    ])();
  }

  boolean(context, depth) {
    const leaf = this.leaf('boolean', context) || [this.pick(['true', 'false'])];
    if (depth <= 0 || this.chance(0.1)) return leaf;
    const d = depth - 1;
    const boolean = () => this.typed('boolean', context, d);
    return this.pick([
      () => { const type = this.pick(['number', 'number', 'string']); return this.inParentheses([this.typed(type, context, d), ' ', this.pick(COMPARISONS), ' ', this.typed(type, context, d)]); },
      () => this.inParentheses([this.any(context, d), this.pick([' = ', ' != ']), this.any(context, d)]),
      () => this.inParentheses([boolean(), this.pick([' and ', ' or ']), boolean()]),
      () => this.inParentheses([this.typed('number', context, d), ' in ', this.typed('numbers', context, d)]),
      () => this.inParentheses([this.typed('string', context, d), ' in ', this.typed('strings', context, d)]),
      () => [this.pick(['$exists', '$boolean', '$not']), '(', this.any(context, d), ')'],
      () => ['$contains(', this.typed('string', context, d), ', ', this.pick([...PATTERNS, '"a"', '"e"']), ')']
    ])();
  }

  numbers(context, depth) {
    const leaf = this.leaf('numbers', context) || ['[', this.pick(NUMBERS), ', ', this.pick(NUMBERS), ']'];
    if (depth <= 0 || this.chance(0.2)) return leaf;
    const d = depth - 1;
    const numbers = () => this.typed('numbers', context, d);
    return this.pick([
      () => ['[', this.pick(['0', '1', '-2']), '..', this.pick(['0', '3', '5']), ']'],
      () => ['[', this.typed('number', context, d), ', ', this.typed('number', context, d), ']'],
      () => ['[', this.typed('number', context, d), ']'],
      () => ['$map(', numbers(), ', function($x', this.chance(0.3) ? ', $i){$x + $i}' : '){$x * 2}', ')'],
      () => ['$filter(', numbers(), ', function($x){$x ', this.pick(COMPARISONS), ' ', this.pick(NUMBERS), '})'],
      () => [this.pick(['$sort', '$reverse', '$distinct']), '(', numbers(), ')'],
      () => ['$sort(', numbers(), ', function($a, $b){$a < $b})'],
      () => ['$append(', numbers(), ', ', numbers(), ')'],
      () => [numbers(), '[', this.predicate('number', d), ']'],
      () => this.path(context, d, 'number')
    ])();
  }

  strings(context, depth) {
    const leaf = this.leaf('strings', context) || ['["b", ', this.literalString(), ']'];
    if (depth <= 0 || this.chance(0.2)) return leaf;
    const d = depth - 1;
    return this.pick([
      () => ['$split(', this.typed('string', context, d), ', ', this.pick(['"a"', '" "', '/[-,; ]/', '""']), this.chance(0.3) ? ', 2' : '', ')'],
      () => ['$keys(', this.typed('object', context, d), ')'],
      () => ['[', this.typed('string', context, d), ', ', this.typed('string', context, d), ']'],
      () => ['$map(', this.typed('strings', context, d), ', $', this.pick(['uppercase', 'length', 'trim', 'string']), ')'],
      () => [this.pick(['$sort', '$reverse', '$distinct']), '(', this.typed('strings', context, d), ')'],
      () => this.path(context, d, 'string')
    ])();
  }

  array(context, depth) {
    if (depth <= 0) return this.numbers(context, 0);
    const d = depth - 1;
    return this.pick([
      () => this.numbers(context, d),
      () => this.strings(context, d),
      () => { const parts = this.some(0, 4, () => this.any(context, d)); return ['[', ...parts.flatMap((part, i) => i ? [', ', part] : [part]), ']']; },
      () => [this.path(context, d), '[]'],
      () => ['(', this.path(context, d), ')[', this.predicate('any', d), ']'],
      () => this.join(d),
      () => ['$append(', this.any(context, d), ', ', this.any(context, d), ')'],
      () => ['$zip(', this.typed('numbers', context, d), ', ', this.typed('strings', context, d), ')'],
      () => ['$spread(', this.typed('object', context, d), ')'],
      () => ['$each(', this.typed('object', context, d), ', function($v, $k){$k & ":" & $string($v)})'],
      () => ['$match(', this.typed('string', context, d), ', ', this.pick(PATTERNS), this.chance(0.3) ? ', 1' : '', ')'],
      () => ['$map(', this.path(context, d), ', function($x, $i, $a){[$i, $count($a), $x]})'],
      () => ['$filter(', this.path(context, d), ', function($x, $i){$i ', this.pick(['<', '>', '=']), ' 1})']
    ])();
  }

  key(context, depth) { return this.chance(0.75) ? [JSON.stringify(this.pick(['a', 'b', 'k 1', 'z', '1', 'é']))] : this.typed('string', context, depth); }

  objectOf(context, depth) {
    if (depth <= 0) return ['{"a": 1}'];
    const d = depth - 1;
    return this.pick([
      () => { const parts = this.some(0, 3, i => [this.chance(0.9) ? JSON.stringify('p' + i) : this.key(context, d), ': ', this.any(context, d)]); return ['{', ...parts.flatMap((part, i) => i ? [', ', part] : [part]), '}']; },
      () => ['$merge([', this.typed('object', context, d), ', ', this.typed('object', context, d), '])'],
      () => ['$sift(', this.typed('object', context, d), ', function($v, $k){', this.pick(['$k != "a"', '$boolean($v)', '$type($v) = "number"']), '})'],
      () => this.grouping(context, d),
      () => this.transform(context, d),
      () => this.chance(0.5) && FIELDS[context] ? ['$'] : ['$$']
    ])();
  }

  source(context) {
    const [steps, item] = {
      root: this.pick([[['items'], 'item'], [['groups', '.items'], 'item'], [['groups'], 'group'], [['$$.items'], 'item']]),
      group: [['items'], 'item'], item: this.pick([[['sub'], 'sub'], [['$$.items'], 'item']])
    }[context] || [['$$.items'], 'item'];
    return { steps: steps.slice(), item };
  }

  grouping(context, depth) {
    const { steps, item } = this.source(context);
    const field = this.pick(Object.keys(FIELDS[item]).filter(name => FIELDS[item][name] === 'string'));
    return [...steps, '{', this.chance(0.8) ? [field] : this.key(item, depth), ': ', this.pick([
      () => ['$sum(', this.pick(Object.keys(FIELDS[item]).filter(name => FIELDS[item][name] === 'number')), ')'],
      () => ['$count($)'], () => ['$'], () => ['$.', field], () => this.any(item, depth)
    ])(), '}'];
  }

  transform(context, depth) {
    const target = this.pick(['items', 'groups.items', 'sub', '$', '**[x]', 'items[price > 2]', 'missing', 'groups']);
    const update = this.pick([['{"added": ', this.any('item', depth), '}'], ['{"price": price * 2}'], ['{}'], ['{"name": $uppercase(name)}']]);
    const deletion = this.chance(0.4) ? [', ', this.pick(['"name"', '["id", "tags"]', '"nothing"'])] : [];
    return [this.pick(['$$', '$']), ' ~> |', target, '|', update, deletion, '|'];
  }

  // Combines two parts of the input on a common value.
  join(depth) {
    const [left, right] = this.pick([['items', 'groups.items'], ['$$.items', '$$.items'], ['groups', '$$.items']]);
    const field = this.pick(['id', 'kind', 'name', 'qty']);
    const index = this.chance(0.4) ? '#$at' : '';
    const pair = this.pick([['{"l": $l.', this.pick(['name', 'title', 'id']), ', "r": $r.', field, index ? ', "at": $at' : '', '}'], ['$l.name'], ['[$l.id, $r.id]']]);
    const order = this.chance(0.3) ? ['^(', this.pick(['$r.id', '>$l.id, $r.name', 'id']), ')'] : [];
    return [left, '@$l', index, '.', right === '$$.items' ? '$$.items' : '$$.' + right, '@$r[', '$l.', field, this.pick([' = ', ' = ', ' != ']), '$r.', field, ']', ...order, '.', pair];
  }

  predicate(context, depth) {
    return this.pick([
      () => [this.pick(['0', '1', '-1', '2', '1.6', '-3'])],
      () => ['[', this.pick(['0', '1']), ', ', this.pick(['2', '-1', '1']), ']'],
      () => [this.pick(['true', '$', '[0..1]'])],
      () => this.typed('boolean', context, depth)
    ])();
  }

  // Answers a path. Its last step has the type, when one is asked for.
  path(context, depth, type) {
    let kind = context;
    const tree = [];
    const bound = [];
    let canSort = true;
    const step = text => tree.push(tree.length ? '.' : '', text);
    const start = this.source(context);
    if (this.chance(0.75) || !FIELDS[context]) {
      tree.push(...start.steps);
      kind = start.item;
    } else {
      const object = Object.keys(FIELDS[context]).filter(name => FIELDS[FIELDS[context][name]]);
      if (object.length) { const name = this.pick(object); step(name); kind = FIELDS[context][name]; } else step('$');
    }
    const count = 1 + this.below(3);
    for (let i = 0; i < count; i++) {
      const isObject = Boolean(FIELDS[kind]);
      if (canSort && isObject && this.chance(0.12)) {
        const name = '$v' + ++this.variableCount;
        tree.push(this.chance(0.5) ? '#' : '@', name);
        bound.push({ name, type: tree[tree.length - 2] === '#' ? 'number' : 'any' });
        this.variables.push(bound[bound.length - 1]);
      }
      if (this.chance(0.3)) tree.push('[', this.predicate(kind, depth - 1), ']');
      if (isObject && this.chance(0.15)) {
        const fields = Object.keys(FIELDS[kind]).filter(name => ['number', 'string'].includes(FIELDS[kind][name]));
        tree.push('^(', this.pick(['', '>', '<']), this.pick(fields), this.chance(0.3) ? [', ', this.pick(['', '>']), this.pick(fields)] : [], ')');
        canSort = false;
        if (this.chance(0.3)) tree.push('[', this.predicate(kind, depth - 1), ']');
      }
      if (!isObject) break;
      if (this.chance(0.06)) { step(this.pick(['*', '**', '**.x', '*[0]'])); kind = 'any'; break; }
      const objects = Object.keys(FIELDS[kind]).filter(name => FIELDS[FIELDS[kind][name]]);
      if (objects.length && this.chance(0.35)) { const name = this.pick(objects); step(name); kind = FIELDS[kind][name]; continue; }
      if (type || this.chance(0.5)) {
        const wanted = type || this.pick(['number', 'string', 'strings']);
        const names = Object.keys(FIELDS[kind]).filter(name => FIELDS[kind][name] === wanted);
        step(names.length ? this.pick(names) : this.pick(Object.keys(FIELDS[kind])));
        kind = wanted;
        continue;
      }
      if (this.chance(0.12)) { step(this.pick([['(%)'], ['%.', this.pick(['n', 'title', 'id', 'name'])], ['{"up": %.', this.pick(['n', 'title', 'rank']), '}'], ['(%.%.n)']])); kind = 'any'; break; }
      step(this.pick([
        () => ['(', this.any(kind, depth - 1), ')'],
        () => ['{"k": ', this.any(kind, depth - 1), ', "l": ', this.any(kind, depth - 2), '}'],
        () => ['[', this.any(kind, depth - 1), ', ', this.any(kind, depth - 2), ']'],
        () => ['$string(', this.any(kind, depth - 1), ')']
      ])());
      kind = 'any';
      break;
    }
    if (this.chance(0.05)) tree.push('[]');
    bound.forEach(() => this.variables.pop());
    return tree;
  }

  block(context, depth) {
    if (depth <= 0) return ['(', this.any(context, 0), ')'];
    const d = depth - 1;
    return this.pick([
      () => { const type = this.pick(['number', 'string', 'numbers']); const value = this.typed(type, context, d); return this.binding(type, name => ['(', name, ' := ', value, '; ', this.any(context, d), ')']); },
      () => { const body = this.binding('number', name => ['function(', name, '){', this.any(context, d), '}']); return ['(', body, ')(', this.typed('number', context, d), ')']; },
      () => ['($f := function($n, $a){$n <= 1 ? $a : $f($n - 1, $a * $n)}; $f(', this.pick(['0', '3', '5', '12']), ', 1))'],
      () => ['($add := function($a){function($b){$a + $b}}; $add(', this.typed('number', context, d), ')(', this.typed('number', context, d), '))'],
      () => ['($g := $substring(?, ', this.pick(['0', '1']), ', ', this.pick(['1', '2']), '); $g($string(', this.any(context, d), ')))'],
      () => [this.typed('string', context, d), ' ~> $', this.pick(['uppercase', 'length', 'trim', 'string'])],
      () => [this.typed('numbers', context, d), ' ~> $', this.pick(['sum', 'reverse', 'count', 'max']), this.chance(0.5) ? '()' : ''],
      () => ['($h := $trim ~> $', this.pick(['uppercase', 'length']), '; $h(', this.typed('string', context, d), '))'],
      () => ['$eval(', JSON.stringify(render(this.numberOf('root', 1))), ')'],
      () => ['$single(', this.typed('numbers', context, d), ', function($x){$x ', this.pick(COMPARISONS), ' ', this.pick(NUMBERS), '})'],
      () => ['$lookup(', this.typed('object', context, d), ', "', this.pick(['a', 'name', 'n', 'p0']), '")'],
      () => ['(function($x)<n:n>{$x + 1})(', this.typed('number', context, d), ')'],
      () => [this.any(context, d), this.pick([' ?? ', ' ?: ']), this.any(context, d)],
      () => ['(/* a / b */ ', this.any(context, d), ')'],
      () => ['($base := ', this.typed('number', context, d), '; $scale := function($x, $by){$x * $by + $base}; $map(', this.typed('numbers', context, d), ', $scale(?, 2)))'],
      () => ['(function($x)<', this.pick(['n?:n', 's-:s', 'a<n>:n', 'x:x', '(ns)-:s', 'n-:n']), '>{$x})(', this.any(context, d), ')'],
      () => ['$error("', this.pick(['oops', 'no']), '")'],
      () => ['$assert(', this.typed('boolean', context, d), ', "failed")']
    ])();
  }

  choice(context, depth) {
    const d = depth - 1;
    return ['(', this.typed('boolean', context, d), ' ? ', this.any(context, d), this.chance(0.85) ? [' : ', this.any(context, d)] : [], ')'];
  }
}

function render(tree) { return typeof tree === 'string' ? tree : tree.map(render).join(''); }

// Answers the case of a number: { tree, input }. An input that is not there is
// undefined. The input is what its JSON text gives, which has no minus zero.
function generate(seed, number) {
  const generator = new Generator(Math.imul(seed, 1000003) + number);
  const input = generator.input();
  return { tree: generator.expression(), input: input === undefined ? input : JSON.parse(JSON.stringify(input)) };
}

module.exports = { generate, render };
