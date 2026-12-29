"
I am a plotter of a `MRChart`: something drawn from data, such as a histogram (`MRHistogramPlot`), a scatter plot (`MRScatterPlot`), a line plot (`MRLinePlot`), a box plot (`MRBoxPlot`), a bar plot (`MRBarPlot`), a stem plot (`MRStemPlot`), the area between two curves (`MRFillBetweenPlot`), a stack plot (`MRStackPlot`), a step curve (`MRStairsPlot`), a violin plot (`MRViolinPlot`), points with error bars (`MRErrorBarPlot`, a `MRLinePlot`), a hexbin (`MRHexbinPlot`), a heatmap (`MRHeatmapPlot`), a density plot (`MRDensityPlot`) or the rows of a Kiviat chart (`MRKiviatPlot`). I compute what my data show and build patches (`MRPatch`) that my chart places in its plot area; `whenPatch:do:` adds an interaction handler to all my patches.

## Examples

Each subclass has its own examples. Two kinds of plotters in one chart:

```
MRChart examplePlottersInOneChart
```

## Design Rationale

- I only know what my chart needs: my patches (`allPatches`), my legend entries, the values autoscaling must cover besides my patches (`requiredValuesOn:`) and must not go past (`stickyValuesOn:`), the ticks I place myself (`managedTicksOn:`), the axes I put on a log scale (`logAxes`) or turn around (`invertedAxes`), how many colors of its palette I take (`colorCount`), whether the grid is drawn over my patches (`isBelowGrid`, false by default), and whether their colors show numbers (`showsNumbersByColors`), which a color bar can tell. The chart ignores the kind of plot.
- Each change recomputes everything (`refresh`): subclasses define `compute` and `newPatches`, and new patches replace the previous ones. Handlers given to `whenPatch:do:` are kept and given to each new patch.
- Style settings take one value or one per dataset or point (`setting:at:`).
- My Live inspector pane (`TMRLiveInspection`) shows the figure of my chart, or a new figure holding me when I have no chart yet.
- I am abstract and have no `instance…` methods: they would be inherited by every subclass, whose sample instances would then answer plotters of another kind.

## Usage

1. My class creates me (`MRHistogramPlot class>>xValues:`, `MRScatterPlot class>>xValues:yValues:`, `MRLinePlot class>>xValues:yValues:`, `MRStackPlot class>>xValues:layers:`, `MRHexbinPlot class>>xValues:yValues:`…), or a plotting method does (`MRChart>>barXValues:heightValues:`, `MRChart>>barhYValues:widthValues:`, `MRKiviat>>addRow:`), and `MRChart>>addPlotter:` gives me my chart and my colors of the palette (`defaultColors:`).
2. Each setter calls `refresh`, which tells the chart (`MRChart>>plotterChanged:`); it rebuilds its limits, patches, legend and ticks.

- I am mutable: keep me, not my patches, which are replaced at each change.
"
Class {
	#name : 'MRPlotter',
	#superclass : 'Object',
	#traits : 'TMRLiveInspection + TMRDescribed',
	#classTraits : 'TMRLiveInspection classTrait + TMRDescribed classTrait',
	#instVars : [
		'patchHandlers',
		'patches',
		'defaultColors',
		'alpha',
		'label',
		'chart'
	],
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'private - demo' }
MRPlotter class >> arangeFrom: aNumber to: anotherNumber by: aStep [
	"Answer the numbers from aNumber by aStep, below anotherNumber (excluded), as numpy arange, to write gallery examples."

	^ (0 to: (anotherNumber - aNumber / aStep) ceiling - 1) collect: [ :index | aNumber + (index * aStep) ]
]

