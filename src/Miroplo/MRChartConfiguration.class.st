"
I am the settings a user chose on a base example, or on a table of the user's own data: a record of changes, replayed on a new chart each time one is asked, and written as the code building that chart.

## Examples

```
MRChartConfiguration instanceStackedPenguins.
MRChartConfiguration instanceStackedFruitTable
```

## Design Rationale

- I exist because a tool must both show a chart and give back the code building it, and a chart cannot give back its code: it does not remember how it was built, and reading its state back would need a getter for every setting and knowing which values are defaults. A record of changes can be both replayed and written.
- I replay changes on a fresh chart instead of editing a live one: nothing is read back from the chart, so no getter is needed, and the code shows the user's changes only, with the messages of the real API (`beStacked`, not a setter added for a tool). Undoing a change, or setting a value back to its default, only edits my record: editing a live chart would need to know how to undo each setting (`beStacked`, `barWidth:`…).
- I am separate from the studio so that the studio and the documentation share me: `MRDocumentationGenerator`, in this package, renders variations without any UI, and the studio is in another package (`Miroplo-Studio`). I can be tested without a window.
- A value set back to the one of my base removes its change, so the code never repeats what the base example already does. The value of my base is the one a parameter with a getter (`MRParameter>>getter:`) reads on a fresh base, such as `bandsShown` for a base example sending `showBands`, else its default: the studio shows the settings of the base example as they are.
- My base is a base example or a table (`table:`, read by `MRBarPlot class>>table:`), never both: `table:` and `baseExample:` switch between them and keep my changes, so a user can try their settings on their own data and back. The code of a table starts with `plot := MRBarPlot table: …`, the table written as a literal array.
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
		'changes',
		'table',
		'pristineBase'
	],
	#category : 'Miroplo-Description',
	#package : 'Miroplo',
	#tag : 'Description'
}

