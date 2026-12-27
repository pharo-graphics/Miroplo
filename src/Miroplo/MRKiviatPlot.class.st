"
I am the plotter of a `MRKiviat`: I hold its rows (`MRKiviatRow`), each a polygon with a corner on each axis, and draw them.

## Examples

```
MRKiviat exampleRestaurants.
MRKiviat exampleCars
```

## Design Rationale

- The work is split as for the other charts: my kiviat owns the coordinate system (its axes, their limits and scales, the rings, the frame) and I own the data drawn in it. A kiviat holds one plotter, me, so that the Studio and the documentation see a kiviat as they see any chart: the kiviat at the chart level, me at the plot level, and my rows as my parts, as the series of a `MRBarPlot`.
- My rows take the colors of their places in the palette of my kiviat, and my alpha (0.25 by default) for their fill, so that the rows below stay visible.

## Usage

1. `MRKiviat>>addRow:` creates me on its first row, and adds me to itself; `MRKiviat>>addKiviatPlot:` adds one built elsewhere.
2. `addRow:` creates a row and answers it, to be configured.
3. At each rebuild my kiviat computes the limits of its axes from my values, then asks me to `place` my rows on them.
"
Class {
	#name : 'MRKiviatPlot',
	#superclass : 'MRPlotter',
	#instVars : [
		'rows'
	],
	#category : 'Miroplo-Kiviat',
	#package : 'Miroplo',
	#tag : 'Kiviat'
}

