"
I am the settings a user chose on a base example: a record of changes, replayed on a new chart each time one is asked, and written as the code building that chart.

## Examples

```
MRChartConfiguration instanceStackedPenguins
```

## Design Rationale

- I replay changes on a fresh chart instead of editing a live one: nothing is read back from the chart, so no getter is needed, and the code shows the user's changes only, with the messages of the real API (`beStacked`, not a setter added for a tool).
- A value set back to its default removes its change, so the code never shows a default.
- The code is the source of the base example (its statements, the answer named `plot` or `chart`), then the changes of the plot, of each part (`(plot series at: 2) color: …`) and of the chart.

## Usage

1. `MRStudioPresenter` creates me with `on:` for the chosen base example, sends `at:set:to:` at each edit and `reset`, and shows `newChart` and `code`.
2. `MRDocumentationGenerator` creates one of me per variation, with one change, and renders `newChart`.

I am mutable, owned by one studio or one variation.
"
Class {
	#name : 'MRChartConfiguration',
	#superclass : 'Object',
	#instVars : [
		'baseExample',
		'changes'
	],
	#category : 'Miroplo-Description',
	#package : 'Miroplo',
	#tag : 'Description'
}

{ #category : 'instances' }
MRChartConfiguration class >> instanceStackedPenguins [

	<sampleInstance>
	^ (self on: MRBarPlot class >> #basePenguinMasses)
		  at: #plot set: (MRBarPlot parameters detect: [ :each | each name = #arrangement ]) to: #stacked;
		  yourself
]

{ #category : 'instance creation' }
MRChartConfiguration class >> on: aCompiledMethod [
	"Answer a configuration of the base example aCompiledMethod, a class-side method marked <baseExample>, without changes."

	^ self new
		  initializeOn: aCompiledMethod;
		  yourself
]

{ #category : 'private' }
MRChartConfiguration >> applyChangesTo: aPlot [

	(self changesOf: #plot) do: [ :each | each applyTo: aPlot ].
	self partIndexes do: [ :index |
		| part |
		part := (aPlot perform: aPlot class partsSelector) at: index.
		(self changesOf: index) do: [ :each | each applyTo: part ] ]
]

{ #category : 'changing' }
MRChartConfiguration >> at: aTarget set: aParameter to: aValue [
	"Record that aParameter takes aValue on aTarget: #chart, #plot or the index of a part of the plot. A value back to the default removes the change."

	changes removeAllSuchThat: [ :each | each changes: aTarget parameter: aParameter ].
	(aParameter isDefault: aValue) ifFalse: [ changes add: (MRSettingChange target: aTarget parameter: aParameter value: aValue) ]
]

{ #category : 'accessing' }
MRChartConfiguration >> baseExample [

	^ baseExample
]

{ #category : 'accessing' }
MRChartConfiguration >> changes [

	^ changes asArray
]

{ #category : 'private' }
MRChartConfiguration >> changesOf: aTarget [

	^ changes select: [ :each | each target = aTarget ]
]

{ #category : 'private' }
MRChartConfiguration >> changesThePlot [
	"Answer whether a change goes to the plot or one of its parts."

	^ changes anySatisfy: [ :each | each target ~= #chart ]
]

{ #category : 'code' }
MRChartConfiguration >> code [
	"Answer the code building my chart: the statements of my base example, then my changes, plot, parts and chart."

	| ast isChart temporaries |
	ast := baseExample ast.
	isChart := self newBase isChart.
	temporaries := ast temporaryNames asOrderedCollection.
	temporaries addAll: (((isChart and: [ self changesThePlot not ])
		  ifTrue: [ #( 'chart' ) ]
		  ifFalse: [ #( 'plot' 'chart' ) ]) reject: [ :each | temporaries includes: each ]).
	^ String cr join: (OrderedCollection new
		   add: ('| {1} |' format: { (' ' join: temporaries) });
		   addAll: (ast statements allButLast collect: [ :each | each formattedCode , '.' ]);
		   addAll: (self codeOfThePlotAfter: ast statements last value formattedCode isChart: isChart);
		   addAll: (self codeOf: (self changesOf: #chart) sentTo: 'chart');
		   add: 'chart';
		   yourself)
]

{ #category : 'code' }
MRChartConfiguration >> codeOf: aCollectionOfChanges sentTo: aReceiverString [
	"Answer the lines sending aCollectionOfChanges to aReceiverString: one statement, or a cascade of several."

	aCollectionOfChanges ifEmpty: [ ^ #(  ) ].
	aCollectionOfChanges size = 1 ifTrue: [ ^ { (aReceiverString , ' ' , aCollectionOfChanges first code , '.') } ].
	^ { aReceiverString } , (aCollectionOfChanges allButLast collect: [ :each | String tab , each code , ';' ])
	  , { (String tab , aCollectionOfChanges last code , '.') }
]

{ #category : 'code' }
MRChartConfiguration >> codeOfThePlotAfter: aString isChart: aBoolean [
	"Answer the lines naming the plot and the chart answered by my base example (aString), and changing the plot and its parts."

	| lines |
	lines := OrderedCollection new.
	aBoolean
		ifTrue: [
			aString = 'chart' ifFalse: [ lines add: ('chart := {1}.' format: { aString }) ].
			self changesThePlot ifTrue: [ lines add: 'plot := chart plotters first.' ] ]
		ifFalse: [ lines add: ('plot := {1}.' format: { aString }) ].
	lines addAll: (self codeOf: (self changesOf: #plot) sentTo: 'plot').
	self partIndexes do: [ :index |
		lines addAll: (self codeOf: (self changesOf: index) sentTo: ('(plot {1} at: {2})' format: {
			  self partsSelector.
			  index })) ].
	aBoolean ifFalse: [
		lines
			add: 'chart := MRChart new.';
			add: 'chart addPlotter: plot.' ].
	^ lines
]

{ #category : 'initialization' }
MRChartConfiguration >> initializeOn: aCompiledMethod [

	baseExample := aCompiledMethod.
	changes := OrderedCollection new
]

{ #category : 'building' }
MRChartConfiguration >> newBase [

	^ baseExample methodClass instanceSide perform: baseExample selector
]

{ #category : 'building' }
MRChartConfiguration >> newChart [
	"Answer a new chart of my base example, with my changes sent to it, its plot and the parts of its plot."

	| base chart plot |
	base := self newBase.
	plot := base isChart
		        ifTrue: [ base plotters first ]
		        ifFalse: [ base ].
	self applyChangesTo: plot.
	chart := base isChart
		         ifTrue: [ base ]
		         ifFalse: [
			         MRChart new
				         addPlotter: plot;
				         yourself ].
	(self changesOf: #chart) do: [ :each | each applyTo: chart ].
	^ chart
]

{ #category : 'building' }
MRChartConfiguration >> newPlot [
	"Answer the plot of a new base example, the first plotter when the example answers a chart."

	| base |
	base := self newBase.
	^ base isChart
		  ifTrue: [ base plotters first ]
		  ifFalse: [ base ]
]

{ #category : 'private' }
MRChartConfiguration >> partIndexes [

	^ (changes collect: [ :each | each target ] thenSelect: [ :each | each isInteger ]) asSet asSortedCollection asArray
]

{ #category : 'private' }
MRChartConfiguration >> partsSelector [
	"Answer the message answering the parts of the plot of my base example."

	^ self newPlot class partsSelector
]

{ #category : 'changing' }
MRChartConfiguration >> reset [

	changes removeAll
]

{ #category : 'accessing' }
MRChartConfiguration >> valueAt: aTarget of: aParameter [
	"Answer the value aParameter takes on aTarget: the one set, or its default."

	^ (changes detect: [ :each | each changes: aTarget parameter: aParameter ] ifNone: [ ^ aParameter default ]) settingValue
]
