"
I am a Kiviat chart (also called radar chart): one axis per variable around a center, and a polygon per row of values (`MRKiviatRow`, held by my plotter `MRKiviatPlot`), with a corner on each axis. `axisNames:` names the axes and `addRow:` adds a row. Each axis (`MRKiviatAxis`) can have its own scale.

## Examples

```
MRKiviat exampleRadarChart.
MRKiviat exampleMaterials.
MRKiviat exampleRestaurants.
MRKiviat exampleCars
```

## Design Rationale

- I am a chart, not a plotter, because my axes are a coordinate system: one radial axis per variable, each with its own limits, scale and tick format, mapped to fractions of the radius. My rows are the data drawn in it, held by my only plotter, a `MRKiviatPlot`, with each row (`MRKiviatRow`) as one of its parts. This is the split of `MRChart` between the chart and its plotters: the Studio shows my settings (frame shape, rings, background) at the chart level, the plot below, and each row as one of its parts.

- I am a polar chart (`MRAbstractPolarChart`) whose radii are fractions, from 0 at the center to 1 at the edge: each axis turns its values into fractions with its own limits and scale, so the axes can show different units.
- The limits of an axis are its own (`MRKiviatAxis>>limits:`), else mine (`limits:`), else computed from the values: the ones of all the axes without limits of their own (`shareScale:` true, the default), or the ones of that axis only. Sharing is the default because rows are compared most often on one scale. Computed limits start at 0, or below the lowest value when it is negative, and put nice values on the rings.
- The values are labeled on the first axis only when all the axes show the same ones, else on each axis.
- The first axis is at the top and the next ones turn counterclockwise; `startAngle:` and `counterClock:` change it.
- My frame and my rings are polygons with a corner on each axis, or circles after `beCircular`. Less than three axes make no polygon: I am circular then.
- Axes are numbered when rows are added without `axisNames:`.

## Usage

1. `MRFigure>>rows:columns:chartClass:` creates me; I can also be shown alone.
2. `axisNames:` creates my axes. `axisNamed:` and `axisAt:` answer one of them, to give it limits, a scale or a formatter.
3. `addRow:` and `addRows:` answer the rows they create, to give them a label, a color or markers. `legend` shows the labels.
4. When a row, an axis or a setting changes, I `rebuild`: the limits of the axes are computed, and the rows place their patches on them (`MRKiviatPlot>>place`).

## Implementation Notes

- The corners of my polygonal frame are computed when my plot area is placed (`plotBounds:`).
- My plot area does not clip its children: the outlines and the markers on the edge are drawn entirely, and so are the values out of the limits of their axis.

## Invariants and Assumptions

- Each row has one value per axis: an error is raised otherwise.
"
Class {
	#name : 'MRKiviat',
	#superclass : 'MRAbstractPolarChart',
	#instVars : [
		'axes',
		'limits',
		'shareScale',
		'ringCount',
		'polygonal',
		'kiviatPlot'
	],
	#category : 'Miroplo-Kiviat',
	#package : 'Miroplo',
	#tag : 'Kiviat'
}

