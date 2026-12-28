"
I am a strip plot of a `MRChart`: for each category or position, one marker per number of its dataset, spread at random across the strip (jitter) so that equal numbers do not hide each other. Where a `MRBoxPlot` or a `MRViolinPlot` summarizes a dataset, I show every observation, and I am often drawn over them.

## Examples

```
MRStripPlot exampleThreeStrips.
MRStripPlotSeabornExamples exampleTitanic.
MRStripPlotSeabornExamples exampleTitanicSwarms
```

## Design Rationale

- I speak the vocabulary of the other plots of datasets by position (`MRBoxPlot`, `MRViolinPlot`): `values:` takes one collection of numbers per strip, `positions:` and `positionLabels:` place and name the strips, `beHorizontal` / `beVertical` choose the orientation, `dodgedAt:among:` and `groups:labels:` draw groups side by side as seaborn's hue with dodge.
- The jitter is random but reproducible: it is drawn from a generator seeded with `seed:` (42 by default), so a refresh, a test or the Studio redraws the same points. `jitter:` sets how far a point may move on each side of its strip, in data units (0.1 by default, as seaborn), and `noJitter` puts the points on a line. A dodged strip is narrower, and so is its jitter.
- A plot has one color, as the other plotters: the color of a group (seaborn's hue) is the color of its plot, which the chart takes from its palette or `color:` gives.
- Each point is a `MRMarkerPatch` whose `dataset` is the index of its strip and whose `amount` is its number, for interaction handlers.
- `swarmed` makes me a swarm plot, as seaborn's swarmplot: the points of a strip are moved across it just enough that no two markers overlap, from the smallest value up, each at the shift closest to the strip that touches no marker already placed. The room a marker takes is in pixels, so the swarm is laid out when the plot area is (`placeSwarmIn:`, once per extent and limits), by `MRSwarmMarkerPatch`es asking me for their place; `jittered` comes back to the random spread.

## Usage

1. `MRStripPlot class>>values:` or `groups:labels:` creates me; `MRChart>>addPlotter:` shows me.
2. Each setting refreshes my markers; `whenPatch:do:` adds an interaction handler kept across refreshes.
"
Class {
	#name : 'MRStripPlot',
	#superclass : 'MRPlotter',
	#instVars : [
		'datasets',
		'positions',
		'positionLabels',
		'isHorizontal',
		'jitter',
		'seed',
		'offsets',
		'marker',
		'markerSize',
		'color',
		'edgeColor',
		'lineWidth',
		'dodgeIndex',
		'dodgeCount',
		'dodgeWidth',
		'isSwarmed',
		'swarmKey'
	],
	#category : 'Miroplo-Strip',
	#package : 'Miroplo',
	#tag : 'Strip'
}

