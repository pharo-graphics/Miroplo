"
I am several charts with linked axes standing as one chart: one title, one cell of a figure, one entry in the Studio. My subclasses arrange the charts and link their limits; `MRJointPlot` is one.

## Examples

```
MRJointPlot exampleVariations
```

## Design Rationale

- I am between a chart and a figure (see the comment of `MRChart`). A chart has one coordinate system; I hold several charts whose axes are linked by `MRChart>>shareXOf:` and `shareYOf:` (their limits are `MRSharedLimits`) and whose plot areas line up by `MRChart>>margins:`. A figure lays charts out and exports them; I am laid out in one of its cells.
- I am not a subclass of `MRChart`, which has exactly one transform and one pair of axes, nor of `MRFigure`, so that a figure can hold me beside other charts. I answer the messages figures and the Studio send to a chart: `isChart`, `plotters` (those of my main chart, which the Studio edits), `palette:`, `title:`, `xLabel:`, `yLabel:`, `legend`.
- Which plotters can stand in my main chart is asked to them: `hostedPlotterClasses` sends `MRPlotter class>>canBeDisplayedIn:` to every plotter class, which answers by what it shows (`showsPairsOfValues` for points (x, y)). The Studio shows the answer in the summary of the composite and of the plotter.

## Usage

1. My subclasses create me around a chart (`MRJointPlot class>>around:`); I am placed in a figure (`MRFigure>>chartAtRow:column:put:`) or shown alone (`show:`, `saveAsPNG:extent:`).
2. The Studio lists my subclasses with their base examples, edits the plot of my main chart and my own parameters.
"
Class {
	#name : 'MRCompositeChart',
	#superclass : 'BlElement',
	#traits : 'TMRDescribed',
	#classTraits : 'TMRDescribed classTrait',
	#instVars : [
		'charts',
		'titleElement',
		'body'
	],
	#category : 'Miroplo-Composite',
	#package : 'Miroplo',
	#tag : 'Composite'
}

{ #category : 'studio' }
MRCompositeChart class >> baseExamples [
	"Answer my class-side methods marked <baseExample>, sorted by selector: the Studio and the documentation start from them."

	^ (self class methods select: [ :each | each hasPragmaNamed: #baseExample ]) asSortedCollection: [ :a :b |
		  a selector <= b selector ]
]

{ #category : 'studio' }
MRCompositeChart class >> editsMainPlot [
	"Answer whether the Studio edits the plot of my main chart beside my own settings: true when my main chart stands for me, as in a joint plot."

	^ true
]

{ #category : 'composites' }
MRCompositeChart class >> hostedPlotterClasses [
	"Answer the plotter classes that can stand in my main chart, asking each of them."

	^ (MRPlotter allSubclasses select: [ :each | each canBeDisplayedIn: self ]) asSortedCollection: [ :a :b | a name <= b name ]
]

{ #category : 'description' }
MRCompositeChart class >> parametersOn: aBuilder [
	"Describe the settings of all composite charts; my subclasses describe theirs first."

	(aBuilder string: #title:)
		default: '';
		showing: #( 'Penguins' );
		help: 'Set the title shown above all the charts.'
]

{ #category : 'studio' }
MRCompositeChart class >> readsTables [
	"Answer false: I am built around a chart, not from a table."

	^ false
]

{ #category : 'composites' }
MRCompositeChart class >> showsPairsOfValues [
	"Answer whether my main chart shows points (x, y), so that the plotters doing so can stand in it (see `MRPlotter class>>canBeDisplayedIn:`)."

	^ false
]

{ #category : 'studio' }
MRCompositeChart class >> summary [
	"Answer the first paragraph of my comment, then the plotters that can stand in my main chart, asking each of them (see `hostedPlotterClasses`)."

	| first hosted |
	first := (self comment ifNil: [ '' ]) lines ifEmpty: [ '' ] ifNotEmpty: [ :lines | lines first ].
	hosted := self hostedPlotterClasses.
	hosted isEmpty ifTrue: [ ^ first ].
	^ String streamContents: [ :stream |
		  stream
			  nextPutAll: first;
			  cr;
			  cr;
			  nextPutAll: 'Main chart: ';
			  nextPutAll: (', ' join: (hosted collect: [ :each | each name ])) ]
]

{ #category : 'accessing' }
MRCompositeChart >> charts [
	"Answer my charts."

	^ charts
]

{ #category : 'displaying' }
MRCompositeChart >> figure [
	"Answer a figure of one cell holding me."

	| figure |
	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: self.
	^ figure
]

{ #category : 'initialization' }
MRCompositeChart >> initialize [

	super initialize.
	charts := #(  ).
	titleElement := MRText new.
	titleElement constraintsDo: [ :c | c linear horizontal alignCenter ].
	body := BlElement new.
	body constraintsDo: [ :c |
		c horizontal matchParent.
		c vertical matchParent ].
	self
		layout: BlLinearLayout vertical;
		background: Color white;
		constraintsDo: [ :c |
			c horizontal matchParent.
			c vertical matchParent ];
		addChildren: { titleElement. body }
]

{ #category : 'testing' }
MRCompositeChart >> isChart [
	"Answer true: I stand where a chart does, in a figure cell or in the Studio."

	^ true
]

{ #category : 'configuring' }
MRCompositeChart >> legend [
	"Show the legend of my main chart."

	self mainChart legend
]

{ #category : 'accessing' }
MRCompositeChart >> mainChart [
	"Answer the chart standing for me: the one whose plotters the Studio edits."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
MRCompositeChart >> palette [
	"Answer the palette of my main chart."

	^ self mainChart palette
]

{ #category : 'accessing' }
MRCompositeChart >> palette: anEnumeratedPalette [
	"Give anEnumeratedPalette to all my charts."

	charts do: [ :each | each palette: anEnumeratedPalette ]
]

{ #category : 'accessing' }
MRCompositeChart >> plotters [
	"Answer the plotters of my main chart: a figure and the Studio take me for a chart."

	^ self mainChart plotters
]

{ #category : 'displaying' }
MRCompositeChart >> saveAsPNG: aFileReference extent: aPoint [
	"Save me alone, aPoint pixels large, as a PNG in aFileReference. Answer the file."

	^ (self figure
		   extent: aPoint;
		   yourself) saveAsPNG: aFileReference dpi: 100
]

{ #category : 'displaying' }
MRCompositeChart >> show: aTitle [
	"Open a window showing me alone. Answer its space."

	^ self figure show: aTitle
]

{ #category : 'accessing' }
MRCompositeChart >> title [
	"Answer the title shown above all my charts."

	^ titleElement text asString
]

{ #category : 'accessing' }
MRCompositeChart >> title: aString [
	"Set the title shown above all my charts."

	titleElement text: (aString asRopedText fontSize: 14)
]

{ #category : 'accessing' }
MRCompositeChart >> xLabel: aString [
	"Set the title of the x axis of my main chart."

	self mainChart xLabel: aString
]

{ #category : 'accessing' }
MRCompositeChart >> yLabel: aString [
	"Set the title of the y axis of my main chart."

	self mainChart yLabel: aString
]