{ #category : 'instances' }
MRChartConfiguration class >> instanceStackedFruitTable [

	<sampleInstance>
	^ (self table: #( #( 'Fruit' 'Supply' 'Demand' ) #( 'apple' 40 30 ) #( 'cherry' 30 35 ) ))
		  at: #plot set: (MRBarPlot parameters detect: [ :each | each name = #arrangement ]) to: #stacked;
		  yourself
]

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

{ #category : 'instance creation' }
MRChartConfiguration class >> table: aCollectionOfRows [
	"Answer a configuration building its charts from a bar plot of aCollectionOfRows (see MRBarPlot class>>table:), without changes."

	^ self new
		  table: aCollectionOfRows;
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
	"Record that aParameter takes aValue on aTarget: #chart, #plot or the index of a part of the plot. A value back to the one of my base removes the change."

	changes removeAllSuchThat: [ :each | each changes: aTarget parameter: aParameter ].
	aValue = (self baseValueAt: aTarget of: aParameter) ifFalse: [
		changes add: (MRSettingChange target: aTarget parameter: aParameter value: aValue) ]
]

{ #category : 'accessing' }
MRChartConfiguration >> baseExample [

	^ baseExample
]

{ #category : 'accessing' }
MRChartConfiguration >> baseExample: aCompiledMethod [
	"Build my charts from the base example aCompiledMethod again, instead of a table, keeping my changes."

	baseExample := aCompiledMethod.
	table := #(  ).
	pristineBase := nil
]

{ #category : 'accessing' }
MRChartConfiguration >> baseTargetAt: aTarget [
	"Answer aTarget in my pristine base, to be read and never changed: its chart (#chart), its plot (#plot) or the part of its plot at the index aTarget."

	^ self target: aTarget in: self pristineBase
]

{ #category : 'accessing' }
MRChartConfiguration >> baseValueAt: aTarget of: aParameter [
	"Answer the value aParameter takes on aTarget in my base, before my changes: the one its getter answers on my pristine base (bandsShown...), else its default."

	^ aParameter valueOn: (self baseTargetAt: aTarget)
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
	"Answer the code building my chart: the statements of my base example as written, comments included, or the bar plot of my table, then my changes, plot, parts and chart."

	| ast isChart temporaries |
	self isTableBased ifTrue: [ ^ self codeOfTable ].
	ast := baseExample ast.
	isChart := self pristineBase isChart.
	temporaries := ast temporaryNames asOrderedCollection.
	temporaries addAll: (((isChart and: [ self changesThePlot not ])
		  ifTrue: [ #( 'chart' ) ]
		  ifFalse: [ #( 'plot' 'chart' ) ]) reject: [ :each | temporaries includes: each ]).
	^ String cr join: (OrderedCollection new
		   add: ('| {1} |' format: { (' ' join: temporaries) });
		   addAll: (ast statements allButLast collect: [ :each | (self sourceOf: each) , '.' ]);
		   addAll: (self codeOfThePlotAfter: (self sourceOf: ast statements last value) isChart: isChart);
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
MRChartConfiguration >> codeOfTable [
	"Answer the code building my chart from my table: its bar plot, then my changes, plot, parts and chart."

	^ String cr join: (OrderedCollection new
		   add: '| plot chart |';
		   addAll: (self codeOfThePlotAfter: ('MRBarPlot table: {1}' format: { table storeString }) isChart: false);
		   addAll: (self codeOf: (self changesOf: #chart) sentTo: 'chart');
		   add: 'chart';
		   yourself)
]

{ #category : 'code' }
MRChartConfiguration >> codeOfThePlotAfter: aString isChart: aBoolean [
	"Answer the lines naming the plot and the chart answered by my base example (aString), and changing the plot and its parts. A name already given to the plot or chart by the example is not assigned to itself."

	| lines |
	lines := OrderedCollection new.
	aBoolean
		ifTrue: [
			aString = 'chart' ifFalse: [ lines add: ('chart := {1}.' format: { aString }) ].
			self changesThePlot ifTrue: [ lines add: 'plot := chart plotters first.' ] ]
		ifFalse: [ aString = 'plot' ifFalse: [ lines add: ('plot := {1}.' format: { aString }) ] ].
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
MRChartConfiguration >> initialize [

	super initialize.
	table := #(  ).
	changes := OrderedCollection new
]

{ #category : 'initialization' }
MRChartConfiguration >> initializeOn: aCompiledMethod [

	baseExample := aCompiledMethod
]

{ #category : 'testing' }
MRChartConfiguration >> isTableBased [
	"Answer whether my charts are built from a table given by the user instead of my base example."

	^ table isNotEmpty
]

{ #category : 'building' }
MRChartConfiguration >> newBase [

	^ self isTableBased
		  ifTrue: [ MRBarPlot table: table ]
		  ifFalse: [ baseExample methodClass instanceSide perform: baseExample selector ]
]

{ #category : 'accessing' }
MRChartConfiguration >> newBaseTargetAt: aTarget [
	"Answer aTarget in a new base, without my changes: its chart (#chart), its plot (#plot) or the part of its plot at the index aTarget."

	^ self target: aTarget in: self newBase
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

{ #category : 'accessing' }
MRChartConfiguration >> partsSelector [
	"Answer the message answering the parts of the plot of my base example."

	^ (self baseTargetAt: #plot) class partsSelector
]

{ #category : 'private' }
MRChartConfiguration >> pristineBase [
	"Answer a base built once and never changed, which the getters of the parameters read: building the base for each parameter made the Studio slow on examples of many patches."

	^ pristineBase ifNil: [ pristineBase := self newBase ]
]

{ #category : 'changing' }
MRChartConfiguration >> reset [

	changes removeAll
]

{ #category : 'private - code' }
MRChartConfiguration >> sourceOf: aNode [
	"Answer the code of aNode as written in my base example, with its comments, moved one tab left: a statement of a method is indented by one tab. The receiver self, the class of my base example, is named, so that the code runs in a playground."

	| source className |
	className := baseExample methodClass instanceSide name.
	source := baseExample sourceCode copyFrom: aNode start to: aNode stop.
	((aNode allChildren select: [ :each | each isSelfVariable ]) asIdentitySet asSortedCollection: [ :a :b | a start > b start ])
		do: [ :each | source := source copyReplaceFrom: each start - aNode start + 1 to: each stop - aNode start + 1 with: className ].
	^ String cr join: (source lines collect: [ :each |
		   (each beginsWith: String tab)
			   ifTrue: [ each allButFirst ]
			   ifFalse: [ each ] ])
]

{ #category : 'accessing' }
MRChartConfiguration >> table [
	"Answer the rows my charts are built from, empty when they are built from my base example."

	^ table
]

{ #category : 'accessing' }
MRChartConfiguration >> table: aCollectionOfRows [
	"Build my charts from a bar plot of aCollectionOfRows (see MRBarPlot class>>table:) instead of my base example, keeping my changes. Raise an error if MRBarPlot does not accept the table."

	MRBarPlot table: aCollectionOfRows.
	table := aCollectionOfRows.
	pristineBase := nil
]

{ #category : 'private' }
MRChartConfiguration >> target: aTarget in: aBase [
	"Answer aTarget in aBase: its chart (#chart), its plot (#plot) or the part of its plot at the index aTarget."

	| plot |
	plot := aBase isChart
		        ifTrue: [ aBase plotters first ]
		        ifFalse: [ aBase ].
	aTarget = #chart ifTrue: [
		^ aBase isChart
			  ifTrue: [ aBase ]
			  ifFalse: [
				  plot chart ifNil: [
					  MRChart new
						  addPlotter: plot;
						  yourself ] ] ].
	aTarget = #plot ifTrue: [ ^ plot ].
	^ (plot perform: plot class partsSelector) at: aTarget
]

{ #category : 'accessing' }
MRChartConfiguration >> valueAt: aTarget of: aParameter [
	"Answer the value aParameter takes on aTarget: the one set, or the one of my base (see baseValueAt:of:)."

	^ (changes detect: [ :each | each changes: aTarget parameter: aParameter ] ifNone: [ ^ self baseValueAt: aTarget of: aParameter ])
		  settingValue
]
