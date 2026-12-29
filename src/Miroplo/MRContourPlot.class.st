"
I am a contour plot of a `MRChart`: the regions of a grid of values z where z is above given levels, filled one over the other (matplotlib's contourf) or drawn as contour lines (contour). I show a surface, a function of two variables, seen from above.

## Examples

```
MRContourPlot exampleVariations
```

## Design Rationale

- The grid is given as matplotlib's: x values, y values and one row of z per y value (`xValues:yValues:zValues:`), or by a block (`xValues:yValues:function:`). The levels are a count evenly spread between the ends (`levels:`, 8 by default) or given values (`levelValues:`, `automaticLevels` to come back).
- Each level is one `MRContourPatch` holding all the rings `MRContourFinder` finds for it, filled by the even-odd rule: a region with holes (around a pit) is painted exactly, and the higher levels painted over the lower ones give the bands. Filled, a base patch paints the grid under the lowest level, as contourf.
- The rings are closed along the side of the grid so that regions reaching it can be filled; drawn as lines, the segments along the side are left out.
- Colors come from a color map (`colorMap:`, viridis by default; a color bar can show it, `showsNumbersByColors`), or from one color (`color:`): the lines in it, the areas from a light tint to it, darker for higher levels.
- `displayedAsAreas` / `displayedAsOutlines` are the messages of `MRDensityPlot`.

## Usage

1. `MRContourPlot class>>xValues:yValues:zValues:` creates me; `MRChart>>addPlotter:` shows me, `MRChart>>addColorBarFor:` adds my color bar.
2. Each setting recomputes my levels and contours. `MRBivariateDensityPlot` computes its grid from points.
"
Class {
	#name : 'MRContourPlot',
	#superclass : 'MRPlotter',
	#instVars : [
		'xValues',
		'yValues',
		'zValues',
		'levelCount',
		'givenLevels',
		'levels',
		'isFilled',
		'isMapped',
		'color',
		'colorScale',
		'lineWidth'
	],
	#category : 'Miroplo-Contour',
	#package : 'Miroplo',
	#tag : 'Contour'
}

