"
I am a pie: values shown as wedges (`MRPieWedgePatch`), labeled with `labels:`, `percentFormat:` and `addLabels:`.

## Examples

```
MRPieChart examplePieFeatures.
MRPieChart examplePieLabels
```

## Design Rationale

- A pie is data in polar coordinates: each wedge is a range of angles at a fixed radius. So I am a plotter drawing in a polar chart (`MRAbstractPolarChart`), as a pie is a stacked bar chart in polar coordinates in the grammar of graphics. I build my wedges in data coordinates (an angle in radians @ a radius); the chart turns them with its start angle and direction (`startAngle:`, `counterClock:`) and scales them with its radius limits. I draw best in a `MRPieChart`, which shows no ticks and no grid, and also in a `MRPolarChart`, with its rings.
- My wedges are polygons with a point every degree of their arc, so that exploded wedges, moved along their bisector, are drawn by the same transform: their points are computed in x and y, then turned into angles and radii.
- My texts are annotations (`MRPieLabel`) on the bisectors of the wedges; a `MRPieChart` shrinks the pie so that they stay inside it.
- Angles are in degrees, counterclockwise from the angle 0 of my chart, as matplotlib gives them.
- `percentFormat:` takes a printf string or a block; `addLabels:` takes strings, a format string or a block (`MRPieLabelSet`).
- The default colors are the ones of the palette of my chart, one per value; `colors:` gives others.

## Usage

1. `MRPiePlot class>>values:` creates me; `MRPieChart>>addPlotter:` shows me, or `liveElement` puts me in a new pie chart.
2. Each setting refreshes my wedges and my texts.
3. `whenPatch:do:` adds an interaction handler to my wedges, kept across refreshes.
"
Class {
	#name : 'MRPiePlot',
	#superclass : 'MRPlotter',
	#instVars : [
		'values',
		'labels',
		'percentFormat',
		'labelDistance',
		'percentDistance',
		'explode',
		'radius',
		'showsShadows',
		'isNormalized',
		'colors',
		'edgeColor',
		'lineWidth',
		'wedgeStyle',
		'textStyle',
		'labelSets',
		'wedges',
		'showsLabels'
	],
	#category : 'Miroplo-Pie',
	#package : 'Miroplo',
	#tag : 'Pie'
}