{ #category : 'composites' }
MRPlotter class >> canBeDisplayedIn: aCompositeClass [
	"Answer whether my instances can stand in the main chart of a composite chart of aCompositeClass (see `MRCompositeChart`). By default they cannot: the plotters showing pairs of values answer what the composite needs."

	^ false
]

{ #category : 'private - constants' }
MRPlotter class >> dashPatterns [
	"Answer the dash pattern of each line style in points for a line one point wide."

	^ Dictionary new
		  at: #solid put: #(  );
		  at: #dashed put: #( 3.7 1.6 );
		  at: #dashdot put: #( 6.4 1.6 1 1.6 );
		  at: #dotted put: #( 1 1.65 );
		  yourself
]

{ #category : 'private - demo' }
MRPlotter class >> demoRandom [
	"Answer the generator of the random demos, seeded as in the gallery of the reference figures."

	^ Random seed: 19680801
]

{ #category : 'studio' }
MRPlotter class >> firstParagraph [
	"Answer the first paragraph of my comment, which says what I am."

	^ (self comment ifNil: [ '' ]) lines ifEmpty: [ '' ] ifNotEmpty: [ :lines | lines first ]
]

{ #category : 'private - constants' }
MRPlotter class >> lineStyleOf: aSymbol [
	"Answer the line style aSymbol, #solid, #dashed, #dashdot, #dotted or #none, checking that it is one."

	aSymbol = #none ifTrue: [ ^ aSymbol ].
	^ self dashPatterns
		  at: aSymbol
		  ifPresent: [ :pattern | aSymbol ]
		  ifAbsent: [ self error: 'Unknown line style: ' , aSymbol printString ]
]

{ #category : 'private - demo' }
MRPlotter class >> linspaceFrom: aNumber to: anotherNumber count: anInteger [
	"Answer anInteger numbers evenly spaced from aNumber to anotherNumber included, as numpy linspace, to write gallery examples."

	anInteger = 1 ifTrue: [ ^ { aNumber } ].
	^ (0 to: anInteger - 1) collect: [ :index | aNumber + (index * (anotherNumber - aNumber) / (anInteger - 1)) ]
]

{ #category : 'private - demo' }
MRPlotter class >> next: aCount from: aRandom [
	"Answer aCount numbers drawn from aRandom, between 0 and 1."

	^ (1 to: aCount) collect: [ :each | aRandom next ]
]

{ #category : 'description' }
MRPlotter class >> parametersOn: aBuilder [
	"Describe the settings of all plotters; my subclasses describe theirs first."

	(aBuilder number: #alpha:)
		default: 1;
		minimum: 0;
		maximum: 1;
		step: 0.1;
		showing: #( 0.4 1 );
		help: 'Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default).'
]

{ #category : 'description' }
MRPlotter class >> partsSelector [
	"Answer the message answering my parts that have parameters of their own, such as the series of a bar plot."

	^ #describedParts
]

{ #category : 'private - constants' }
MRPlotter class >> pixelsPerPoint [
	"Answer how many pixels a typographic point (1/72 inch) takes: figures are drawn at 100 dots per inch."

	^ 100 / 72
]

{ #category : 'testing' }
MRPlotter class >> readsTables [
	"Answer whether I can be built from a table of the user's data (table:), as the studio needs for its data pane."

	^ false
]

{ #category : 'studio' }
MRPlotter class >> summary [
	"Answer the first paragraph of my comment, which says what I am, then the composite charts I can stand in, asking them at the time (see `canBeDisplayedIn:`)."

	| composites |
	composites := MRCompositeChart allSubclasses select: [ :each | self canBeDisplayedIn: each ].
	composites isEmpty ifTrue: [ ^ self firstParagraph ].
	^ String streamContents: [ :stream |
		  stream
			  nextPutAll: self firstParagraph;
			  cr;
			  cr;
			  nextPutAll: 'Also shown in: ';
			  nextPutAll: (', ' join: (composites collect: [ :each | each name ])) ]
]

{ #category : 'description' }
MRPlotter class >> textPositionParameterOn: aBuilder baseExample: aMethod [
	"Describe the position of the texts written next to the points (see MRPointLabel class>>positions), shown on aMethod, a base example whose points have texts."

	| choice |
	choice := aBuilder choice: #textPosition.
	MRPointLabel positions do: [ :each | choice option: each send: #textPosition: ].
	choice
		default: #topCenter;
		baseExample: aMethod;
		help: 'Write the texts of the points above, below or level with them, and left of them, right of them or centered on them.'
]

{ #category : 'private - interaction' }
MRPlotter >> addHandler: anAssociation to: aPatch [

	aPatch addEventHandler: (BlEventHandler
		 on: anAssociation key
		 do: [ :event | anAssociation value cull: event cull: aPatch ])
]

{ #category : 'axes' }
MRPlotter >> allPatches [
	"Answer all my patches, as a flat collection."

	^ patches
]

{ #category : 'accessing' }
MRPlotter >> alpha [
	"Answer the opacity of my patches, from 0 to 1."

	^ alpha ifNil: [ 1 ]
]

{ #category : 'accessing - style' }
MRPlotter >> alpha: aNumber [
	"Set the opacity of my patches, between 0 (transparent) and 1 (opaque)."

	alpha := aNumber.
	self refresh
]

{ #category : 'accessing' }
MRPlotter >> annotations [
	"Answer the elements I show over my patches, such as the labels of bars, placed by the plot area after them."

	^ #(  )
]

{ #category : 'axes' }
MRPlotter >> aspectRatio [
	"Answer the ratio of the width to the height that my chart must give its plot area, or nil to let it fill the room."

	^ nil
]

{ #category : 'accessing' }
MRPlotter >> chart [

	^ chart
]

{ #category : 'accessing' }
MRPlotter >> chart: aChart [

	chart := aChart
]

{ #category : 'private - checking' }
MRPlotter >> checkMarker: aMarker [
	"Raise an error unless aMarker is an MRMarker."

	(aMarker isKindOf: MRMarker) ifFalse: [ self error: 'A marker must be an MRMarker, such as MRMarker circle' ]
]

{ #category : 'axes' }
MRPlotter >> colorCount [
	"Answer how many colors of the palette of my chart I take."

	^ 1
]

{ #category : 'private - style' }
MRPlotter >> colorOf: aColor [
	"Answer aColor made transparent by my alpha. A transparent color stays so: it draws nothing."

	^ (alpha isNil or: [ aColor isTransparent ])
		  ifTrue: [ aColor ]
		  ifFalse: [ aColor alpha: alpha ]
]

{ #category : 'composites' }
MRPlotter >> colorOfPoints [
	"Answer the color standing for my data, for the marginal plots of a composite chart: the first color my chart gave me, or the first of my palette."

	^ (defaultColors isNil or: [ defaultColors isEmpty ])
		  ifTrue: [ self paletteColorAt: 1 ]
		  ifFalse: [ defaultColors first ]
]

{ #category : 'private - computing' }
MRPlotter >> compute [
	"Compute what my patches show from my data and settings."

	self subclassResponsibility
]

{ #category : 'axes' }
MRPlotter >> defaultColors: aCollectionOfColors [
	"Set the colors my chart gives me from its palette, one per color I need (colorCount)."

	defaultColors := aCollectionOfColors.
	self refresh
]

{ #category : 'description' }
MRPlotter >> describedParts [
	"Answer my parts that have parameters of their own; I have none."

	^ #(  )
]

{ #category : 'testing' }
MRPlotter >> fillsPlotArea [
	"Answer whether my patches cover my whole plot area, leaving no room for a legend inside it: the automatic legend location then puts it beside."

	^ false
]

{ #category : 'initialization' }
MRPlotter >> initialize [

	super initialize.
	patchHandlers := OrderedCollection new.
	patches := #(  ).
	defaultColors := MRPalette default colors
]

{ #category : 'axes' }
MRPlotter >> invertedAxes [
	"Answer the axes (#x, #y) I turn around: their values go down to the left or to the top, unless the limits of my chart are given."

	^ #(  )
]

{ #category : 'testing' }
MRPlotter >> isBelowGrid [
	"Answer whether the grid of my chart is drawn over my patches. By default it is not: the grid stays behind the plot."

	^ false
]

{ #category : 'testing' }
MRPlotter >> isChart [
	"Answer false: I am a plotter, drawn inside a chart."

	^ false
]

{ #category : 'private - style' }
MRPlotter >> isMany: aValue [
	"Answer whether aValue gives one value per dataset, point or item rather than one for all: a collection other than a string."

	^ aValue isCollection and: [ aValue isString not ]
]

{ #category : 'accessing - style' }
MRPlotter >> label: aStringOrCollection [
	"Set the label shown in the legend: one string, or one per dataset for a histogram of several datasets."

	label := aStringOrCollection.
	self refresh
]

{ #category : 'private - annotations' }
MRPlotter >> labelsAt: someDataPoints texts: someTexts position: aPosition [
	"Answer a label per text, each written at aPosition around the data point with its index, for plotters writing a text next to each of their points (Plotly's text and textposition); none without texts."

	someTexts ifEmpty: [ ^ #(  ) ].
	^ someTexts
		  with: someDataPoints
		  collect: [ :eachText :eachPoint | MRPointLabel text: eachText at: eachPoint position: aPosition ]
]

{ #category : 'axes' }
MRPlotter >> legendEntries [
	"Answer my legend entries: associations from a label to a swatch element."

	^ #(  )
]

{ #category : 'inspector extensions' }
MRPlotter >> liveElement [
	"Answer the figure showing me. When I have no chart yet, I am added to the chart of a new figure."

	| figure |
	chart ifNotNil: [ ^ chart liveElement ].
	figure := MRFigure new.
	figure charts first addPlotter: self.
	^ figure
]

{ #category : 'axes' }
MRPlotter >> logAxes [
	"Answer the axes (#x, #y) I put on a log scale."

	^ #(  )
]

{ #category : 'axes' }
MRPlotter >> managedTicksOn: anAxis [
	"Answer the ticks I place on anAxis, as location -> label associations, or nil to let my chart choose them."

	^ nil
]

{ #category : 'private - computing' }
MRPlotter >> newPatches [
	"Answer new patches showing my last computation."

	^ self subclassResponsibility
]

{ #category : 'options' }
MRPlotter >> opaque [
	"Draw my patches opaque, without changing the transparency of their colors, the default."

	alpha := nil.
	self refresh
]

{ #category : 'private - style' }
MRPlotter >> paintOf: aColorOrNil [
	"Answer aColorOrNil with my alpha, transparent for nil."

	^ aColorOrNil ifNil: [ Color transparent ] ifNotNil: [ self colorOf: aColorOrNil ]
]

{ #category : 'axes' }
MRPlotter >> palette [
	"Answer the palette of my chart, or the default one while I am in no chart."

	^ chart ifNil: [ MRPalette default ] ifNotNil: [ chart palette ]
]

{ #category : 'private - style' }
MRPlotter >> paletteColorAt: anIndex [

	^ self palette colorAt: anIndex
]

{ #category : 'accessing' }
MRPlotter >> patches [
	"Answer the patches I currently draw."

	^ patches
]

{ #category : 'private - computing' }
MRPlotter >> refresh [
	"Recompute my data and my patches, and let my chart show them."

	self compute.
	patches := self newPatches.
	chart ifNotNil: [ chart plotterChanged: self ]
]

{ #category : 'axes' }
MRPlotter >> requiredValuesOn: anAxis [
	"Answer values on anAxis (#x or #y) that autoscaling must cover besides my patches."

	^ #(  )
]

{ #category : 'private - style' }
MRPlotter >> setting: aValueOrCollection at: anIndex [
	"Answer a style setting for one dataset or point: the setting itself, or its element at anIndex when it is a collection (one per dataset or point)."

	^ (self isMany: aValueOrCollection)
		  ifTrue: [ aValueOrCollection at: anIndex ]
		  ifFalse: [ aValueOrCollection ]
]

{ #category : 'axes' }
MRPlotter >> showsNumbersByColors [
	"Answer whether the colors of my patches show numbers, on the `MRColorScale` answered by colorScale: I can then have a color bar."

	^ false
]

{ #category : 'axes' }
MRPlotter >> stickyValuesOn: anAxis [
	"Answer the values autoscaling margins must not go past on anAxis (#x or #y)."

	^ #(  )
]

{ #category : 'private - style' }
MRPlotter >> strokeColor: aColor width: aNumberOfPoints style: aLineStyle [
	"Answer the stroke of a line of aColor, aNumberOfPoints wide, in aLineStyle (#solid, #dashed, #dashdot or #dotted): the dashes scale with the width, solid lines have projecting caps and dashed ones butt caps."

	| width builder |
	width := aNumberOfPoints * self class pixelsPerPoint.
	builder := BlBorder builder
		           paint: aColor;
		           width: width;
		           joinRound;
		           yourself.
	aLineStyle = #solid
		ifTrue: [ builder capSquare ]
		ifFalse: [
			builder
				capButt;
				dashArray: ((self class dashPatterns at: aLineStyle) collect: [ :each | each * width ]) ].
	^ builder build
]

{ #category : 'interaction' }
MRPlotter >> whenPatch: anEventClass do: aBlock [
	"Evaluate aBlock with the event and the patch each time one of my patches receives an event of anEventClass. The handler is kept when my patches are rebuilt."

	patchHandlers add: anEventClass -> aBlock.
	self allPatches do: [ :each | self addHandler: anEventClass -> aBlock to: each ]
]