{ #category : 'examples' }
MRKiviat class >> exampleCars [
	"Show a kiviat whose axes have different scales, one of them inverted and one logarithmic."

	<example>
	| figure |
	figure := MRFigure rows: 1 columns: 1 chartClass: self.
	self showCarsIn: figure charts first.
	^ figure show: 'A scale for each axis'
]

{ #category : 'examples' }
MRKiviat class >> exampleMaterials [
	"Show a kiviat of one row, whose axes share their scale."

	<example>
	| figure |
	figure := MRFigure rows: 1 columns: 1 chartClass: self.
	self showMaterialsIn: figure charts first.
	^ figure show: 'Kiviat of one row'
]

{ #category : 'examples' }
MRKiviat class >> exampleRadarChart [
	"Reproduce the gallery 'Radar chart (aka spider or star chart)' (see `MRFigure class>>instanceRadarChart`)."

	<example>
	^ MRFigure instanceRadarChart show: 'radar_chart'
]

{ #category : 'examples' }
MRKiviat class >> exampleRestaurants [
	"Show a circular kiviat of three rows with a dot on each value and a legend."

	<example>
	| figure |
	figure := MRFigure rows: 1 columns: 1 chartClass: self.
	self showRestaurantsIn: figure charts first.
	^ figure show: 'Circular kiviat'
]

{ #category : 'examples' }
MRKiviat class >> exampleShadedChemistry [
	"Show the four chemistry scenarios as circular kiviats on a shaded frame, as Roassal does (compare with exampleRadarChart)."

	<example>
	^ self instanceShadedChemistry show: 'Chemistry'
]

{ #category : 'private - demo' }
MRKiviat class >> factorProfiles [
	"Answer the shares of the factors (the rows) in nine chemicals, for four scenarios."

	^ {
		  ('Basecase' -> #( #( 0.88 0.01 0.03 0.03 0.0 0.06 0.01 0.0 0.0 ) #( 0.07 0.95 0.04 0.05 0.0 0.02 0.01 0.0 0.0 )
		      #( 0.01 0.02 0.85 0.19 0.05 0.1 0.0 0.0 0.0 ) #( 0.02 0.01 0.07 0.01 0.21 0.12 0.98 0.0 0.0 )
		      #( 0.01 0.01 0.02 0.71 0.74 0.7 0.0 0.0 0.0 ) )).
		  ('With CO' -> #( #( 0.88 0.02 0.02 0.02 0.0 0.05 0.0 0.05 0.0 ) #( 0.08 0.94 0.04 0.02 0.0 0.01 0.12 0.04 0.0 )
		      #( 0.01 0.01 0.79 0.1 0.0 0.05 0.0 0.31 0.0 ) #( 0.0 0.02 0.03 0.38 0.31 0.31 0.0 0.59 0.0 )
		      #( 0.02 0.02 0.11 0.47 0.69 0.58 0.88 0.0 0.0 ) )).
		  ('With O3' -> #( #( 0.89 0.01 0.07 0.0 0.0 0.05 0.0 0.0 0.03 ) #( 0.07 0.95 0.05 0.04 0.0 0.02 0.12 0.0 0.0 )
		      #( 0.01 0.02 0.86 0.27 0.16 0.19 0.0 0.0 0.0 ) #( 0.01 0.03 0.0 0.32 0.29 0.27 0.0 0.0 0.95 )
		      #( 0.02 0.0 0.03 0.37 0.56 0.47 0.87 0.0 0.0 ) )).
		  ('CO & O3' -> #( #( 0.87 0.01 0.08 0.0 0.0 0.04 0.0 0.0 0.01 ) #( 0.09 0.95 0.02 0.03 0.0 0.01 0.13 0.06 0.0 )
		      #( 0.01 0.02 0.71 0.24 0.13 0.16 0.0 0.5 0.0 ) #( 0.01 0.03 0.0 0.28 0.24 0.23 0.0 0.44 0.88 )
		      #( 0.02 0.0 0.18 0.45 0.64 0.55 0.86 0.0 0.16 ) )) }
]

{ #category : 'instances' }
MRKiviat class >> instanceCars [
	"Answer a kiviat whose axes have different scales: an inverted one for the price, where less is better, and a logarithmic one for the number of cars produced."

	<sampleInstance>
	| kiviat |
	kiviat := self new
		          extent: 600 @ 500;
		          yourself.
	self showCarsIn: kiviat.
	^ kiviat
]

{ #category : 'instances' }
MRKiviat class >> instanceMaterials [
	"Answer a kiviat of one row, whose five axes share their scale."

	<sampleInstance>
	| kiviat |
	kiviat := self new
		          extent: 500 @ 400;
		          yourself.
	self showMaterialsIn: kiviat.
	^ kiviat
]

{ #category : 'instances' }
MRKiviat class >> instanceRestaurants [
	"Answer a circular kiviat of three rows with a dot on each value and a legend."

	<sampleInstance>
	| kiviat |
	kiviat := self new
		          extent: 500 @ 400;
		          yourself.
	self showRestaurantsIn: kiviat.
	^ kiviat
]

{ #category : 'instances' }
MRKiviat class >> instanceShadedChemistry [
	"Answer a figure of the shares of five factors in nine chemicals for four scenarios, in the style of Roassal's chemistry kiviats."

	<sampleInstance>
	| figure |
	figure := MRFigure rows: 2 columns: 2 chartClass: self.
	figure extent: 1100 @ 900.
	figure charts with: self factorProfiles do: [ :chart :profile |
		self showShadedFactors: profile value in: chart.
		chart title: profile key ].
	figure charts first legend.
	^ figure
]

{ #category : 'description' }
MRKiviat class >> parametersOn: aBuilder [
	"Declare the settings the Studio offers for kiviats. Not those of charts: a kiviat has no x and y axes."

	(aBuilder string: #title:)
		default: '';
		showing: #( 'Cars' );
		help: 'Write a title above the kiviat.'.
	(aBuilder boolean: #legend)
		option: true send: #legend;
		default: false;
		help: 'Show a legend with the label of each row that has one.'.
	(aBuilder choice: #shape)
		option: #polygonal send: #bePolygonal;
		option: #circular send: #beCircular;
		default: #polygonal;
		help: 'Draw the frame and the rings as polygons with a corner on each axis, or as circles.'.
	(aBuilder number: #ringCount:)
		default: 5;
		minimum: 1;
		maximum: 10;
		step: 1;
		showing: #( 2 8 );
		help: 'Set the number of rings, equal steps from the center to the edge.'.
	(aBuilder color: #backgroundColor:)
		default: Color white;
		showing: { (Color r: 0.92 g: 0.92 b: 0.95) };
		help: 'Fill the plot area with this color.'.
	(aBuilder color: #gridColor:)
		showing: { Color white };
		help: 'Draw the grid lines in this color instead of their grey.'.
	(aBuilder choice: #frame)
		option: #shown send: #showFrame;
		option: #hidden send: #hideFrame;
		default: #shown;
		help: 'Draw a black edge around the plot area, or none.'.
]

{ #category : 'private - demo' }
MRKiviat class >> showCarsIn: aKiviat [

	aKiviat
		axisNames: #( 'Speed (km/h)' 'Price' 'Produced' 'Seats' 'Trunk (l)' );
		title: 'Cars'.
	(aKiviat axisNamed: 'Speed (km/h)') limits: #( 100 250 ).
	(aKiviat axisNamed: 'Price')
		limits: #( 60000 10000 );
		tickFormatter: [ :each | (each / 1000) printString , ' k' ].
	(aKiviat axisNamed: 'Produced')
		logScale;
		limits: #( 1 100000 ).
	(aKiviat axisNamed: 'Seats') limits: #( 0 10 ).
	(aKiviat axisNamed: 'Trunk (l)') limits: #( 0 1000 ).
	#( 'City' 'Family' )
		with: (aKiviat addRows: #( #( 140 15000 80000 4 250 ) #( 210 42000 3000 7 800 ) ))
		do: [ :label :row | row label: label ].
	aKiviat legend
]

{ #category : 'private - demo' }
MRKiviat class >> showFactors: aCollectionOfRows in: aKiviat [
	"Show the shares of the factors in nine chemicals in aKiviat."

	aKiviat
		axisNames: #( 'Sulfate' 'Nitrate' 'EC' 'OC1' 'OC2' 'OC3' 'OP' 'CO' 'O3' );
		limits: #( 0 1 ).
	aCollectionOfRows withIndexDo: [ :each :index | (aKiviat addRow: each) label: 'Factor ' , index printString ]
]

{ #category : 'private - demo' }
MRKiviat class >> showMaterialsIn: aKiviat [

	aKiviat
		axisNames: #( 'processing cost' 'mechanical properties' 'chemical stability' 'thermal stability' 'device integration' );
		title: 'Material'.
	aKiviat addRow: #( 1 5 2 2 3 )
]

{ #category : 'private - demo' }
MRKiviat class >> showRestaurantsIn: aKiviat [

	aKiviat
		axisNames: #( 'Food Quality' 'Food Variety' 'Service Quality' 'Ambience' 'Affordability' );
		beCircular;
		title: 'Restaurants'.
	#( 'Restaurant A' 'Restaurant B' 'Restaurant C' )
		with: (aKiviat addRows: #( #( 4 4 5 4 3 ) #( 5 5 4 5 2 ) #( 3 4 5 3 5 ) ))
		do: [ :label :row |
			row
				label: label;
				displayedAsOutlines;
				showMarkers ].
	aKiviat legend
]

{ #category : 'private - demo' }
MRKiviat class >> showShadedFactors: aCollectionOfRows in: aKiviat [
	"Show the shares of the factors in nine chemicals in aKiviat, drawn as Roassal draws its kiviats: circular, on a pale background with white rings and no edge."

	self showFactors: aCollectionOfRows in: aKiviat.
	aKiviat
		beCircular;
		backgroundColor: (Color r: 0.89 g: 0.91 b: 0.96);
		gridColor: Color white;
		hideFrame
]

{ #category : 'adding' }
MRKiviat >> addKiviatPlot: aKiviatPlot [
	"Show the rows of aKiviatPlot, my only plotter. Without axis names, the axes are numbered. Answer aKiviatPlot."

	kiviatPlot := aKiviatPlot.
	(axes isEmpty and: [ aKiviatPlot rows isNotEmpty ]) ifTrue: [
		axes := self newAxesNamed: ((1 to: aKiviatPlot rows first values size) collect: [ :each | each printString ]) ].
	aKiviatPlot rows do: [ :each | self checkValues: each values ].
	^ self addPlotter: aKiviatPlot
]

{ #category : 'adding' }
MRKiviat >> addRow: aCollectionOfNumbers [
	"Draw aCollectionOfNumbers, one per axis, and answer the row, to be configured with label:, color:, displayedAsOutlines, showMarkers, ... (see `MRKiviatRow`). Without axis names, the axes are numbered."

	axes ifEmpty: [ axes := self newAxesNamed: ((1 to: aCollectionOfNumbers size) collect: [ :each | each printString ]) ].
	^ self kiviatPlot addRow: aCollectionOfNumbers
]

{ #category : 'plotting' }
MRKiviat >> addRows: aCollectionOfCollections [
	"Draw a row for each element of aCollectionOfCollections and answer the rows (see `addRow:`)."

	^ aCollectionOfCollections collect: [ :each | self addRow: each ]
]

{ #category : 'geometry' }
MRKiviat >> angleAt: anIndex [
	"Answer the angle of the axis at anIndex, in radians from my start angle."

	^ Float twoPi * (anIndex - 1) / axes size
]

{ #category : 'geometry' }
MRKiviat >> angles [

	^ (1 to: axes size) collect: [ :each | self angleAt: each ]
]

{ #category : 'private - building' }
MRKiviat >> autoScale: anAxis [
	"The radii are fractions: my axes have their own scales."

	^ anAxis = #x
		  ifTrue: [ super autoScale: anAxis ]
		  ifFalse: [ #( 0 1 ) ]
]

{ #category : 'accessing' }
MRKiviat >> axes [
	"Answer my `MRKiviatAxis`, from the top in the direction of the angles."

	^ axes
]

{ #category : 'accessing' }
MRKiviat >> axisAt: anIndex [

	^ axes at: anIndex
]

{ #category : 'accessing' }
MRKiviat >> axisNamed: aString [
	"Answer my axis named aString, to be configured with limits:, scale: and tickFormatter:."

	^ axes detect: [ :each | each name = aString ]
]

{ #category : 'accessing' }
MRKiviat >> axisNames [

	^ axes collect: [ :each | each name ]
]

{ #category : 'accessing' }
MRKiviat >> axisNames: aCollectionOfStrings [
	"Replace my axes by new ones named by aCollectionOfStrings, one per value of my rows."

	self rows do: [ :each | self check: each values size for: aCollectionOfStrings size ].
	axes := self newAxesNamed: aCollectionOfStrings.
	self rebuild
]

{ #category : 'configuring' }
MRKiviat >> beCircular [
	"Draw my frame and my rings as circles."

	polygonal := false.
	self rebuild
]

{ #category : 'configuring' }
MRKiviat >> bePolygonal [
	"Draw my frame and my rings as polygons with a corner on each axis (the default)."

	polygonal := true.
	self rebuild
]

{ #category : 'private - building' }
MRKiviat >> check: aValueCount for: anAxisCount [

	aValueCount = anAxisCount ifFalse: [
		self error: ('A row has {1} values for {2} axes' format: {
			 aValueCount.
			 anAxisCount }) ]
]

{ #category : 'private - building' }
MRKiviat >> checkValues: aCollectionOfNumbers [
	"Raise an error unless aCollectionOfNumbers has one value per axis."

	self check: aCollectionOfNumbers size for: axes size
]

{ #category : 'geometry' }
MRKiviat >> hasOneScale [
	"Answer whether all my axes show the same values at the same places."

	^ axes allSatisfy: [ :each | each hasScaleOf: axes first ]
]

{ #category : 'initialization' }
MRKiviat >> initialize [

	super initialize.
	plotArea clipChildren: false.
	self startAngle: 90
]

{ #category : 'initialization' }
MRKiviat >> initializeSettings [

	super initializeSettings.
	showGrid := true.
	axes := #(  ).
	shareScale := true.
	ringCount := 5.
	polygonal := true
]

{ #category : 'accessing' }
MRKiviat >> isPolygonal [
	"Answer whether my frame and my rings are polygons: it takes at least three axes."

	^ polygonal and: [ axes size > 2 ]
]

{ #category : 'accessing' }
MRKiviat >> kiviatPlot [
	"Answer the plotter holding my rows, created and added on first use."

	^ kiviatPlot ifNil: [ self addKiviatPlot: MRKiviatPlot new ]
]

{ #category : 'private - building' }
MRKiviat >> labelTicksOf: anAxis at: anIndex [
	"Answer the ticks labeling the values of anAxis, the axis at anIndex, at each ring."

	| fractions |
	fractions := self ringFractions.
	^ fractions
		  with: (anAxis labelsAt: fractions)
		  collect: [ :fraction :text | MRKiviatTick angle: (self angleAt: anIndex) location: fraction text: text ]
]

{ #category : 'accessing' }
MRKiviat >> limits [

	^ limits
]

{ #category : 'accessing' }
MRKiviat >> limits: aCollectionOrNil [
	"Set the values at the center and at the edge (first and last of aCollectionOrNil) of all the axes that have no limits of their own (`MRKiviatAxis>>limits:`). Nil computes them from the values."

	limits := aCollectionOrNil.
	self rebuild
]

{ #category : 'private - building' }
MRKiviat >> limitsOf: anAxis at: anIndex [
	"Answer the limits of anAxis, the axis at anIndex: its own, or mine, or the ones covering the values it shares or its own values."

	(anAxis canShow: anAxis limits) ifTrue: [ ^ anAxis limits ].
	(anAxis canShow: limits) ifTrue: [ ^ limits ].
	^ anAxis
		  limitsCovering: (shareScale
			   ifTrue: [ self valuesSharedWith: anAxis ]
			   ifFalse: [ self valuesAt: anIndex ])
		  count: ringCount
]

{ #category : 'private - building' }
MRKiviat >> newAxesNamed: aCollectionOfStrings [

	^ aCollectionOfStrings collect: [ :each | MRKiviatAxis name: each in: self ] as: Array
]

{ #category : 'private - building' }
MRKiviat >> newGridLines [
	"Answer a line for each axis, and a ring for each step but the last one, which my frame draws."

	showGrid ifFalse: [ ^ #(  ) ].
	^ (self angles collect: [ :each | MRPolarGridLine axis: #x location: each ] as: Array)
	  , (self ringFractions allButLast collect: [ :each | self newRingAt: each ])
]

{ #category : 'private - building' }
MRKiviat >> newRingAt: aFraction [

	^ self isPolygonal
		  ifTrue: [ MRKiviatRing location: aFraction angles: self angles ]
		  ifFalse: [ MRPolarGridLine axis: #y location: aFraction ]
]

{ #category : 'private - building' }
MRKiviat >> newTicksOn: anAxis [
	"Label the axes with their names around me. Label the values on the first axis, or on each one when they have different scales."

	| labeled |
	anAxis = #x ifTrue: [
		^ axes withIndexCollect: [ :each :index | self newTickOn: #x location: (self angleAt: index) text: each name asString ] ].
	labeled := self hasOneScale
		           ifTrue: [ axes size min: 1 ]
		           ifFalse: [ axes size ].
	^ (1 to: labeled) flatCollect: [ :index | self labelTicksOf: (self axisAt: index) at: index ] as: Array
]

{ #category : 'accessing' }
MRKiviat >> plotBounds: aRectangle [
	"Give my polygonal frame a corner at the edge of each axis."

	super plotBounds: aRectangle.
	self isPolygonal ifTrue: [ plotArea geometry vertices: (self angles collect: [ :each | transform pointFor: each @ 1 ]) ]
]

{ #category : 'geometry' }
MRKiviat >> pointsFor: aCollectionOfNumbers [
	"Answer the point of each number on its axis: the angle of the axis @ a fraction of the radius."

	^ aCollectionOfNumbers withIndexCollect: [ :each :index | (self angleAt: index) @ ((self axisAt: index) fractionOf: each) ]
]

{ #category : 'building' }
MRKiviat >> rebuild [
	"Compute the limits of my axes and move my rows there, then show all."

	axes withIndexDo: [ :each :index | each shownLimits: (self limitsOf: each at: index) ].
	kiviatPlot ifNotNil: [ kiviatPlot place ].
	self updateFrame.
	super rebuild
]

{ #category : 'accessing' }
MRKiviat >> ringCount [

	^ ringCount
]

{ #category : 'accessing' }
MRKiviat >> ringCount: anInteger [
	"Set the number of equal steps from the center to the edge, shown by my rings (5 by default)."

	ringCount := anInteger.
	self rebuild
]

{ #category : 'private - building' }
MRKiviat >> ringFractions [

	^ (1 to: ringCount) collect: [ :each | each / ringCount ]
]

{ #category : 'accessing' }
MRKiviat >> rows [
	"Answer my rows (`MRKiviatRow`)."

	^ kiviatPlot ifNil: [ #(  ) ] ifNotNil: [ kiviatPlot rows ]
]

{ #category : 'accessing' }
MRKiviat >> shareScale [

	^ shareScale
]

{ #category : 'accessing' }
MRKiviat >> shareScale: aBoolean [
	"Set whether the limits computed for the axes cover the values of all of them (the default), or for each axis its own values only."

	shareScale := aBoolean.
	self rebuild
]

{ #category : 'private - building' }
MRKiviat >> updateFrame [
	"Take the shape of my frame; its corners are computed when my plot area is placed."

	plotArea geometry: (self isPolygonal
		 ifTrue: [ BlPolygonGeometry vertices: { (0 @ 0) } ]
		 ifFalse: [ BlCircleGeometry new ])
]

{ #category : 'private' }
MRKiviat >> valuesAt: anIndex [
	"Answer the values of my rows on the axis at anIndex."

	^ self rows collect: [ :each | each values at: anIndex ] as: Array
]

{ #category : 'private - building' }
MRKiviat >> valuesSharedWith: anAxis [
	"Answer the values of my rows on all the axes whose limits are computed, on the same kind of scale as anAxis."

	| values |
	values := OrderedCollection new.
	axes withIndexDo: [ :each :index |
		(each limits isNil and: [ each isLogarithmic = anAxis isLogarithmic ]) ifTrue: [ values addAll: (self valuesAt: index) ] ].
	^ values
]