{ #category : 'examples' }
MRKiviatPlot class >> baseCars [
	"Two cars on five axes, each with its own limits: the price axis runs from expensive at the center to cheap at the edge, with its ticks in thousands, and the production is on a log scale."

	<baseExample>
	| kiviat |
	kiviat := MRKiviat new.
	kiviat
		axisNames: #( 'Speed (km/h)' 'Price' 'Produced' 'Seats' 'Trunk (l)' );
		title: 'Cars'.
	(kiviat axisNamed: 'Speed (km/h)') limits: #( 100 250 ).
	(kiviat axisNamed: 'Price')
		limits: #( 60000 10000 );
		tickFormatter: [ :each | (each / 1000) printString , ' k' ].
	(kiviat axisNamed: 'Produced')
		logScale;
		limits: #( 1 100000 ).
	(kiviat axisNamed: 'Seats') limits: #( 0 10 ).
	(kiviat axisNamed: 'Trunk (l)') limits: #( 0 1000 ).
	#( 'City' 'Family' )
		with: (kiviat addRows: #( #( 140 15000 80000 4 250 ) #( 210 42000 3000 7 800 ) ))
		do: [ :label :row | row label: label ].
	^ kiviat
		  legend;
		  yourself
]

{ #category : 'examples' }
MRKiviatPlot class >> baseChemistry [
	"Five factors and their shares in nine chemicals: spiky rows, most values near 0, on a shaded circular frame as in Roassal."

	<baseExample>
	| kiviat |
	kiviat := MRKiviat new.
	MRKiviat showShadedFactors: MRKiviat factorProfiles first value in: kiviat.
	^ kiviat
		  title: 'Basecase';
		  legend;
		  yourself
]

{ #category : 'examples' }
MRKiviatPlot class >> baseRestaurants [
	"Three restaurants rated from 1 to 5, as outlines with dots, in a circular kiviat."

	<baseExample>
	| kiviat |
	kiviat := MRKiviat new.
	kiviat
		axisNames: #( 'Food Quality' 'Food Variety' 'Service Quality' 'Ambience' 'Affordability' );
		beCircular;
		limits: #( 0 5 ).
	#( 'Restaurant A' 'Restaurant B' 'Restaurant C' )
		with: (kiviat addRows: #( #( 4 4 5 4 3 ) #( 5 5 4 5 2 ) #( 3 4 5 3 5 ) ))
		do: [ :label :row |
			row
				label: label;
				displayedAsOutlines;
				showMarkers ].
	^ kiviat
		  legend;
		  yourself
]

{ #category : 'examples' }
MRKiviatPlot class >> baseShadedRestaurants [
	"The restaurants on a shaded frame, as Roassal draws its kiviats: a pale background color, white rings and spokes, no edge."

	<baseExample>
	| kiviat |
	kiviat := MRKiviat new.
	kiviat
		axisNames: #( 'Food Quality' 'Food Variety' 'Service Quality' 'Ambience' 'Affordability' );
		beCircular;
		limits: #( 0 5 );
		backgroundColor: (Color r: 0.89 g: 0.91 b: 0.96);
		gridColor: Color white;
		hideFrame.
	#( 'Restaurant A' 'Restaurant B' 'Restaurant C' )
		with: (kiviat addRows: #( #( 4 4 5 4 3 ) #( 5 5 4 5 2 ) #( 3 4 5 3 5 ) ))
		do: [ :label :row |
			row
				label: label;
				displayedAsOutlines;
				showMarkers ].
	^ kiviat
		  legend;
		  yourself
]

{ #category : 'examples' }
MRKiviatPlot class >> baseTwoProfiles [
	"Two profiles on six skills, filled, on the same scale from 0 to 10."

	<baseExample>
	| kiviat |
	kiviat := MRKiviat new.
	kiviat
		axisNames: #( 'Speed' 'Strength' 'Stamina' 'Agility' 'Technique' 'Vision' );
		limits: #( 0 10 ).
	(kiviat addRow: #( 8 4 6 9 7 5 )) label: 'Winger'.
	(kiviat addRow: #( 5 9 8 4 6 7 )) label: 'Defender'.
	^ kiviat
		  legend;
		  yourself
]

{ #category : 'instances' }
MRKiviatPlot class >> instanceMaterial [
	"Answer a plot of one row of five values, with a dot on each one; a kiviat numbers its axes when it shows the plot."

	<sampleInstance>
	| plot |
	plot := self new.
	(plot addRow: #( 1 5 2 2 3 )) showMarkers.
	^ plot
]

{ #category : 'description' }
MRKiviatPlot class >> parametersOn: aBuilder [
	"Declare the settings the Studio offers for the plot of kiviats: the alpha of the fill of the rows; each row has its own settings (`MRKiviatRow class>>parametersOn:`)."

	super parametersOn: aBuilder
]

{ #category : 'description' }
MRKiviatPlot class >> partsSelector [
	"Answer the message answering my described parts, my rows."

	^ #rows
]

{ #category : 'adding' }
MRKiviatPlot >> addRow: aCollectionOfNumbers [
	"Draw aCollectionOfNumbers, one per axis of my kiviat, and answer the row (`MRKiviatRow`), to be configured."

	| row |
	self checkValues: aCollectionOfNumbers.
	row := MRKiviatRow new
		       setPlot: self;
		       yourself.
	rows add: row.
	row values: aCollectionOfNumbers.
	^ row
]

{ #category : 'private' }
MRKiviatPlot >> checkValues: aCollectionOfNumbers [
	"Raise an error unless aCollectionOfNumbers has one value per axis of my kiviat."

	chart ifNotNil: [ chart checkValues: aCollectionOfNumbers ]
]

{ #category : 'accessing' }
MRKiviatPlot >> colorCount [
	"Answer one color of the palette per row."

	^ rows size max: 1
]

{ #category : 'computing' }
MRKiviatPlot >> compute [
	"Nothing to compute: the axes of my kiviat place my values (see place)."

	
]

{ #category : 'accessing' }
MRKiviatPlot >> defaultColorAt: anIndex [
	"Answer the color my kiviat gave to my row at anIndex, or the one of that place in its palette for a row added later."

	^ (defaultColors isNotNil and: [ anIndex <= defaultColors size ])
		  ifTrue: [ defaultColors at: anIndex ]
		  ifFalse: [ self paletteColorAt: anIndex ]
]

{ #category : 'accessing' }
MRKiviatPlot >> describedParts [
	"Answer my rows, each with parameters of its own."

	^ rows asArray
]

{ #category : 'initialization' }
MRKiviatPlot >> initialize [

	super initialize.
	rows := OrderedCollection new.
	alpha := 0.25
]

{ #category : 'accessing' }
MRKiviatPlot >> legendEntries [
	"Answer the legend entry of each of my rows that has a label."

	^ (rows select: [ :each | each label isNotNil ]) collect: [ :each | each legendEntry ] as: Array
]

{ #category : 'inspecting' }
MRKiviatPlot >> liveElement [
	"Answer the figure showing me. When I am in no kiviat yet, I am added to the one of a new figure."

	| figure |
	chart ifNotNil: [ ^ chart liveElement ].
	figure := MRFigure rows: 1 columns: 1 chartClass: MRKiviat.
	figure charts first addKiviatPlot: self.
	^ figure
]

{ #category : 'computing' }
MRKiviatPlot >> newPatches [
	"Answer the patches of all my rows, each row a dataset, with my interaction handlers."

	| rowPatches |
	rowPatches := (rows withIndexCollect: [ :each :index | each newPatchesAt: index ])
		              inject: #(  )
		              into: [ :all :each | all , each ].
	rowPatches do: [ :patch | patchHandlers do: [ :each | self addHandler: each to: patch ] ].
	^ rowPatches
]

{ #category : 'computing' }
MRKiviatPlot >> place [
	"Move the patches of my rows to where the axes of my kiviat now show their values."

	rows do: [ :each | each place ]
]

{ #category : 'accessing' }
MRKiviatPlot >> rows [

	^ rows
]
