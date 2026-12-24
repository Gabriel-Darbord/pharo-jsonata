"
I check the expressions that build a result: grouping, sorting, objects, arrays, joins, conditions and chains.
"
Class {
	#name : 'JSONataBuildingTest',
	#superclass : 'JSONataTestCase',
	#category : 'JSONata-Tests-Unit',
	#package : 'JSONata-Tests',
	#tag : 'Unit'
}

{ #category : 'tests' }
JSONataBuildingTest >> sales [

	^ '{"orders": [
	{"id": 1, "who": "Ada", "lines": [{"sku": "a", "price": 10, "n": 2}, {"sku": "b", "price": 5, "n": 1}]},
	{"id": 2, "who": "Bob", "lines": [{"sku": "a", "price": 7, "n": 3}]},
	{"id": 3, "who": "Ada", "lines": [{"sku": "c", "price": 1, "n": 4}]}],
	"stock": [{"sku": "a", "name": "Ant"}, {"sku": "b", "name": "Bee"}, {"sku": "c", "name": "Cat"}]}'
]

{ #category : 'tests' }
JSONataBuildingTest >> testChains [

	self
		on: '{"s": "a b"}'
		assertAll:
			#( 's ~> $uppercase ~> $split(" ")' '["A","B"]' '($f := $trim ~> $length; $f("  ab "))' '2' '[1, 2] ~> $sum()'
			   '3' 'x ~> $uppercase' 'undefined' )
]

{ #category : 'tests' }
JSONataBuildingTest >> testEquality [

	self assertAll:
		#( '{"a": [1, 2]} = {"a": [1, 2]}' 'true' '{"a": 1, "b": 2} = {"b": 2, "a": 1}' 'true' '[1, 2] = [2, 1]' 'false' '1 = "1"'
		   'false' '1 != 2' 'true' '[1] = 1' 'false' '1 in 1' 'true' '3 in [1, 2]' 'false' '"a" < "b"' 'true' '1 < "b"' 'T2009 3'
		   'true < false' 'T2010 6' )
]

{ #category : 'tests' }
JSONataBuildingTest >> testGroup [

	self
		on: self sales
		assertAll:
			#( 'orders{who: $sum(lines.(price * n))}' '{"Ada":29,"Bob":21}' 'orders{who: id}' '{"Ada":[1,3],"Bob":2}'
			   'orders{who: id[]}' '{"Ada":[1,3],"Bob":[2]}' 'orders.lines{sku: $count($)}' '{"a":2,"b":1,"c":1}' 'orders{id: who}'
			   'T1003 7' 'orders{who: id, "Ada": 1}' 'D1009 7' 'x{who: id}' '{}' )
]

{ #category : 'tests' }
JSONataBuildingTest >> testJoins [

	self
		on: self sales
		assertAll: #( 'orders.lines@$l.stock[sku = $l.sku].($l.price & name)' 'undefined' 'orders@$o.$o.lines.($o.id * price)'
			   '[10,5,14,3]' 'orders@$o.stock[sku = $o.lines.sku].name' '["Ant","Cat"]' 'orders.lines@$l.$$.stock[sku = $l.sku].($l.price & name)'
			   '["10Ant","5Bee","7Ant","1Cat"]' 'orders@$o#$i.stock[sku = "b"].{"i": $i, "o": $o.id}'
			   '[{"i":0,"o":1},{"i":1,"o":2},{"i":2,"o":3}]' )
]

{ #category : 'tests' }
JSONataBuildingTest >> testNestedReport [

	self
		on: self sales
		assertAll:
			#( '$each(orders{who: $}, function($v, $k){{"who": $k, "total": $sum($v.lines.(price * n)), "orders": $v.{"id": id, "skus": lines.sku[]}[]}})'
			   '[{"who":"Ada","total":29,"orders":[{"id":1,"skus":["a","b"]},{"id":3,"skus":["c"]}]},{"who":"Bob","total":21,"orders":[{"id":2,"skus":["a"]}]}]' )
]

{ #category : 'tests' }
JSONataBuildingTest >> testObjects [

	self
		on: '{"k": "a", "v": [1]}'
		assertAll:
			#( '{k: v, "b" & k: 2}' '{"a":[1],"ba":2}' '{"z": 1, "a": 2, "1": 3}' '{"1":3,"z":1,"a":2}' '{1: 2}' 'T1003 1' '{"a": 1, k: 2}'
			   'D1009 1' )
]

{ #category : 'tests' }
JSONataBuildingTest >> testPositions [

	self on: self sales assertAll: #( 'orders#$i.{"i": $i, "id": id}' '[{"i":0,"id":1},{"i":1,"id":2},{"i":2,"id":3}]'
		   'orders.lines#$i.$i' '[0,1,0,0]' 'orders#$i[$i > 0].id' '[2,3]' 'orders[id > 1]#$i.$i' '[0,1]' 'orders^(>id)#$i.($i & "-" & id)'
		   '["0-3","1-2","2-1"]' )
]

{ #category : 'tests' }
JSONataBuildingTest >> testReduce [

	self assertAll: #( '$reduce([1..4], function($a, $b){$a * $b})' '24' '$reduce([1..3], function($a, $b){$a & $b}, "x")'
		   '"x123"' '$reduce([5], function($a, $b){0})' '5' '$reduce([], function($a, $b){0})' 'undefined' '$reduce([1, 2], function($a){$a})'
		   'D3050 8' )
]

{ #category : 'tests' }
JSONataBuildingTest >> testSort [

	self
		on: self sales
		assertAll: #( 'orders^(who).id' '[1,3,2]' 'orders^(>who, <id).id' '[2,1,3]' 'orders.lines^(>price * n).sku'
			   '["a","a","b","c"]' 'orders^(who)[0].id' '1' 'orders^(x).id' '[1,2,3]' 'orders^(lines).id' 'T2008 7' '$sort([3, 1, 2])'
			   '[1,2,3]' '$sort(["b", "a"])' '["a","b"]' '$sort([1, "a"])' 'D3070 6' '$sort(orders, function($l, $r){$l.id < $r.id}).id'
			   '[3,2,1]' )
]

{ #category : 'tests' }
JSONataBuildingTest >> testStableSort [

	self
		on: '[{"a": 2, "b": 1}, {"a": 1, "b": 2}, {"a": 2, "b": 3}, {"a": 1, "b": 4}, {"b": 5}]'
		assertAll: #( '$^(a).b' '[2,4,1,3,5]' '$^(>a).b' '[1,3,2,4,5]' )
]
