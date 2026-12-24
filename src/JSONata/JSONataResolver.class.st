"
I turn the tree of the parser into nodes that can be evaluated.

I make a list of steps from a path, attach the predicates, the bindings and the grouping to the step they belong to, find the step that each parent operator stands for, and mark the calls in tail position. I also report what is well written but has no meaning, such as a number used as a step.
"
Class {
	#name : 'JSONataResolver',
	#superclass : 'Object',
	#instVars : [
		'source',
		'labelCount',
		'depth'
	],
	#category : 'JSONata-Parsing',
	#package : 'JSONata',
	#tag : 'Parsing'
}

{ #category : 'resolving' }
JSONataResolver class >> nodeOf: aString [
	"Read an expression and answer the node to evaluate."

	^ self resolve: (JSONataParser parse: aString) source: aString
]

{ #category : 'instance creation' }
JSONataResolver class >> resolve: aSyntaxNode source: aString [
	"Answer the node to evaluate for the tree of a whole expression."

	^ (self new source: aString) resolveRoot: aSyntaxNode
]

{ #category : 'errors' }
JSONataResolver >> error: aCode at: aSyntaxNode [

	^ (JSONataError code: aCode)
		  source: source;
		  position: aSyntaxNode position;
		  from: aSyntaxNode start to: aSyntaxNode stop;
		  yourself
]

{ #category : 'errors' }
JSONataResolver >> errorOfToken: aCode at: aSyntaxNode [
	"The mark goes under the operator, not under all that it applies to."

	| token |
	token := aSyntaxNode token.
	^ (self error: aCode at: aSyntaxNode)
		  from: token start to: (token position max: token start);
		  yourself
]

{ #category : 'initialization' }
JSONataResolver >> initialize [

	super initialize.
	labelCount := 0.
	depth := 0
]

{ #category : 'accessing' }
JSONataResolver >> maximumDepth [
	"The parser counts the operands inside operands. A long chain of operators has none, and nests here."

	^ 10000
]

{ #category : 'private' }
JSONataResolver >> node: aClass for: aSyntaxNode [

	^ aClass new
		  source: source
		  position: aSyntaxNode position
		  from: aSyntaxNode start
		  to: aSyntaxNode stop;
		  yourself
]

{ #category : 'resolving - paths' }
JSONataResolver >> pathFrom: aNode for: aSyntaxNode [
	"The grouping of a path ends it: what follows is the path of another value."

	| block path |
	aNode isPath ifFalse: [ ^ self pathOf: aNode for: aSyntaxNode ].
	aNode group ifNil: [ ^ aNode ].
	block := self node: JSONataBlockNode for: aSyntaxNode left.
	block addExpression: aNode.
	path := self pathOf: block for: aSyntaxNode.
	path takeParentsOf: block.
	^ path
]

{ #category : 'private' }
JSONataResolver >> pathOf: aNode for: aSyntaxNode [

	^ (self node: JSONataPathNode for: aSyntaxNode)
		  addStep: aNode;
		  yourself
]

{ #category : 'resolving' }
JSONataResolver >> resolve: aSyntaxNode [

	| node |
	depth := depth + 1.
	depth > self maximumDepth ifTrue: [
			^ (self error: 'P1003' at: aSyntaxNode)
				  value: self maximumDepth;
				  signal ].
	node := self perform: aSyntaxNode resolver with: aSyntaxNode.
	aSyntaxNode keepsArray ifTrue: [ node beKeepingArray ].
	depth := depth - 1.
	^ node
]

{ #category : 'private' }
JSONataResolver >> resolve: aSyntaxNode within: aNode [
	"The parents that the inner expression looks for are looked for around the outer one."

	| inner |
	inner := self resolve: aSyntaxNode.
	aNode takeParentsOf: inner.
	^ inner
]

{ #category : 'resolving - values' }
JSONataResolver >> resolveArray: aSyntaxNode [

	| node |
	node := self node: JSONataArrayNode for: aSyntaxNode.
	node items: (aSyntaxNode parts collect: [ :item | self resolve: item within: node ] as: Array).
	^ node
]

{ #category : 'resolving - operators' }
JSONataResolver >> resolveBinary: aSyntaxNode [

	| node left |
	node := self node: (JSONataBinaryNode nodeFor: aSyntaxNode value) for: aSyntaxNode.
	left := self resolve: aSyntaxNode left within: node.
	node left: left right: (self resolve: aSyntaxNode right within: node).
	^ node
]

{ #category : 'resolving - operators' }
JSONataResolver >> resolveBinding: aSyntaxNode [

	| node |
	node := (self node: JSONataBindingNode for: aSyntaxNode)
		        name: aSyntaxNode left value;
		        yourself.
	node expression: (self resolve: aSyntaxNode right within: node).
	^ node
]

{ #category : 'resolving - operators' }
JSONataResolver >> resolveBlock: aSyntaxNode [

	| node |
	node := self node: JSONataBlockNode for: aSyntaxNode.
	aSyntaxNode parts do: [ :part | node addExpression: (self resolve: part) ].
	^ node
]

{ #category : 'resolving - functions' }
JSONataResolver >> resolveCall: aSyntaxNode [

	^ self resolveCall: aSyntaxNode as: JSONataCallNode
]

{ #category : 'resolving - functions' }
JSONataResolver >> resolveCall: aSyntaxNode as: aClass [

	| node arguments |
	node := self node: aClass for: aSyntaxNode.
	arguments := aSyntaxNode parts collect: [ :argument | self resolve: argument within: node ] as: Array.
	node procedure: (self resolve: aSyntaxNode left) arguments: arguments.
	^ node
]

{ #category : 'resolving - operators' }
JSONataResolver >> resolveChain: aSyntaxNode [
	"The parents that an operand looks for are not found: the reference does not look around `~>`."

	| node left right |
	node := self node: JSONataChainNode for: aSyntaxNode.
	left := self resolve: aSyntaxNode left.
	right := self resolve: aSyntaxNode right.
	node left: left right: right.
	(left keepsArray or: [ right keepsArray ]) ifTrue: [ node beKeepingArray ].
	^ node
]

{ #category : 'resolving - operators' }
JSONataResolver >> resolveCoalescing: aSyntaxNode [
	"`a ?? b` is `$exists(a) ? a : b`."

	| node call argument consequence |
	node := self node: JSONataConditionNode for: aSyntaxNode.
	call := self node: JSONataCallNode for: aSyntaxNode.
	argument := self resolve: aSyntaxNode left within: call.
	call
		procedure: ((self node: JSONataVariableNode for: aSyntaxNode)
				 name: #exists;
				 yourself)
		arguments: { argument }.
	node takeParentsOf: call.
	consequence := self resolve: aSyntaxNode left within: node.
	node if: call then: consequence else: (self resolve: aSyntaxNode right within: node).
	^ node
]

{ #category : 'resolving - operators' }
JSONataResolver >> resolveCondition: aSyntaxNode [

	| node parts |
	node := self node: JSONataConditionNode for: aSyntaxNode.
	parts := aSyntaxNode parts collect: [ :part | self resolve: part within: node ].
	node if: parts first then: parts second else: (parts at: 3 ifAbsent: [ nil ]).
	^ node
]

{ #category : 'resolving - operators' }
JSONataResolver >> resolveDefault: aSyntaxNode [
	"`a ?: b` is `a ? a : b`."

	| node condition consequence |
	node := self node: JSONataConditionNode for: aSyntaxNode.
	condition := self resolve: aSyntaxNode left within: node.
	consequence := self resolve: aSyntaxNode left within: node.
	node if: condition then: consequence else: (self resolve: aSyntaxNode right within: node).
	^ node
]

{ #category : 'resolving - paths' }
JSONataResolver >> resolveDescendants: aSyntaxNode [

	^ self node: JSONataDescendantsNode for: aSyntaxNode
]

{ #category : 'resolving' }
JSONataResolver >> resolveEnd: aSyntaxNode [

	^ (self error: 'S0207' at: aSyntaxNode)
		  token: aSyntaxNode value;
		  signal
]

{ #category : 'resolving - paths' }
JSONataResolver >> resolveFilter: aSyntaxNode [

	| node step predicate filter |
	node := self resolve: aSyntaxNode left.
	step := node lastStep.
	step group ifNotNil: [ ^ (self errorOfToken: 'S0209' at: aSyntaxNode) signal ].
	predicate := self resolve: aSyntaxNode right.
	predicate wantedParents ifNotNil: [ :slots |
			slots do: [ :slot |
					slot isNextLevel
						ifTrue: [ step seekParent: slot ]
						ifFalse: [ slot goUp ] ] ].
	predicate wantedParents ifNotNil: [ step takeParentsOf: predicate ].
	filter := (self node: JSONataFilter for: aSyntaxNode)
		          expression: predicate;
		          yourself.
	node isPath
		ifTrue: [ step addStage: filter ]
		ifFalse: [ step addFilter: filter ].
	^ node
]

{ #category : 'resolving - paths' }
JSONataResolver >> resolveFocus: aSyntaxNode [

	| node step |
	node := self resolve: aSyntaxNode left.
	step := node lastStep.
	(step stages isNotNil or: [ step predicates isNotNil ]) ifTrue: [ ^ (self errorOfToken: 'S0215' at: aSyntaxNode) signal ].
	step isSort ifTrue: [ ^ (self errorOfToken: 'S0216' at: aSyntaxNode) signal ].
	aSyntaxNode keepsArray ifTrue: [ step beKeepingArray ].
	step focus: aSyntaxNode right value.
	step beTuple.
	^ node
]

{ #category : 'resolving - paths' }
JSONataResolver >> resolveGroup: aSyntaxNode [

	| node |
	node := self resolve: aSyntaxNode left.
	node group ifNotNil: [ ^ (self errorOfToken: 'S0210' at: aSyntaxNode) signal ].
	node group: ((self node: JSONataGrouping for: aSyntaxNode)
			 pairs: (aSyntaxNode parts collect: [ :pair | (self resolve: pair key) -> (self resolve: pair value) ] as: Array);
			 yourself).
	^ node
]

{ #category : 'resolving - paths' }
JSONataResolver >> resolveIndex: aSyntaxNode [

	| path step name |
	path := self resolve: aSyntaxNode left.
	path isPath ifFalse: [
			path asStepAfterAnother.
			path := self pathOf: path for: aSyntaxNode ].
	step := path lastStep.
	name := aSyntaxNode right value.
	step stages ifNil: [ step index: name ] ifNotNil: [ step addStage: (JSONataIndexStage name: name) ].
	step beTuple.
	^ path
]

{ #category : 'resolving - functions' }
JSONataResolver >> resolveLambda: aSyntaxNode [

	^ (self node: JSONataLambdaNode for: aSyntaxNode)
		  parameters: (aSyntaxNode parts collect: [ :parameter | parameter value ] as: Array)
		  signature: aSyntaxNode left
		  body: (self resolve: aSyntaxNode right) inTailPosition;
		  yourself
]

{ #category : 'resolving - values' }
JSONataResolver >> resolveLiteral: aSyntaxNode [

	^ (self node: JSONataLiteralNode for: aSyntaxNode)
		  value: aSyntaxNode value;
		  yourself
]

{ #category : 'resolving - paths' }
JSONataResolver >> resolveName: aSyntaxNode [
	"A name alone is a path of one step."

	| step path |
	step := (self node: JSONataNameNode for: aSyntaxNode)
		        name: aSyntaxNode value asString;
		        yourself.
	path := self pathOf: step for: aSyntaxNode.
	aSyntaxNode keepsArray ifTrue: [
			step beKeepingArray.
			path beKeepingSingletonArray ].
	^ path
]

{ #category : 'resolving - operators' }
JSONataResolver >> resolveNegation: aSyntaxNode [
	"The sign of a number is part of the number."

	| expression node |
	expression := self resolve: aSyntaxNode right.
	expression negated ifNotNil: [ :negated |
			negated from: aSyntaxNode start to: aSyntaxNode stop.
			^ negated ].
	node := (self node: JSONataNegationNode for: aSyntaxNode)
		        expression: expression;
		        yourself.
	node takeParentsOf: expression.
	^ node
]

{ #category : 'resolving - values' }
JSONataResolver >> resolveObject: aSyntaxNode [

	| node |
	node := self node: JSONataObjectNode for: aSyntaxNode.
	node members: ((self node: JSONataGrouping for: aSyntaxNode)
			 pairs: (aSyntaxNode parts
					  collect: [ :pair |
							  | key |
							  key := self resolve: pair key within: node.
							  key -> (self resolve: pair value within: node) ]
					  as: Array);
			 yourself).
	^ node
]

{ #category : 'resolving - paths' }
JSONataResolver >> resolveParent: aSyntaxNode [

	labelCount := labelCount + 1.
	^ (self node: JSONataParentNode for: aSyntaxNode)
		  slot: (JSONataAncestorSlot new
				   label: ('!' , labelCount asString) asSymbol;
				   yourself);
		  yourself
]

{ #category : 'resolving - functions' }
JSONataResolver >> resolvePartial: aSyntaxNode [

	^ self resolveCall: aSyntaxNode as: JSONataPartialNode
]

{ #category : 'resolving - paths' }
JSONataResolver >> resolvePath: aSyntaxNode [

	| first path rest |
	first := self resolve: aSyntaxNode left.
	path := self pathFrom: first for: aSyntaxNode.
	first isParent ifTrue: [ path takeParentsOf: first ].
	rest := self resolve: aSyntaxNode right.
	rest isPath
		ifTrue: [ rest steps do: [ :step | path addStep: step ] ]
		ifFalse: [
				rest asStepAfterAnother.
				path addStep: rest ].
	path from: aSyntaxNode start to: aSyntaxNode stop.
	path beJoined.
	^ path
]

{ #category : 'resolving - functions' }
JSONataResolver >> resolvePlaceholder: aSyntaxNode [

	^ self node: JSONataPlaceholderNode for: aSyntaxNode
]

{ #category : 'resolving - values' }
JSONataResolver >> resolveRegex: aSyntaxNode [

	^ (self node: JSONataRegexNode for: aSyntaxNode)
		  regex: aSyntaxNode value;
		  yourself
]

{ #category : 'resolving' }
JSONataResolver >> resolveRoot: aSyntaxNode [

	| node |
	node := self resolve: aSyntaxNode.
	node parentsToPass ifNotNil: [
			^ (node error: 'S0217')
				  token: node typeName;
				  signal ].
	^ node
]

{ #category : 'resolving - paths' }
JSONataResolver >> resolveSort: aSyntaxNode [

	| path sort |
	path := self resolve: aSyntaxNode left.
	path isPath ifFalse: [ path := self pathOf: path for: aSyntaxNode ].
	sort := self node: JSONataSortNode for: aSyntaxNode.
	sort terms: (aSyntaxNode parts collect: [ :term | term key -> (self resolve: term value within: sort) ] as: Array).
	path addStep: sort.
	path from: aSyntaxNode start to: aSyntaxNode stop.
	path resolveParents.
	^ path
]

{ #category : 'resolving - values' }
JSONataResolver >> resolveTemplate: aSyntaxNode [

	| node |
	node := self node: JSONataTemplateNode for: aSyntaxNode.
	node parts: (aSyntaxNode parts
			 collect: [ :part |
					 part isString
						 ifTrue: [ part ]
						 ifFalse: [ part key -> (self resolve: part value within: node) ] ]
			 as: Array).
	^ node
]

{ #category : 'resolving - functions' }
JSONataResolver >> resolveTransform: aSyntaxNode [

	| parts |
	parts := aSyntaxNode parts collect: [ :part | self resolve: part ].
	^ (self node: JSONataTransformNode for: aSyntaxNode)
		  pattern: parts first update: parts second deletion: (parts at: 3 ifAbsent: [ nil ]);
		  yourself
]

{ #category : 'resolving - values' }
JSONataResolver >> resolveVariable: aSyntaxNode [

	^ (self node: JSONataVariableNode for: aSyntaxNode)
		  name: aSyntaxNode value;
		  yourself
]

{ #category : 'resolving - paths' }
JSONataResolver >> resolveWildcard: aSyntaxNode [

	^ self node: JSONataWildcardNode for: aSyntaxNode
]

{ #category : 'initialization' }
JSONataResolver >> source: aString [

	source := aString
]
