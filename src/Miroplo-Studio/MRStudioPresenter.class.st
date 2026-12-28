"
I am the Miroplo studio: I let a user see how a chart is defined. I list the plotters that have base examples and their base examples; I show the summary of the chosen plotter, a form with an editor per parameter of the chart, the plot and each part of the plot, the chart drawn and the code building it. Each edit draws the chart again and updates the code; Reset drops all the changes and Copy code copies the code.

With ""My data"", the user draws their own data instead of an example: I show a code pane, filled with the data of the example as an array of rows, and Apply draws the rows written there, keeping the changes of the form. Only plotters that read tables (`MRPlotter class>>readsTables`, bar plots for now) offer it.

## Examples

```
MRStudioPresenter exampleStudio
```

## Design Rationale

- I am built entirely on the descriptions of the classes (`TMRDescribed`, `MRParameter`), as the layout studio of Laymina (`LmLayoutStudioPresenter`) is built on its layout classes: a newly described plotter appears without changing me.
- The state is an `MRChartConfiguration`: I replay its changes on a new chart at each edit, and the code I show is its `code`.
- The form is built again when the example or the data changes, since the number of parts (series) differs.
- The data pane and the example list take turns in one place: I keep that place as a layout (`dataLayout`) and swap them with `replace:with:`, so each keeps its state. A failed Apply (code that does not compile, or rows `MRBarPlot class>>table:` refuses) keeps the last chart and shows the message under the pane, without a dialog.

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
		'chart',
		'exampleDataButton',
		'myDataButton',
		'dataLayout',
		'dataPane',
		'dataCode',
		'applyButton',
		'dataErrorLabel',
		'chartLabel',
		'chosenPlotter'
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

