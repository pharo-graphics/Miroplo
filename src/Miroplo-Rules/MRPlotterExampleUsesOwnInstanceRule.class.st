"
I am a Renraku rule checking that the examples of a plotter are built on its own instances: an `example…` method on the class side of a subclass of `MRPlotter` must send, to `self` or to its class, at least one `instance…` method that its class defines. A plot is documented by the class of its plotters, not by `MRFigure` or `MRChart`, whose instances are optional.

## Examples

```
MRPlotterExampleUsesOwnInstanceRule exampleExamplesBreakingTheRule
```

## Design Rationale

- The rule is about where the instances used by an example are defined, not how many there are: one instance of the class is enough, whatever else the example builds (charts, figures, other plotters).
- An example is a class-side method whose selector starts with `example` or that has the `<example>` pragma; an instance method is a method whose selector starts with `instance` or that has the `<sampleInstance>` pragma, as the conventions of the package name them.
- The instance must be defined by the class itself (`includesSelector:`): an inherited one does not document it.
- The receiver must be `self` or the class itself: `MRChart instanceLinePlotType` does not count even when the plotter class defines a method with the same selector.

## Usage

1. Renraku creates me, as every rule whose class answers true to `checksMethod`, and runs me on the methods it criticizes (for instance `ReCriticEngine critiquesOf: aMethod`); I am in the group Miroplo.
2. Renraku sends me `basicCheck:` with a compiled method, and reports a critique when I answer true.

- I hold no state between checks.

## Implementation Notes

- Renraku caches its rules: after loading me in a running image, `ReRuleManager reset` makes me run.
"
Class {
	#name : 'MRPlotterExampleUsesOwnInstanceRule',
	#superclass : 'ReAbstractRule',
	#category : 'Miroplo-Rules',
	#package : 'Miroplo-Rules'
}

{ #category : 'testing - interest' }
MRPlotterExampleUsesOwnInstanceRule class >> checksMethod [

	^ true
]

{ #category : 'examples' }
MRPlotterExampleUsesOwnInstanceRule class >> exampleExamplesBreakingTheRule [
	"Inspect the examples of the plotters that do not use an instance method of their class."

	<example>
	| rule |
	rule := self instanceRule.
	^ ((MRPlotter withAllSubclasses flatCollect: [ :each | each class methods ]) select: [ :each | rule basicCheck: each ]) inspect
]

{ #category : 'accessing' }
MRPlotterExampleUsesOwnInstanceRule class >> group [

	^ 'Miroplo'
]

{ #category : 'instances' }
MRPlotterExampleUsesOwnInstanceRule class >> instanceRule [
	"Answer the rule, ready to check methods with basicCheck:."

	<sampleInstance>
	^ self new
]

{ #category : 'accessing' }
MRPlotterExampleUsesOwnInstanceRule class >> ruleName [

	^ 'Example of a plotter without an instance method of its class'
]

{ #category : 'manifest' }
MRPlotterExampleUsesOwnInstanceRule class >> uniqueIdentifierName [
	"This name should be unique and should change only when the rule completely changes semantics."

	^ 'MRPlotterExampleUsesOwnInstanceRule'
]

{ #category : 'running' }
MRPlotterExampleUsesOwnInstanceRule >> basicCheck: aMethod [
	"Answer whether aMethod is an example of a plotter that sends no instance method of its class."

	^ (self isPlotterExample: aMethod) and: [ (self usesAnInstanceOfItsClass: aMethod) not ]
]

{ #category : 'private - testing' }
MRPlotterExampleUsesOwnInstanceRule >> isClass: aMetaclass receiverOf: aMessageNode [
	"Answer whether aMessageNode is sent to self or to the class of aMetaclass, named by its global."

	| receiver |
	receiver := aMessageNode receiver.
	receiver isSelfVariable ifTrue: [ ^ true ].
	^ receiver isGlobalVariable and: [ receiver variable value == aMetaclass instanceSide ]
]

{ #category : 'private - testing' }
MRPlotterExampleUsesOwnInstanceRule >> isInstanceMethod: aMethod [
	"Answer whether aMethod answers a sample instance: its selector starts with instance, or it has the sampleInstance pragma."

	^ (aMethod selector beginsWith: 'instance') or: [ aMethod hasPragmaNamed: #sampleInstance ]
]

{ #category : 'private - testing' }
MRPlotterExampleUsesOwnInstanceRule >> isPlotterExample: aMethod [
	"Answer whether aMethod is a class-side example of a plotter: its selector starts with example, or it has the example pragma."

	| class |
	class := aMethod methodClass.
	class isClassSide ifFalse: [ ^ false ].
	(class instanceSide includesBehavior: MRPlotter) ifFalse: [ ^ false ].
	^ (aMethod selector beginsWith: 'example') or: [ aMethod hasPragmaNamed: #example ]
]

{ #category : 'accessing' }
MRPlotterExampleUsesOwnInstanceRule >> rationale [

	^ 'The examples of a plotter (a subclass of MRPlotter) document it: they build their charts and figures on the instance methods (instance... or <sampleInstance>) that the plotter class defines, not on instances of MRFigure or MRChart.'
]

{ #category : 'private - testing' }
MRPlotterExampleUsesOwnInstanceRule >> usesAnInstanceOfItsClass: aMethod [
	"Answer whether aMethod sends, to itself or to its class, an instance method that its class defines."

	| class |
	class := aMethod methodClass.
	^ aMethod ast sendNodes anySatisfy: [ :node |
		  (self isClass: class receiverOf: node) and: [
			  (class includesSelector: node selector) and: [ self isInstanceMethod: class >> node selector ] ] ]
]