{ #category : 'base examples' }
MRStripPlot class >> baseThreeStrips [
	"Three strips of forty normally distributed numbers each."

	<baseExample>
	^ self instanceThreeStrips
]

{ #category : 'examples' }
MRStripPlot class >> exampleThreeStrips [
	"Show three strips of normally distributed numbers."

	<example>
	^ (MRChart new
		   addPlotter: self instanceThreeStrips;
		   title: 'Three strips';
		   yourself) show: 'Strip plot'
]

{ #category : 'instance creation' }
MRStripPlot class >> groups: someGroups labels: someStrings [
	"Answer one strip plot per group of someGroups, dodged side by side at the positions 1, 2, 3, ... labeled someStrings: each group holds one collection of numbers per position. Add them all to a chart, which gives each the next color of its palette. As seaborn's hue with dodge."

	^ someGroups withIndexCollect: [ :each :index |
		  (self values: each)
			  dodgedAt: index among: someGroups size;
			  positionLabels: someStrings;
			  yourself ]
]

{ #category : 'instances' }
MRStripPlot class >> instanceThreeStrips [
	"Answer three strips of normally distributed numbers."

	<sampleInstance>
	| random |
	random := Random seed: 19680801.
	^ self values: ((1 to: 3) collect: [ :strip | (1 to: 40) collect: [ :each | strip * 2 + (self normalFrom: random) ] ])
]

{ #category : 'private - demo' }
MRStripPlot class >> normalFrom: aRandom [
	"Answer a number of the standard normal distribution (Box-Muller)."

	^ (-2 * (1 - aRandom next) ln) sqrt * (2 * Float pi * aRandom next) cos
]

{ #category : 'description' }
MRStripPlot class >> parametersOn: aBuilder [
	"Declare the settings the Studio offers for strip plots."

	(aBuilder choice: #spread)
		option: #jittered send: #jittered;
		option: #swarmed send: #swarmed;
		default: #jittered;
		help: 'Spread the points of a strip at random (strip plot), or side by side without overlapping (swarm plot).'.
	(aBuilder choice: #orientation)
		option: #vertical send: #beVertical;
		option: #horizontal send: #beHorizontal;
		default: #vertical;
		help: 'Stand the strips up, or lay them along the x axis.'.
	(aBuilder number: #jitter:)
		default: 0.1;
		minimum: 0;
		maximum: 0.5;
		step: 0.05;
		showing: #( 0 0.3 );
		help: 'Spread the points of a strip at random up to this distance on each side of its position, in data units.'.
	(aBuilder number: #seed:)
		default: 42;
		minimum: 0;
		maximum: 1000;
		step: 1;
		showing: #( 7 );
		help: 'Draw the jitter from a random generator with this seed.'.
	(aBuilder number: #markerSize:)
		default: 5;
		minimum: 1;
		maximum: 20;
		step: 1;
		showing: #( 3 9 );
		help: 'Set the size of the markers, in points.'.
	(aBuilder color: #color:)
		showing: { Color black };
		help: 'Fill the markers with this color.'.
	(aBuilder color: #edgeColor:)
		default: Color white;
		showing: { Color black };
		help: 'Outline the markers in this color.'.
	(aBuilder number: #lineWidth:)
		default: 0;
		minimum: 0;
		maximum: 3;
		step: 0.25;
		showing: #( 0.5 1 );
		help: 'Set the width of the outline of the markers, in points.'.
	super parametersOn: aBuilder
]

{ #category : 'instance creation' }
MRStripPlot class >> values: aCollection [
	"Answer strips of the data aCollection (a collection of numbers for one strip, or one collection per strip) at the positions 1, 2, 3, ..."

	^ self new
		  values: aCollection;
		  yourself
]

{ #category : 'options' }
MRStripPlot >> beHorizontal [
	"Lay the strips along the x axis, their positions on the y axis."

	isHorizontal := true.
	self refresh
]

{ #category : 'options' }
MRStripPlot >> beVertical [
	"Stand the strips up, their positions on the x axis, the default."

	isHorizontal := false.
	self refresh
]

{ #category : 'accessing - style' }
MRStripPlot >> color [
	"Answer the color of my markers: the given one, else the one my chart gave me, else the first one of its palette."

	^ color ifNil: [ defaultColors ifNil: [ self paletteColorAt: 1 ] ifNotNil: [ :colors | colors first ] ]
]

{ #category : 'accessing - style' }
MRStripPlot >> color: aColor [
	"Fill my markers with aColor instead of the color my chart gives me."

	color := aColor.
	self refresh
]

{ #category : 'private - computing' }
MRStripPlot >> compute [
	"Draw the offset of each point across its strip, between -jitter and jitter, from a generator seeded with my seed; none when swarmed, the swarm being placed in pixels (placeSwarmIn:)."

	| random spread |
	random := Random seed: seed.
	spread := isSwarmed
		ifTrue: [ 0 ]
		ifFalse: [ jitter / dodgeCount ].
	offsets := datasets collect: [ :numbers |
		numbers collect: [ :each | ((random next * 2) - 1) * spread ] ].
	swarmKey := nil
]

{ #category : 'accessing - options' }
MRStripPlot >> dodgedAt: anIndex among: aCount [
	"Make me the strip plot anIndex of aCount drawn side by side at the same positions: each takes 1/aCount of 0.8, shifted so that the group is centered on the position. As seaborn's hue with dodge."

	dodgeIndex := anIndex.
	dodgeCount := aCount.
	self refresh
]

{ #category : 'computing' }
MRStripPlot >> drawnPositionAt: anIndex [
	"Answer where the strip anIndex is drawn: its position, shifted when I am dodged among other strip plots."

	^ (self positions at: anIndex) + ((dodgeIndex - ((dodgeCount + 1) / 2)) * (dodgeWidth / dodgeCount))
]

{ #category : 'accessing - style' }
MRStripPlot >> edgeColor [

	^ edgeColor
]

{ #category : 'accessing - style' }
MRStripPlot >> edgeColor: aColor [
	"Outline the markers in aColor (white by default), when lineWidth is not 0."

	edgeColor := aColor.
	self refresh
]

{ #category : 'initialization' }
MRStripPlot >> initialize [

	super initialize.
	datasets := #(  ).
	offsets := #(  ).
	isHorizontal := false.
	isSwarmed := false.
	jitter := 0.1.
	seed := 42.
	marker := MRMarker circle.
	markerSize := 5.
	edgeColor := Color white.
	lineWidth := 0.
	dodgeIndex := 1.
	dodgeCount := 1.
	dodgeWidth := 0.8
]

{ #category : 'testing' }
MRStripPlot >> isHorizontal [

	^ isHorizontal
]

{ #category : 'testing' }
MRStripPlot >> isSwarmed [

	^ isSwarmed
]

{ #category : 'accessing - options' }
MRStripPlot >> jitter [

	^ jitter
]

{ #category : 'accessing - options' }
MRStripPlot >> jitter: aNumber [
	"Spread the points of a strip at random up to aNumber on each side of its position, in data units (0.1 by default), so that equal values do not hide each other. As seaborn's jitter."

	jitter := aNumber.
	self refresh
]

{ #category : 'options' }
MRStripPlot >> jittered [
	"Spread the points of a strip at random across it (see jitter:), as seaborn's stripplot, the default."

	isSwarmed := false.
	self refresh
]

{ #category : 'axes' }
MRStripPlot >> legendEntries [
	"Answer my label with a marker of my color."

	(label isNil or: [ datasets isEmpty ]) ifTrue: [ ^ #(  ) ].
	^ { (label asString -> (MRMarkerPatch new
		    plotter: self;
		    dataPoint: 0 @ 0;
		    area: markerSize squared;
		    marker: marker;
		    in: [ :patch |
			    patch updateShape.
			    self paint: patch.
			    patch extent: (markerSize * self class pixelsPerPoint) asPoint ];
		    yourself)) }
]

{ #category : 'accessing - style' }
MRStripPlot >> lineWidth [

	^ lineWidth
]

{ #category : 'accessing - style' }
MRStripPlot >> lineWidth: aNumberOfPoints [
	"Set the width of the outline of the markers in points (0 by default: no outline)."

	lineWidth := aNumberOfPoints.
	self refresh
]

{ #category : 'axes' }
MRStripPlot >> managedTicksOn: anAxis [
	"Answer a tick at each of my positions on my position axis, labeled by my position labels, else by the position."

	(anAxis ~= self positionAxis or: [ datasets isEmpty ]) ifTrue: [ ^ nil ].
	^ self positions
		  with: (positionLabels ifNil: [ (MRTickLocator labelsFor: self positions) asArray ]) asArray
		  collect: [ :position :text | position -> text asString ]
]

{ #category : 'accessing - style' }
MRStripPlot >> marker [

	^ marker
]

{ #category : 'accessing - style' }
MRStripPlot >> marker: aMarker [
	"Draw the points with aMarker (`MRMarker circle` by default)."

	marker := aMarker.
	self refresh
]

{ #category : 'private' }
MRStripPlot >> markerClass [
	"Answer the class of my markers: swarm markers, placed in pixels, when I am swarmed."

	^ isSwarmed
		ifTrue: [ MRSwarmMarkerPatch ]
		ifFalse: [ MRMarkerPatch ]
]

{ #category : 'accessing - style' }
MRStripPlot >> markerSize [

	^ markerSize
]

{ #category : 'accessing - style' }
MRStripPlot >> markerSize: aNumberOfPoints [
	"Set the size of the markers in points (5 by default, as seaborn's size)."

	markerSize := aNumberOfPoints.
	self refresh
]

{ #category : 'private' }
MRStripPlot >> newMarkerAt: aPoint amount: aNumber dataset: anIndex [
	"Answer a marker at aPoint, given as (position @ value)."

	| patch |
	patch := self markerClass new
		plotter: self;
		dataset: anIndex;
		index: anIndex;
		dataPoint: (self oriented: aPoint);
		area: markerSize squared;
		amount: aNumber;
		marker: marker;
		yourself.
	patch updateShape.
	self paint: patch.
	patchHandlers do: [ :each | self addHandler: each to: patch ].
	^ patch
]

{ #category : 'private - computing' }
MRStripPlot >> newPatches [
	"Answer a marker per number of each strip, at the drawn position of its strip shifted by its jitter."

	| markers |
	markers := OrderedCollection new.
	datasets withIndexDo: [ :numbers :strip |
		| center |
		center := self drawnPositionAt: strip.
		numbers
			with: (offsets at: strip)
			do: [ :value :offset | markers add: (self newMarkerAt: center + offset @ value amount: value dataset: strip) ] ].
	^ markers asArray
]

{ #category : 'options' }
MRStripPlot >> noJitter [
	"Put the points of a strip on its position, on a line."

	jitter := 0.
	self refresh
]

{ #category : 'private' }
MRStripPlot >> oriented: aPoint [
	"Answer aPoint, given as (position @ value), in data coordinates: swapped for horizontal strips."

	^ isHorizontal
		  ifTrue: [ aPoint y @ aPoint x ]
		  ifFalse: [ aPoint ]
]

{ #category : 'private' }
MRStripPlot >> paint: aPatch [

	aPatch
		background: (aPatch marker isFilled
			 ifTrue: [ self paintOf: self color ]
			 ifFalse: [ Color transparent ]);
		border: (aPatch marker isFilled
			 ifTrue: [ BlBorder paint: (self paintOf: edgeColor) width: lineWidth * self class pixelsPerPoint ]
			 ifFalse: [ BlBorder paint: (self paintOf: self color) width: (lineWidth max: 1) * self class pixelsPerPoint ])
]

{ #category : 'layout' }
MRStripPlot >> pixelAlongOf: aMarker in: aTransform [
	"Answer the pixel coordinate of aMarker along the value axis."

	| point |
	point := aTransform pointFor: aMarker dataPoint.
	^ isHorizontal
		  ifTrue: [ point x ]
		  ifFalse: [ point y ]
]

{ #category : 'layout' }
MRStripPlot >> placeSwarm: someMarkers in: aTransform [
	"Give each of someMarkers, one strip, the smallest shift across the strip at which it overlaps none of the markers placed before it."

	| placed |
	placed := OrderedCollection new.
	(someMarkers asSortedCollection: [ :a :b | a amount <= b amount ]) do: [ :each |
		| along diameter shift |
		along := self pixelAlongOf: each in: aTransform.
		diameter := each side.
		shift := self shiftAt: along diameter: diameter among: placed.
		placed add: along -> shift.
		each pixelShift: (isHorizontal
			 ifTrue: [ 0 @ shift ]
			 ifFalse: [ shift @ 0 ]) ]
]

{ #category : 'layout' }
MRStripPlot >> placeSwarmIn: aTransform [
	"Move each marker across its strip, in pixels, so that it overlaps no marker of its strip already placed, the markers being placed from the smallest value: once per extent and limits of the plot area."

	| key |
	key := {
		aTransform extent.
		aTransform xLimits.
		aTransform yLimits }.
	swarmKey = key ifTrue: [ ^ self ].
	swarmKey := key.
	1 to: datasets size do: [ :strip |
		self placeSwarm: (patches select: [ :each | each dataset = strip ]) in: aTransform ]
]

{ #category : 'accessing' }
MRStripPlot >> positionAxis [
	"Answer the axis along which my strips are placed: #x for vertical strips, #y for horizontal ones."

	^ isHorizontal
		  ifTrue: [ #y ]
		  ifFalse: [ #x ]
]

{ #category : 'accessing - data' }
MRStripPlot >> positionLabels [

	^ positionLabels
]

{ #category : 'accessing - data' }
MRStripPlot >> positionLabels: someStrings [
	"Label my positions with someStrings, one per position, instead of their numbers."

	positionLabels := someStrings.
	self refresh
]

{ #category : 'accessing - data' }
MRStripPlot >> positions [
	"Answer where the strips are on the position axis: the given positions, or 1, 2, 3, ..."

	^ positions ifNil: [ (1 to: datasets size) asArray ]
]

{ #category : 'accessing - data' }
MRStripPlot >> positions: aCollectionOfNumbers [
	"Set where the strips are on the position axis, one per strip (1, 2, 3, ... by default)."

	aCollectionOfNumbers size = datasets size ifFalse: [ ^ self error: 'One position per strip is needed' ].
	positions := aCollectionOfNumbers asArray.
	self refresh
]

{ #category : 'axes' }
MRStripPlot >> requiredValuesOn: anAxis [
	"Answer half a unit around my extreme positions on my position axis, so that even a single strip looks right."

	(anAxis ~= self positionAxis or: [ datasets isEmpty ]) ifTrue: [ ^ #(  ) ].
	^ {
		  (self positions min - 0.5).
		  (self positions max + 0.5) }
]

{ #category : 'accessing - options' }
MRStripPlot >> seed [

	^ seed
]

{ #category : 'accessing - options' }
MRStripPlot >> seed: anInteger [
	"Draw the jitter from a random generator seeded with anInteger (42 by default): the same seed gives the same points."

	seed := anInteger.
	self refresh
]

{ #category : 'layout' }
MRStripPlot >> shiftAt: aNumber diameter: aDiameter among: somePlaced [
	"Answer the shift, closest to 0, of a marker at aNumber along the value axis that keeps it aDiameter away from each placed marker (along -> shift): 0, or a shift touching one of the placed markers near it."

	| near candidates |
	near := somePlaced select: [ :each | (each key - aNumber) abs < aDiameter ].
	candidates := OrderedCollection with: 0.
	near do: [ :each |
		| across |
		across := (aDiameter squared - (each key - aNumber) squared) sqrt.
		candidates
			add: each value + across;
			add: each value - across ].
	^ (candidates asSortedCollection: [ :a :b | a abs <= b abs ]) detect: [ :shift |
		  near allSatisfy: [ :each | (shift - each value) squared + (each key - aNumber) squared >= (aDiameter squared - 0.01) ] ]
]

{ #category : 'axes' }
MRStripPlot >> stickyValuesOn: anAxis [
	"Answer my required values on my position axis: autoscaling adds no margin beyond them."

	^ self requiredValuesOn: anAxis
]

{ #category : 'options' }
MRStripPlot >> swarmed [
	"Move the points of a strip across it just enough that no two markers overlap, as seaborn's swarmplot: the shape of the swarm shows the distribution. The jitter is not used."

	isSwarmed := true.
	self refresh
]

{ #category : 'accessing - data' }
MRStripPlot >> values [
	"Answer my datasets, one collection of numbers per strip."

	^ datasets
]

{ #category : 'accessing - data' }
MRStripPlot >> values: aCollection [
	"Set the data: a collection of numbers for one strip, or one collection of numbers per strip."

	datasets := (aCollection isNotEmpty and: [ aCollection first isNumber ])
		            ifTrue: [ { aCollection asArray } ]
		            ifFalse: [ aCollection collect: [ :each | each asArray ] as: Array ].
	self refresh
]