{ #category : 'accessing' }
MRStudioPresenter >> applyButton [

	^ applyButton
]

{ #category : 'actions' }
MRStudioPresenter >> applyData [
	"Draw the rows the user wrote, keeping the changes. When they do not compile or are not a table, keep the chart and show why."

	[ configuration table: (self class compiler evaluate: dataCode text) ]
		on: Error
		do: [ :error | ^ dataErrorLabel label: error messageText ].
	dataErrorLabel label: ''.
	self buildForm.
	self refresh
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
MRStudioPresenter >> chartLabel [

	^ chartLabel
]

{ #category : 'accessing' }
MRStudioPresenter >> chartPresenter [

	^ chartPresenter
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

	plotterList whenFilterChangedDo: [ :text | self reselectChosenPlotter ].
	plotterList whenSelectionChangedDo: [ :selection | selection selectedItem ifNotNil: [ :each | self plotterChosen: each ] ].
	exampleList whenSelectionChangedDo: [ :selection | selection selectedItem ifNotNil: [ :each | self exampleChosen: each ] ].
	myDataButton whenActivatedDo: [ self showMyData ].
	exampleDataButton whenActivatedDo: [ self showExampleData ].
	plotterList selectIndex: 1
]

{ #category : 'accessing' }
MRStudioPresenter >> copyButton [

	^ copyButton
]

{ #category : 'accessing' }
MRStudioPresenter >> dataCode [

	^ dataCode
]

{ #category : 'accessing' }
MRStudioPresenter >> dataErrorLabel [

	^ dataErrorLabel
]

{ #category : 'accessing' }
MRStudioPresenter >> dataLayout [

	^ dataLayout
]

{ #category : 'accessing' }
MRStudioPresenter >> dataPane [

	^ dataPane
]

{ #category : 'layout' }
MRStudioPresenter >> defaultLayout [
	"On the left, the plotters under their filter, the data switch and the examples or the user's data, then the form, with the comment of the plotter below both, as wide as them. On the right, the chart under its label above its code. Splitters let the user enlarge the comment and the code panes."

	^ SpPanedLayout newLeftToRight
		  positionOfSlider: 630;
		  add: (SpPanedLayout newTopToBottom
			   positionOfSlider: 0.85;
			   add: (SpPanedLayout newLeftToRight
				    positionOfSlider: 300;
				    add: (SpBoxLayout newTopToBottom
					     spacing: 6;
					     add: plotterList;
					     add: (SpBoxLayout newLeftToRight
						      spacing: 6;
						      add: exampleDataButton expand: false;
						      add: myDataButton expand: false;
						      yourself)
					     expand: false;
					     add: dataLayout height: 220;
					     yourself);
				    add: formPresenter;
				    yourself);
			   add: summaryText;
			   yourself);
		  add: (SpPanedLayout newTopToBottom
			   positionOfSlider: 0.65;
			   add: (SpBoxLayout newTopToBottom
				    spacing: 4;
				    add: chartLabel expand: false;
				    add: chartPresenter;
				    yourself);
			   add: (SpBoxLayout newTopToBottom
				    spacing: 6;
				    add: codePresenter;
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
	"Answer a title -> target -> described class per level of the chart: the chart (an `MRChart`, a subclass such as `MRKiviat`, or a composite chart when the example answers one), the plot and each of its parts. A composite whose cells are all alike, such as a pair plot, has its own level only."

	| chartClass plot |
	chartClass := (configuration baseTargetAt: #chart) class.
	chartClass editsMainPlot ifFalse: [ ^ { ('Chart' -> (#chart -> chartClass)) } ].
	plot := configuration baseTargetAt: #plot.
	^ {
		  ('Chart' -> (#chart -> chartClass)).
		  ('Plot' -> (#plot -> plot class)) } , (plot describedParts withIndexCollect: [ :each :index |
			   ('{1} {2}' format: {
				    each class name.
				    index }) -> (index -> each class) ])
]

{ #category : 'accessing' }
MRStudioPresenter >> describedPlotters [
	"Answer the plotter classes and the composite chart classes with base examples, by name. The composites list the plotters they can show by asking them (see `MRCompositeChart class>>hostedPlotterClasses`)."

	^ (MRPlotter allSubclasses , MRCompositeChart allSubclasses select: [ :each | each baseExamples isNotEmpty ])
		  asSortedCollection: [ :a :b | a name <= b name ]
]

{ #category : 'accessing' }
MRStudioPresenter >> editors [

	^ editors asArray
]

{ #category : 'initialization' }
MRStudioPresenter >> exampleActions [
	"Answer the context menu of the list of examples: browse the method of the selected one."

	^ SpActionGroup new
		  addActionWith: [ :action |
			  action
				  name: 'Browse';
				  description: 'Browse the method of the selected example.';
				  actionEnabled: [ exampleList selectedItem isNotNil ];
				  action: [ exampleList selectedItem browse ] ];
		  yourself
]

{ #category : 'actions' }
MRStudioPresenter >> exampleChosen: aCompiledMethod [

	configuration := MRChartConfiguration on: aCompiledMethod.
	self buildForm.
	self refresh
]

{ #category : 'accessing' }
MRStudioPresenter >> exampleDataButton [

	^ exampleDataButton
]

{ #category : 'accessing' }
MRStudioPresenter >> exampleList [

	^ exampleList
]

{ #category : 'initialization' }
MRStudioPresenter >> initializeDataPresenters [
	"Create the switch between the example data and the user's data, and the pane where the user writes their data, shown instead of the examples."

	exampleDataButton := self newRadioButton
		                     label: 'Example data';
		                     help: 'Draw the data of the base example chosen below.';
		                     yourself.
	myDataButton := self newRadioButton
		                label: 'My data';
		                help: 'Draw your own data, written as an array of rows. Only bar plots read tables for now.';
		                yourself.
	exampleDataButton associatedRadioButtons: { myDataButton }.
	dataCode := self newCode.
	applyButton := self newButton
		               label: 'Apply';
		               help:
			               'Draw the chart of these rows: a header row naming the columns, then a category and one number per series in each row.';
		               action: [ self applyData ];
		               yourself.
	dataErrorLabel := self newLabel.
	dataPane := self newPresenter.
	dataPane layout: (SpBoxLayout newTopToBottom
		 spacing: 4;
		 add: dataCode;
		 add: applyButton expand: false;
		 add: dataErrorLabel expand: false;
		 yourself).
	dataLayout := SpBoxLayout newTopToBottom
		              add: exampleList;
		              yourself
]

{ #category : 'initialization' }
MRStudioPresenter >> initializePresenters [

	plotterList := self newFilteringList
		               items: self describedPlotters;
		               display: [ :each | each name ];
		               yourself.
	plotterList layout: SpFilteringListPresenter topLayout.
	plotterList filterInputPresenter placeholder: 'Filter the charts'.
	exampleList := self newEasyListView
		               display: [ :each | each selector ];
		               actions: self exampleActions;
		               yourself.
	summaryText := self newText
		               beNotEditable;
		               yourself.
	formPresenter := self newPresenter.
	editors := #(  ).
	chartLabel := self newLabel
		              label: 'Chart';
		              displayBold: [ :each | true ];
		              yourself.
	chartPresenter := self instantiate: SpBlocPresenter.
	codePresenter := self newCode
		                 beNotEditable;
		                 yourself.
	resetButton := self newButton
		               label: 'Reset';
		               help: 'Drop all the changes: back to the base example, or to my data.';
		               action: [ self reset ];
		               yourself.
	copyButton := self newButton
		              label: 'Copy code';
		              help: 'Copy the code building the chart.';
		              action: [ Clipboard clipboardText: configuration code ];
		              yourself.
	self initializeDataPresenters
]

{ #category : 'initialization' }
MRStudioPresenter >> initializeWindow: aWindowPresenter [

	super initializeWindow: aWindowPresenter.
	aWindowPresenter
		title: 'Miroplo studio';
		initialExtent: 1300 @ 760
]

{ #category : 'accessing' }
MRStudioPresenter >> myDataButton [

	^ myDataButton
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
	"Show the examples of aClass; the user's data can be drawn only by plotters that read tables."

	chosenPlotter := aClass.
	exampleDataButton state: true.
	myDataButton enabled: aClass readsTables.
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
	"Draw the chart of my configuration again and show its code. The figure fills the chart pane, so that the whole chart, legend included, is seen whatever the size of the pane."

	| figure |
	chart := configuration newChart.
	figure := MRFigure new.
	figure constraintsDo: [ :constraints |
		constraints horizontal matchParent.
		constraints vertical matchParent ].
	figure chartAtRow: 1 column: 1 put: chart.
	chartPresenter blocElement: figure.
	codePresenter text: configuration code
]

{ #category : 'actions' }
MRStudioPresenter >> reselectChosenPlotter [
	"Select the chosen plotter again after the filter changed the list, which drops its selection, when the plotter is still listed."

	(plotterList listPresenter items includes: chosenPlotter) ifTrue: [ plotterList selectItem: chosenPlotter ]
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

{ #category : 'actions' }
MRStudioPresenter >> showExampleData [
	"Show the examples again, and draw the chosen one with the changes of the user."

	(dataLayout children includes: dataPane) ifFalse: [ ^ self ].
	configuration baseExample: exampleList selectedItem.
	dataErrorLabel label: ''.
	dataLayout replace: dataPane with: exampleList.
	self buildForm.
	self refresh
]

{ #category : 'actions' }
MRStudioPresenter >> showMyData [
	"Show the pane of the user's data instead of the examples, filled the first time with the data of the example, which keeps the chart as it is."

	configuration isTableBased ifFalse: [
		| table |
		table := configuration newPlot table.
		dataCode text: (self sourceOfTable: table).
		configuration table: table ].
	dataLayout replace: exampleList with: dataPane.
	self buildForm.
	self refresh
]

{ #category : 'private' }
MRStudioPresenter >> sourceOfTable: aCollectionOfRows [
	"Answer a literal array of aCollectionOfRows, one row per line."

	^ String streamContents: [ :stream |
		  stream nextPutAll: '#('.
		  aCollectionOfRows do: [ :each |
			  stream
				  cr;
				  tab;
				  nextPutAll: each storeString ].
		  stream
			  cr;
			  nextPut: $) ]
]

{ #category : 'accessing' }
MRStudioPresenter >> summaryText [

	^ summaryText
]
