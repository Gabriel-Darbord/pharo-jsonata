"
I am some examples of expressions, on the orders of a small shop. Each message evaluates one and answers its value. Read the method to see the expression.

```smalltalk
JSONataExamples new orderTotals.	""an Array(an OrderedDictionary('id'->'A1' 'total'->25) an OrderedDictionary('id'->'A2' 'total'->21) an OrderedDictionary('id'->'A3' 'total'->4))""
JSONataExamples new firstLineOfEachOrder.	""#('pen' 'book' 'eraser')""
JSONataExamples new firstLineOverall	""'pen'""
```

`JSONataExamples new traceOfFirstLines inspect` shows the stages of a path.

I read the orders with STONJSON. The orders are made up.
"
Class {
	#name : 'JSONataExamples',
	#superclass : 'Object',
	#instVars : [
		'orders'
	],
	#category : 'JSONata-Examples-Examples',
	#package : 'JSONata-Examples',
	#tag : 'Examples'
}

{ #category : 'private' }
JSONataExamples >> evaluate: aString [

	^ JSONata evaluate: aString on: orders
]

{ #category : 'examples' }
JSONataExamples >> firstLineOfEachOrder [
	"A predicate belongs to its step, which runs once for each order."

	^ self evaluate: 'orders.lines[0].product'
]

{ #category : 'examples' }
JSONataExamples >> firstLineOverall [
	"The parentheses end the path, so the predicate sees the lines of all the orders."

	^ self evaluate: '(orders.lines)[0].product'
]

{ #category : 'examples' }
JSONataExamples >> groupedReport [
	"Group the orders by customer. The braces at the end of a path make one object, and each key gets the orders that have it."

	^ self evaluate: 'orders{customer: {
		"orders": $count($),
		"total": $sum($.lines.(price * quantity)),
		"products": [$.lines.product]}}'
]

{ #category : 'initialization' }
JSONataExamples >> initialize [

	super initialize.
	orders := STONJSON fromString: self ordersText
]

{ #category : 'examples' }
JSONataExamples >> joinWithCustomers [
	"The variable keeps the order while the path goes on from the root."

	^ self evaluate: 'orders@$order.$$.customers[name = $order.customer].($order.id & " goes to " & city)'
]

{ #category : 'examples' }
JSONataExamples >> orderTotals [
	"Build an object for each order."

	^ self evaluate: 'orders.{"id": id, "total": $sum(lines.(price * quantity))}'
]

{ #category : 'examples' }
JSONataExamples >> orderedLines [
	"The parent operator reads the order that a line comes from."

	^ self evaluate: 'orders.lines.{"text": product & " of " & %.id, "price": price}^(>price).text'
]

{ #category : 'accessing' }
JSONataExamples >> orders [

	^ orders
]

{ #category : 'accessing' }
JSONataExamples >> ordersText [

	^ '{"orders": [
	{"id": "A1", "customer": "Ada", "day": "2026-03-02", "lines": [
		{"product": "pen", "price": 10, "quantity": 2},
		{"product": "ink", "price": 5, "quantity": 1}]},
	{"id": "A2", "customer": "Bob", "day": "2026-03-04", "lines": [
		{"product": "book", "price": 7, "quantity": 3}]},
	{"id": "A3", "customer": "Ada", "day": "2026-04-01", "lines": [
		{"product": "eraser", "price": 1, "quantity": 4}]}],
"customers": [
	{"name": "Ada", "city": "Lyon"},
	{"name": "Bob", "city": "Lille"}]}'
]

{ #category : 'examples' }
JSONataExamples >> raisedPrices [
	"The transform operator changes a copy. `orders` stays as it was."

	^ self evaluate: '$ ~> |orders.lines[product = "pen"]|{"price": price + 1, "isNew": true}, "quantity"|'
]

{ #category : 'examples' }
JSONataExamples >> traceOfFirstLines [
	"Inspect the answer to see what each stage selected."

	^ (JSONata compile: 'orders.lines[0].product') trace: orders
]

{ #category : 'examples' }
JSONataExamples >> withDiscounts [
	"The expression calls a block of the program. Nothing else of Pharo can be reached."

	^ (JSONata compile: 'orders.$discount(customer, $sum(lines.(price * quantity)))')
		  define: 'discount' as: [ :customer :total |
				  customer = 'Ada'
					  ifTrue: [ total * 0.9 ]
					  ifFalse: [ total ] ]
		  signature: '<sn:n>';
		  evaluate: orders
]