{ #category : 'base examples' }
MRContourPlot class >> basePeakAndPit [
	"A peak and a pit filled by viridis, with a color bar of the levels."

	<baseExample>
	| chart plot |
	plot := self instancePeakAndPit.
	chart := MRChart new.
	chart addPlotter: plot.
	(chart addColorBarFor: plot) label: 'z'.
	^ chart
]

{ #category : 'base examples' }
MRContourPlot class >> basePeakAndPitOutlined [
	"The same grid as black contour lines over 14 filled levels, as matplotlib's contourf then contour. The filled levels are the first plotter, the one the Studio sets."

	<baseExample>
	| chart |
	chart := MRChart new.
	chart
		addPlotter: (self instancePeakAndPit
			 levels: 14;
			 yourself);
		addPlotter: (self instancePeakAndPit
			 displayedAsOutlines;
			 color: Color black;
			 lineWidth: 0.75;
			 yourself).
	^ chart
]

{ #category : 'base examples' }
MRContourPlot class >> baseQuickStart [
	"The filled contours of a function of x and y, sampled on a grid: xValues:yValues:function: computes the values."

	<baseExample>
	^ (self
		   xValues: (MRPlotter linspaceFrom: -3 to: 3 count: 61)
		   yValues: (MRPlotter linspaceFrom: -2 to: 2 count: 41)
		   function: [ :x :y | (x squared + y squared) negated exp ])
		  levels: 8;
		  yourself
]

{ #category : 'examples' }
MRContourPlot class >> exampleVariations [
	"Show contours of a grid: filled by a color map with its color bar, outlined over the filled levels, given level values, and one color."

	<example>
	^ self figureOfVariations show: 'Contour variations'
]

{ #category : 'private' }
MRContourPlot class >> figureOfVariations [

	| figure |
	figure := MRFigure rows: 2 columns: 2.
	figure extent: 1000 @ 750.
	figure chartAtRow: 1 column: 1 put: (self basePeakAndPit
		 title: 'filled, viridis';
		 yourself).
	figure chartAtRow: 1 column: 2 put: (self basePeakAndPitOutlined
		 title: 'outlines over 14 filled levels';
		 yourself).
	figure chartAtRow: 2 column: 1 put: (MRChart new
		 addPlotter: (self instancePeakAndPit
			  displayedAsOutlines;
			  levelValues: #( -1.5 -1 -0.5 0 0.5 1 );
			  colorMap: MRInterpolatedPalette rocket;
			  lineWidth: 2;
			  yourself);
		 title: 'levelValues:, rocket outlines';
		 yourself).
	figure chartAtRow: 2 column: 2 put: (MRChart new
		 addPlotter: (self instancePeakAndPit
			  color: (Color r: 0.3 g: 0.45 b: 0.69);
			  yourself);
		 title: 'color:';
		 yourself).
	^ figure
]

{ #category : 'instances' }
MRContourPlot class >> instancePeakAndPit [
	"Answer the contours of a peak at (0, 0) and a deeper pit at (1, 1): matplotlib's contour demo, exp(-x^2-y^2) - exp(-(x-1)^2-(y-1)^2), times 2."

	<sampleInstance>
	| grid |
	grid := MRPlotter linspaceFrom: -3 to: 3 count: 61.
	^ self
		  xValues: grid
		  yValues: (MRPlotter linspaceFrom: -2 to: 2 count: 41)
		  function: [ :x :y | 2 * ((x squared + y squared) negated exp - ((x - 1) squared + (y - 1) squared) negated exp) ]
]

{ #category : 'description' }
MRContourPlot class >> parametersOn: aBuilder [
	"Declare the settings the Studio offers for contour plots."

	(aBuilder choice: #display)
		option: #areas send: #displayedAsAreas;
		option: #outlines send: #displayedAsOutlines;
		default: #areas;
		help: 'Fill the region above each level, or draw the contour lines only.'.
	(aBuilder number: #levels:)
		default: 8;
		minimum: 1;
		maximum: 30;
		step: 1;
		showing: #( 4 16 );
		help: 'Draw this many levels, evenly spread between the smallest and the largest z.'.
	(aBuilder color: #color:)
		showing: { Color black };
		help: 'Draw the levels in this color instead of a color map: the lines in it, the areas from a light tint to it.'.
	(aBuilder number: #lineWidth:)
		default: 1;
		minimum: 0.25;
		maximum: 5;
		step: 0.25;
		showing: #( 2.5 );
		help: 'Set the width of the contour lines, in points.'.
	super parametersOn: aBuilder
]

{ #category : 'instance creation' }
MRContourPlot class >> xValues: someXs yValues: someYs function: aBlock [
	"Answer the contours of aBlock, from x and y to z, on the grid of someXs and someYs."

	^ self xValues: someXs yValues: someYs zValues: (someYs collect: [ :y | someXs collect: [ :x | aBlock value: x value: y ] ])
]

{ #category : 'instance creation' }
MRContourPlot class >> xValues: someXs yValues: someYs zValues: someRows [
	"Answer the contours of the grid: one row of z values per y value, one z value per x value in each row."

	^ self new
		  xValues: someXs yValues: someYs zValues: someRows;
		  yourself
]

{ #category : 'computing' }
MRContourPlot >> automaticLevelValues [
	"Answer my level count of values evenly spread between the smallest and the largest z, ends excluded."

	| all low high |
	all := zValues flatCollect: [ :each | each ].
	all isEmpty ifTrue: [ ^ #(  ) ].
	low := all min.
	high := all max.
	^ (1 to: levelCount) collect: [ :k | low + ((high - low) * k / (levelCount + 1)) ]
]

{ #category : 'options' }
MRContourPlot >> automaticLevels [
	"Choose the levels from their count again (see levels:), the default."

	givenLevels := #(  ).
	self refresh
]

{ #category : 'accessing - style' }
MRContourPlot >> color [
	"Answer my color, or the one my chart gave me."

	color ifNotNil: [ ^ color ].
	^ defaultColors
		ifNil: [ self paletteColorAt: 1 ]
		ifNotNil: [ :colors | colors first ]
]

{ #category : 'accessing - style' }
MRContourPlot >> color: aColor [
	"Draw every level in aColor when outlined, and the filled levels from white to aColor, instead of my color map."

	color := aColor.
	isMapped := false.
	self refresh
]

{ #category : 'accessing - style' }
MRContourPlot >> colorMap: aPaletteOrBlock [
	"Color the levels by a color map: a `MRInterpolatedPalette` (viridis by default) or a block from a fraction between 0 and 1 to a color."

	colorScale colorMap: aPaletteOrBlock.
	isMapped := true.
	self refresh
]

{ #category : 'accessing - style' }
MRContourPlot >> colorScale [
	"Answer what maps the levels to colors."

	^ colorScale
]

{ #category : 'private - computing' }
MRContourPlot >> compute [
	"Choose my levels, and fit my color scale to them and to the lowest z, the color of the grid under them."

	| all |
	levels := givenLevels isEmpty
		ifTrue: [ self automaticLevelValues ]
		ifFalse: [ givenLevels ].
	all := zValues flatCollect: [ :each | each ].
	all isEmpty ifFalse: [ colorScale fitTo: levels , { all min } ]
]

{ #category : 'options' }
MRContourPlot >> displayedAsAreas [
	"Fill the region above each level, the higher levels over the lower ones, as matplotlib's contourf; the default. As MRDensityPlot>>displayedAsAreas."

	isFilled := true.
	self refresh
]

{ #category : 'options' }
MRContourPlot >> displayedAsOutlines [
	"Draw the contour lines only, as matplotlib's contour."

	isFilled := false.
	self refresh
]

{ #category : 'testing' }
MRContourPlot >> fillsBelowLowestLevel [
	"Answer whether, filled, I paint the grid under the lowest level too, as matplotlib's contourf."

	^ true
]

{ #category : 'private' }
MRContourPlot >> gridBounds [

	^ xValues first @ yValues first corner: xValues last @ yValues last
]

{ #category : 'initialization' }
MRContourPlot >> initialize [

	super initialize.
	xValues := #(  ).
	yValues := #(  ).
	zValues := #(  ).
	levelCount := 8.
	givenLevels := #(  ).
	levels := #(  ).
	isFilled := true.
	isMapped := true.
	colorScale := MRColorScale new.
	lineWidth := 1
]

{ #category : 'testing' }
MRContourPlot >> isFilled [

	^ isFilled
]

{ #category : 'axes' }
MRContourPlot >> legendEntries [
	"Answer my label and a swatch of my color, when I have a label."

	label ifNil: [ ^ #(  ) ].
	^ { label asString -> (BlElement new
		extent: 20 @ (isFilled ifTrue: [ 10 ] ifFalse: [ 2 ]);
		background: (self paintOf: self color);
		yourself) }
]

{ #category : 'accessing - style' }
MRContourPlot >> levelColorAt: anIndex [
	"Answer the color of a level, 0 being the grid under the lowest one: from my color map, or, with one color, that color for the lines and a ramp from a light tint to it for the areas, the higher levels the darker."

	| value |
	isMapped ifTrue: [
		value := anIndex = 0
			ifTrue: [ (zValues flatCollect: [ :each | each ]) min ]
			ifFalse: [ levels at: anIndex ].
		^ colorScale colorFor: value ].
	isFilled ifFalse: [ ^ self color ].
	^ self color mixed: 0.1 + (0.9 * anIndex / levels size) with: Color white
]

{ #category : 'options' }
MRContourPlot >> levelValues: someNumbers [
	"Draw the contours of these values of z."

	givenLevels := someNumbers asSortedCollection asArray.
	self refresh
]

{ #category : 'accessing' }
MRContourPlot >> levels [
	"Answer the values of z whose contours I draw, increasing."

	^ levels
]

{ #category : 'options' }
MRContourPlot >> levels: anInteger [
	"Draw anInteger levels, evenly spread between the smallest and the largest z, ends excluded (8 by default)."

	levelCount := anInteger.
	givenLevels := #(  ).
	self refresh
]

{ #category : 'accessing - style' }
MRContourPlot >> lineWidth [

	^ lineWidth
]

{ #category : 'accessing - style' }
MRContourPlot >> lineWidth: aNumberOfPoints [
	"Set the width of the contour lines, in points (1 by default)."

	lineWidth := aNumberOfPoints.
	self refresh
]

{ #category : 'private' }
MRContourPlot >> newBase [
	"Answer the grid in the color below the lowest level."

	| base |
	base := MRContourPatch new
		plotter: self;
		dataset: 1;
		level: (zValues flatCollect: [ :each | each ]) min;
		rings: { self gridBounds corners };
		gridBounds: self gridBounds;
		yourself.
	base background: (self paintOf: (self levelColorAt: 0)).
	^ base
]

{ #category : 'private' }
MRContourPlot >> newContourAt: anIndex rings: someRings [

	| contour levelColor |
	levelColor := self paintOf: (self levelColorAt: anIndex).
	contour := MRContourPatch new
		plotter: self;
		dataset: 1;
		level: (levels at: anIndex);
		rings: someRings;
		gridBounds: self gridBounds;
		yourself.
	isFilled
		ifTrue: [ contour background: levelColor ]
		ifFalse: [
			contour
				beOutline;
				border: (BlBorder paint: levelColor width: lineWidth * self class pixelsPerPoint) ].
	patchHandlers do: [ :each | self addHandler: each to: contour ].
	^ contour
]

{ #category : 'private - computing' }
MRContourPlot >> newPatches [
	"Answer one patch per level with a contour, from the lowest: the higher filled levels cover the lower ones. Filled, the grid under them takes the color of its lowest values, as matplotlib's contourf."

	| finder contours |
	(xValues size < 2 or: [ yValues size < 2 ]) ifTrue: [ ^ #(  ) ].
	finder := MRContourFinder new xValues: xValues yValues: yValues zValues: zValues; yourself.
	contours := (1 to: levels size)
		collect: [ :index | self newContourAt: index rings: (finder ringsAt: (levels at: index)) ]
		thenSelect: [ :each | each rings isNotEmpty ].
	(isFilled and: [ self fillsBelowLowestLevel ]) ifTrue: [ ^ { self newBase } , contours ].
	^ contours
]

{ #category : 'axes' }
MRContourPlot >> showsNumbersByColors [
	"Answer whether my colors tell the levels, by my color map: I can then have a color bar."

	^ isMapped
]

{ #category : 'accessing - data' }
MRContourPlot >> xValues [

	^ xValues
]

{ #category : 'accessing - data' }
MRContourPlot >> xValues: someXs yValues: someYs zValues: someRows [
	"Set the grid: one row of z values per y value, one z value per x value in each row, as matplotlib's contour(X, Y, Z)."

	xValues := someXs asArray.
	yValues := someYs asArray.
	zValues := someRows collect: [ :each | each asArray ] as: Array.
	self refresh
]

{ #category : 'accessing - data' }
MRContourPlot >> yValues [

	^ yValues
]

{ #category : 'accessing - data' }
MRContourPlot >> zValues [

	^ zValues
]