{ #category : 'examples' }
MRPiePlot class >> baseExplodedWithShadows [
	"The hogs pulled out of the pie, with shadows, and white edges between the wedges."

	<baseExample>
	| plot chart |
	plot := MRPiePlot values: #( 15 30 45 10 ).
	plot
		labels: #( 'Frogs' 'Hogs' 'Dogs' 'Logs' );
		percentFormat: '%1.1f%%';
		explode: #( 0 0.1 0 0 );
		showShadows;
		edgeColor: Color white.
	chart := MRPieChart new.
	chart
		addPlotter: plot;
		startAngle: 90;
		title: 'Pets'.
	^ chart
]

{ #category : 'examples' }
MRPiePlot class >> baseFrogs [
	"Matplotlib's basic pie: labels outside, percentages inside, starting at the top."

	<baseExample>
	| plot chart |
	plot := MRPiePlot values: #( 15 30 45 10 ).
	plot
		labels: #( 'Frogs' 'Hogs' 'Dogs' 'Logs' );
		percentFormat: '%1.1f%%'.
	chart := MRPieChart new.
	chart
		addPlotter: plot;
		startAngle: 90.
	^ chart
]

{ #category : 'examples' }
MRPiePlot class >> baseSpamWithLegend [
	"The values and percentages of each wedge inside, the names in a legend."

	<baseExample>
	| plot chart |
	plot := MRPiePlot values: #( 36 24 8 12 ).
	plot
		labels: #( 'spam' 'eggs' 'bacon' 'sausage' );
		hideLabels;
		addLabels: '{absval:d}\n{frac:.1%}' distance: 0.65.
	chart := MRPieChart new.
	chart
		addPlotter: plot;
		legend.
	^ chart
]

{ #category : 'private - demo' }
MRPiePlot class >> frogs [
	"Answer the labeled pie of matplotlib's basic pie chart, which the examples configure."

	^ (self values: #( 15 30 45 10 ))
		  labels: #( 'Frogs' 'Hogs' 'Dogs' 'Logs' );
		  yourself
]

{ #category : 'instances' }
MRPiePlot class >> instanceFrogs [
	"Answer the pie of frogs, hogs, dogs and logs, with its labels and percentages."

	<sampleInstance>
	^ self frogs
		  percentFormat: '%1.1f%%';
		  yourself
]

{ #category : 'description' }
MRPiePlot class >> parametersOn: aBuilder [
	"Declare the settings the Studio offers for pies."

	(aBuilder string: #percentFormat:)
		showing: #( '%1.0f%%' );
		help: 'Write the percentage of each wedge with this printf format, such as %1.1f%%.'.
	(aBuilder number: #percentDistance:)
		default: 0.6;
		minimum: 0;
		maximum: 1.5;
		step: 0.05;
		showing: #( 1.25 );
		help: 'Set the distance of the percentages from the center, as a fraction of the radius.'.
	(aBuilder number: #labelDistance:)
		default: 1.1;
		minimum: 0;
		maximum: 1.5;
		step: 0.05;
		showing: #( 0.6 );
		help: 'Set the distance of the labels from the center, as a fraction of the radius.'.
	(aBuilder choice: #labels)
		option: #shown send: #showLabels;
		option: #hidden send: #hideLabels;
		default: #shown;
		help: 'Write the labels around the pie, or only in the legend.'.
	(aBuilder choice: #shadows)
		option: #hidden send: #hideShadows;
		option: #shown send: #showShadows;
		default: #hidden;
		help: 'Draw a darker copy of each wedge below it, or not.'.
	(aBuilder choice: #sizes)
		option: #normalized send: #normalized;
		option: #fractions send: #asFractions;
		default: #normalized;
		help: 'Divide the values by their sum to fill the pie, or take them as fractions of the pie.'.
	(aBuilder color: #edgeColor:)
		showing: { Color white };
		help: 'Outline the wedges in this color.'.
	(aBuilder number: #lineWidth:)
		default: 1;
		minimum: 0;
		maximum: 10;
		step: 0.5;
		showing: #( 3 );
		help: 'Set the width of the outline of the wedges, in points.'.
	super parametersOn: aBuilder
]

{ #category : 'private - demo' }
MRPiePlot class >> spam [
	"Answer the unlabeled pie of matplotlib's pie label examples, which the examples label in different ways."

	^ self values: #( 36 24 8 12 )
]

{ #category : 'private - demo' }
MRPiePlot class >> spamLabels [

	^ #( 'spam' 'eggs' 'bacon' 'sausage' )
]

{ #category : 'instance creation' }
MRPiePlot class >> values: aCollectionOfNumbers [
	"Answer a pie of aCollectionOfNumbers, one wedge each."

	^ self new
		  values: aCollectionOfNumbers;
		  yourself
]

{ #category : 'labels' }
MRPiePlot >> addLabels: aSource [
	"Write a text per wedge at 0.6 of the radius (see addLabels:distance:rotate:textStyle:) and answer the label set."

	^ self addLabels: aSource distance: 0.6
]

{ #category : 'labels' }
MRPiePlot >> addLabels: aSource distance: aNumber [
	"Write a text per wedge at aNumber times the radius (see addLabels:distance:rotate:textStyle:) and answer the label set."

	^ self
		  addLabels: aSource
		  distance: aNumber
		  rotate: false
		  textStyle: nil
]

{ #category : 'labels' }
MRPiePlot >> addLabels: aSource distance: aNumber rotate: aBoolean textStyle: aBlockOrNil [
	"Write a text per wedge. aSource is a collection of strings, a format string such as '{absval:d}\n{frac:.1%}', or a block receiving the wedge. aNumber is the distance from the center as a fraction of the radius. Answer the new label set."

	| labelSet |
	labelSet := (MRPieLabelSet labels: aSource distance: aNumber)
		            rotate: aBoolean;
		            textStyle: aBlockOrNil;
		            yourself.
	labelSets add: labelSet.
	self refresh.
	^ labelSet
]

{ #category : 'labels' }
MRPiePlot >> allLabelSets [
	"Answer the label sets of my labels, when shown, and of my percentages (labels: and percentFormat:), followed by the ones added with addLabels:..."

	| sets |
	sets := OrderedCollection new.
	(labels isNotNil and: [ showsLabels ]) ifTrue: [
		sets add: ((MRPieLabelSet labels: labels distance: labelDistance)
			 textStyle: textStyle;
			 yourself) ].
	percentFormat ifNotNil: [
		sets add: ((MRPieLabelSet percent: percentFormat distance: percentDistance)
			 textStyle: textStyle;
			 yourself) ].
	^ sets
		  addAll: labelSets;
		  yourself
]

{ #category : 'accessing' }
MRPiePlot >> annotations [
	"Answer the texts of my label sets, one per wedge each."

	^ self allLabelSets flatCollect: [ :set | wedges collect: [ :each | self newLabelFor: each from: set ] ] as: Array
]

{ #category : 'options' }
MRPiePlot >> asFractions [
	"Take my values as fractions of the pie: a sum below 1 leaves a gap."

	isNormalized := false.
	self refresh
]

{ #category : 'computing' }
MRPiePlot >> cartesianAt: anAngle distance: aDistance explode: anExplode [
	"Answer the point at anAngle (degrees) and aDistance (a fraction of my radius) from the center of a wedge whose bisector is anAngle and that is moved anExplode along it."

	^ self cartesianAt: anAngle distance: aDistance from: (self cartesianOffsetAt: anAngle explode: anExplode)
]

{ #category : 'computing' }
MRPiePlot >> cartesianAt: anAngle distance: aDistance from: aCenter [
	"Answer the point at anAngle (degrees) and aDistance (a fraction of my radius) from aCenter."

	| radians |
	radians := anAngle degreesToRadians.
	^ aCenter + (radians cos @ radians sin * (aDistance * radius))
]

{ #category : 'computing' }
MRPiePlot >> cartesianOffsetAt: aMidAngle explode: anExplode [
	"Answer the center of a wedge whose bisector is aMidAngle (degrees), moved anExplode times my radius along it."

	| radians |
	radians := aMidAngle degreesToRadians.
	^ radians cos @ radians sin * (anExplode * radius)
]

{ #category : 'computing' }
MRPiePlot >> colorAt: anIndex [
	"Answer the color of my wedge at anIndex: one of mine in turn, else the one my chart gave me, else the one of its palette."

	colors ifNotNil: [ ^ colors at: anIndex - 1 \\ colors size + 1 ].
	^ (defaultColors isNotNil and: [ anIndex <= defaultColors size ])
		  ifTrue: [ defaultColors at: anIndex ]
		  ifFalse: [ self paletteColorAt: anIndex ]
]

{ #category : 'accessing' }
MRPiePlot >> colorCount [
	"Answer one color of the palette per wedge."

	^ values size max: 1
]

{ #category : 'accessing' }
MRPiePlot >> colors [

	^ colors
]

{ #category : 'accessing' }
MRPiePlot >> colors: aCollectionOfColors [
	"Set the colors of my wedges, used in turn when there are fewer colors than wedges."

	colors := aCollectionOfColors.
	self refresh
]

{ #category : 'computing' }
MRPiePlot >> compute [
	"Nothing to compute: my wedges are built with my patches."

	
]

{ #category : 'accessing' }
MRPiePlot >> edgeColor [

	^ edgeColor
]

{ #category : 'accessing' }
MRPiePlot >> edgeColor: aColor [
	"Outline my wedges in aColor."

	edgeColor := aColor.
	self refresh
]

{ #category : 'accessing' }
MRPiePlot >> explode [

	^ explode
]

{ #category : 'accessing' }
MRPiePlot >> explode: aCollectionOfNumbers [
	"Set, for each wedge, how far it is moved away from the center along its bisector, as a fraction of the radius."

	explode := aCollectionOfNumbers asArray.
	self refresh
]

{ #category : 'options' }
MRPiePlot >> hideLabels [
	"Write no label around the pie: my labels are then only in the legend, as with matplotlib's labeldistance=None."

	showsLabels := false.
	self refresh
]

{ #category : 'options' }
MRPiePlot >> hidePercentages [
	"Write no percentage, the default."

	percentFormat := nil.
	self refresh
]

{ #category : 'options' }
MRPiePlot >> hideShadows [
	"Draw no shadow, the default."

	showsShadows := false.
	self refresh
]

{ #category : 'initialization' }
MRPiePlot >> initialize [

	super initialize.
	values := #(  ).
	explode := #(  ).
	showsLabels := true.
	labelDistance := 1.1.
	percentDistance := 0.6.
	radius := 1.
	showsShadows := false.
	isNormalized := true.
	lineWidth := 1.
	labelSets := OrderedCollection new.
	wedges := #(  )
]

{ #category : 'accessing' }
MRPiePlot >> isNormalized [

	^ isNormalized
]

{ #category : 'accessing' }
MRPiePlot >> labelDistance [

	^ labelDistance
]

{ #category : 'accessing' }
MRPiePlot >> labelDistance: aNumber [
	"Set the distance of the labels from the center, as a fraction of the radius (1.1 by default)."

	labelDistance := aNumber.
	self refresh
]

{ #category : 'accessing' }
MRPiePlot >> labelSets [
	"Answer the label sets added with addLabels:..."

	^ labelSets
]

{ #category : 'accessing' }
MRPiePlot >> labels [

	^ labels
]

{ #category : 'accessing' }
MRPiePlot >> labels: aCollectionOfStrings [
	"Set one label per wedge, written at labelDistance and shown in my legend."

	labels := aCollectionOfStrings.
	self refresh
]

{ #category : 'accessing' }
MRPiePlot >> legendEntries [
	"Answer an entry per labeled wedge: its label and a swatch of its color."

	labels ifNil: [ ^ #(  ) ].
	^ wedges
		  collect: [ :each |
			  each label asString -> (BlElement new
				   extent: 20 @ 10;
				   background: each background;
				   yourself) ]
		  as: Array
]

{ #category : 'accessing' }
MRPiePlot >> lineWidth [

	^ lineWidth
]

{ #category : 'accessing' }
MRPiePlot >> lineWidth: aNumber [
	"Set the width of the outline of my wedges, in points (1 by default), shown with edgeColor:."

	lineWidth := aNumber.
	self refresh
]

{ #category : 'inspecting' }
MRPiePlot >> liveElement [
	"Answer the figure showing me. When I have no chart yet, I am added to a pie chart of a new figure."

	| figure |
	chart ifNotNil: [ ^ chart liveElement ].
	figure := MRFigure rows: 1 columns: 1 chartClass: MRPieChart.
	figure charts first addPlotter: self.
	^ figure
]

{ #category : 'computing' }
MRPiePlot >> newLabelFor: aWedge from: aLabelSet [
	"Answer the text of aLabelSet for aWedge, on its bisector at the distance of the set."

	| text |
	text := aLabelSet stringFor: aWedge.
	aLabelSet textStyle ifNotNil: [ :block | block value: text ].
	^ MRPieLabel
		  text: text
		  at: (self polarPointOf: (self cartesianAt: aWedge midAngle distance: aLabelSet distance explode: aWedge explode))
		  outside: aLabelSet distance > 1
		  rotated: aLabelSet rotate
]

{ #category : 'computing' }
MRPiePlot >> newPatches [
	"Answer the shadows of my wedges, when shown, then my wedges."

	wedges := self newWedges.
	^ (showsShadows
		   ifTrue: [ wedges collect: [ :each | self newShadowOf: each ] ]
		   ifFalse: [ #(  ) ]) , wedges
]

{ #category : 'computing' }
MRPiePlot >> newShadowOf: aWedge [
	"Answer a darker, half transparent copy of aWedge, moved down right."

	^ MRPolygonPatch new
		  plotter: self;
		  dataset: aWedge index;
		  dataVertices: (self
			   verticesFrom: aWedge theta1
			   to: aWedge theta2
			   center: (self cartesianOffsetAt: aWedge midAngle explode: aWedge explode)
			   offset: radius * (0.02 @ -0.02));
		  background: ((self colorAt: aWedge index) darker alpha: 0.5);
		  yourself
]

{ #category : 'computing' }
MRPiePlot >> newWedgeAt: anIndex from: aStartAngle fraction: aFraction [
	"Answer the wedge of my value at anIndex, starting at aStartAngle (degrees) and covering aFraction of the pie, painted and given my handlers."

	| endAngle explodeValue wedge |
	endAngle := aStartAngle + (360 * aFraction).
	explodeValue := explode at: anIndex ifAbsent: [ 0 ].
	wedge := MRPieWedgePatch new
		         plotter: self;
		         dataset: anIndex;
		         setIndex: anIndex amount: (values at: anIndex) fraction: aFraction;
		         setFrom: aStartAngle
		         to: endAngle
		         explode: explodeValue
		         label: (labels ifNotNil: [ labels at: anIndex ifAbsent: [ nil ] ]);
		         dataVertices: (self
			          verticesFrom: aStartAngle
			          to: endAngle
			          center: (self cartesianOffsetAt: aStartAngle + endAngle / 2 explode: explodeValue)
			          offset: 0 @ 0);
		         background: (self colorOf: (self colorAt: anIndex));
		         yourself.
	edgeColor ifNotNil: [ wedge border: (self strokeColor: edgeColor width: lineWidth style: #solid) ].
	wedgeStyle ifNotNil: [ wedgeStyle value: wedge ].
	patchHandlers do: [ :each | self addHandler: each to: wedge ].
	^ wedge
]

{ #category : 'computing' }
MRPiePlot >> newWedges [
	"Answer one wedge per value, each starting where the previous one ends, from the angle 0 of my chart."

	| total angle |
	values ifEmpty: [ ^ #(  ) ].
	total := isNormalized
		         ifTrue: [ (values inject: 0 into: [ :sum :each | sum + each ]) asFloat ]
		         ifFalse: [ 1 ].
	angle := 0.
	^ values withIndexCollect: [ :each :index |
		  | wedge |
		  wedge := self newWedgeAt: index from: angle fraction: each / total.
		  angle := wedge theta2.
		  wedge ]
]

{ #category : 'options' }
MRPiePlot >> noEdges [
	"Draw no outline around my wedges, the default."

	edgeColor := nil.
	self refresh
]

{ #category : 'options' }
MRPiePlot >> normalized [
	"Divide my values by their sum to make a full pie, the default."

	isNormalized := true.
	self refresh
]

{ #category : 'options' }
MRPiePlot >> paletteColors [
	"Take the colors of the palette of my chart, one per wedge, the default."

	colors := nil.
	self refresh
]

{ #category : 'accessing' }
MRPiePlot >> percentDistance [

	^ percentDistance
]

{ #category : 'accessing' }
MRPiePlot >> percentDistance: aNumber [
	"Set the distance of the percentages from the center, as a fraction of the radius (0.6 by default)."

	percentDistance := aNumber.
	self refresh
]

{ #category : 'accessing' }
MRPiePlot >> percentFormat [

	^ percentFormat
]

{ #category : 'accessing' }
MRPiePlot >> percentFormat: aStringOrBlock [
	"Write the percentage of each wedge at percentDistance, formatted with a printf string such as '%1.1f%%' or by a block receiving the percentage."

	percentFormat := aStringOrBlock.
	self refresh
]

{ #category : 'computing' }
MRPiePlot >> polarPointOf: aCartesianPoint [
	"Answer aCartesianPoint, in the data units of my radius, as an angle in radians @ a radius."

	^ (aCartesianPoint y arcTan: aCartesianPoint x) @ aCartesianPoint r
]

{ #category : 'accessing' }
MRPiePlot >> radius [

	^ radius
]

{ #category : 'accessing' }
MRPiePlot >> radius: aNumber [
	"Set my radius in data units (1 by default): in a pie chart, it matters only next to other pies."

	radius := aNumber.
	self refresh
]

{ #category : 'accessing' }
MRPiePlot >> requiredValuesOn: anAxis [
	"Answer the radii my wedges reach, exploded ones and shadows included, for the radius limits of my chart."

	anAxis = #y ifFalse: [ ^ #(  ) ].
	^ {
		  0.
		  (radius * (1 + ((explode ifEmpty: [ #( 0 ) ]) inject: 0 into: [ :max :each | max max: each ]) + (showsShadows
			     ifTrue: [ 0.03 ]
			     ifFalse: [ 0 ]))) }
]

{ #category : 'options' }
MRPiePlot >> showLabels [
	"Write my labels around the pie at labelDistance, the default."

	showsLabels := true.
	self refresh
]

{ #category : 'options' }
MRPiePlot >> showShadows [
	"Draw a darker, half transparent copy of each wedge below it, moved down right."

	showsShadows := true.
	self refresh
]

{ #category : 'accessing' }
MRPiePlot >> showsLabels [

	^ showsLabels
]

{ #category : 'accessing' }
MRPiePlot >> showsShadows [

	^ showsShadows
]

{ #category : 'accessing' }
MRPiePlot >> textStyle [

	^ textStyle
]

{ #category : 'accessing' }
MRPiePlot >> textStyle: aBlockOrNil [
	"aBlockOrNil receives the BlText of each label and percentage, to change its font, size or color."

	textStyle := aBlockOrNil.
	self refresh
]

{ #category : 'accessing' }
MRPiePlot >> values [

	^ values
]

{ #category : 'accessing' }
MRPiePlot >> values: aCollectionOfNumbers [
	"Set the sizes of my wedges."

	values := aCollectionOfNumbers asArray.
	self refresh
]

{ #category : 'computing' }
MRPiePlot >> verticesFrom: aStartAngle to: anEndAngle center: aCenter offset: anOffset [
	"Answer the polygon of a wedge in polar data coordinates: its center, then a point every degree of its arc, all moved by anOffset (x and y)."

	| steps points |
	steps := (anEndAngle - aStartAngle) abs ceiling max: 1.
	points := OrderedCollection with: aCenter + anOffset.
	0 to: steps do: [ :each |
		points add: (self cartesianAt: aStartAngle + (anEndAngle - aStartAngle * each / steps) distance: 1 from: aCenter) + anOffset ].
	^ points collect: [ :each | self polarPointOf: each ] as: Array
]

{ #category : 'accessing' }
MRPiePlot >> wedgeStyle [

	^ wedgeStyle
]

{ #category : 'accessing' }
MRPiePlot >> wedgeStyle: aBlockOrNil [
	"aBlockOrNil receives each wedge (`MRPieWedgePatch`) once it is built, to change what the other settings do not: its opacity, a border of its own, ..."

	wedgeStyle := aBlockOrNil.
	self refresh
]

{ #category : 'accessing' }
MRPiePlot >> wedges [

	^ wedges
]
