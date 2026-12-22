"
I am the Miroplo studio: I let a user see how a chart is defined. I list the plotters that have base examples and their base examples; I show the summary of the chosen plotter, a form with an editor per parameter of the chart, the plot and each part of the plot, the chart drawn and the code building it. Each edit draws the chart again and updates the code; Reset drops all the changes and Copy code copies the code.

## Examples

```
MRStudioPresenter exampleStudio
```

## Design Rationale

- I am built entirely on the descriptions of the classes (`TMRDescribed`, `MRParameter`), as the layout studio of Laymina (`LmLayoutStudioPresenter`) is built on its layout classes: a newly described plotter appears without changing me.
- The state is an `MRChartConfiguration`: I replay its changes on a new chart at each edit, and the code I show is its `code`.
- The form is built again when the example changes, since the number of parts (series) differs.

## Usage

Open me with `MRStudioPresenter new open`.
"
Class {
	#name : 'MRStudioPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'plotterList',
		'exampleList',
		'summaryText',
		'formPresenter',
		'editors',
		'chartPresenter',
		'codePresenter',
		'resetButton',
		'copyButton',
		'configuration',
		'chart'
	],
	#category : 'Miroplo-Studio',
	#package : 'Miroplo-Studio'
}

{ #category : 'examples' }
MRStudioPresenter class >> exampleStudio [

	<example>
	^ self new open
]

{ #category : 'instances' }
MRStudioPresenter class >> instanceOnBars [

	<sampleInstance>
	^ self new
]

{ #category : 'private' }
MRStudioPresenter >> buildForm [
	"Show an editor per parameter of each level, under the title of its level."

	| box |
	box := SpBoxLayout newTopToBottom
		       spacing: 4;
		       yourself.
	editors := OrderedCollection new.
	self describedLevels do: [ :level |
		box
			add: (self newLabel
				 label: level key;
				 displayBold: [ :each | true ];
				 yourself)
			expand: false.
		level value value parameters do: [ :each |
			| editor |
			editor := self newEditorOf: each at: level value key.
			editors add: editor.
			box add: editor height: 28 ] ].
	formPresenter layout: (SpScrollableLayout with: box)
]

{ #category : 'accessing' }
MRStudioPresenter >> chart [
	"Answer the chart drawn, built from my configuration."

	^ chart
]

{ #category : 'accessing' }
MRStudioPresenter >> codePresenter [

	^ codePresenter
]

{ #category : 'accessing' }
MRStudioPresenter >> configuration [

	^ configuration
]

{ #category : 'initialization' }
MRStudioPresenter >> connectPresenters [

	plotterList whenSelectionChangedDo: [ :selection | selection selectedItem ifNotNil: [ :each | self plotterChosen: each ] ].
	exampleList whenSelectionChangedDo: [ :selection | selection selectedItem ifNotNil: [ :each | self exampleChosen: each ] ].
	plotterList selectIndex: 1
]

{ #category : 'accessing' }
MRStudioPresenter >> copyButton [

	^ copyButton
]

{ #category : 'layout' }
MRStudioPresenter >> defaultLayout [
	"The plotters and their examples on the left, the form in the middle, the chart above its code on the right."

	^ SpPanedLayout newLeftToRight
		  positionOfSlider: 220;
		  add: (SpBoxLayout newTopToBottom
			   spacing: 6;
			   add: plotterList;
			   add: exampleList height: 120;
			   add: summaryText height: 120;
			   yourself);
		  add: (SpPanedLayout newLeftToRight
			   positionOfSlider: 330;
			   add: formPresenter;
			   add: (SpBoxLayout newTopToBottom
				    spacing: 6;
				    add: chartPresenter;
				    add: codePresenter height: 220;
				    add: (SpBoxLayout newLeftToRight
					     spacing: 6;
					     add: resetButton expand: false;
					     add: copyButton expand: false;
					     yourself)
				    expand: false;
				    yourself);
			   yourself);
		  yourself
]

{ #category : 'private' }
MRStudioPresenter >> describedLevels [
	"Answer a title -> target -> described class per level of the chart: the chart, the plot and each of its parts."

	| plot |
	plot := configuration newPlot.
	^ {
		  ('Chart' -> (#chart -> MRChart)).
		  ('Plot' -> (#plot -> plot class)) } , (plot describedParts withIndexCollect: [ :each :index |
			   ('{1} {2}' format: {
				    each class name.
				    index }) -> (index -> each class) ])
]

{ #category : 'private' }
MRStudioPresenter >> describedPlotters [
	"Answer the plotter classes with base examples, by name."

	^ (MRPlotter allSubclasses select: [ :each | each baseExamples isNotEmpty ]) asSortedCollection: [ :a :b | a name <= b name ]
]

{ #category : 'accessing' }
MRStudioPresenter >> editors [

	^ editors asArray
]

{ #category : 'actions' }
MRStudioPresenter >> exampleChosen: aCompiledMethod [

	configuration := MRChartConfiguration on: aCompiledMethod.
	self buildForm.
	self refresh
]

{ #category : 'accessing' }
MRStudioPresenter >> exampleList [

	^ exampleList
]

{ #category : 'initialization' }
MRStudioPresenter >> initializePresenters [

	plotterList := self newEasyListView
		               items: self describedPlotters;
		               display: [ :each | each name ];
		               yourself.
	exampleList := self newEasyListView
		               display: [ :each | each selector ];
		               yourself.
	summaryText := self newText
		               beNotEditable;
		               yourself.
	formPresenter := self newPresenter.
	editors := #(  ).
	chartPresenter := self instantiate: SpBlocPresenter.
	codePresenter := self newCode
		                 beNotEditable;
		                 yourself.
	resetButton := self newButton
		               label: 'Reset';
		               help: 'Drop all the changes: back to the base example.';
		               action: [ self reset ];
		               yourself.
	copyButton := self newButton
		              label: 'Copy code';
		              help: 'Copy the code building the chart.';
		              action: [ Clipboard clipboardText: configuration code ];
		              yourself
]

{ #category : 'initialization' }
MRStudioPresenter >> initializeWindow: aWindowPresenter [

	super initializeWindow: aWindowPresenter.
	aWindowPresenter
		title: 'Miroplo studio';
		initialExtent: 1300 @ 760
]

{ #category : 'private' }
MRStudioPresenter >> newEditorOf: aParameter at: aTarget [

	^ (self instantiate: MRParameterEditorPresenter)
		  setParameter: aParameter target: aTarget value: (configuration valueAt: aTarget of: aParameter);
		  whenValueChangedDo: [ :editor |
			  configuration at: editor target set: editor parameter to: editor currentValue.
			  self refresh ];
		  yourself
]

{ #category : 'actions' }
MRStudioPresenter >> plotterChosen: aClass [

	summaryText text: aClass summary.
	exampleList items: aClass baseExamples asArray.
	exampleList selectIndex: 1
]

{ #category : 'accessing' }
MRStudioPresenter >> plotterList [

	^ plotterList
]

{ #category : 'private' }
MRStudioPresenter >> refresh [
	"Draw the chart of my configuration again and show its code."

	| figure |
	chart := configuration newChart.
	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: chart.
	chartPresenter blocElement: figure.
	codePresenter text: configuration code
]

{ #category : 'actions' }
MRStudioPresenter >> reset [
	"Drop all the changes and show the editors at their defaults."

	configuration reset.
	self buildForm.
	self refresh
]

{ #category : 'accessing' }
MRStudioPresenter >> resetButton [

	^ resetButton
]

{ #category : 'accessing' }
MRStudioPresenter >> summaryText [

	^ summaryText
]
