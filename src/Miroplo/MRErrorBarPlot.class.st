"
I am a line plot with error bars, in a `MRChart`: around each point, a bar on y (`yErrors:`), on x (`xErrors:`) or both shows the uncertainty of the measure. As a `MRLinePlot`, I draw the points with my line and markers (`color:`, `marker:`, `lineStyleDashed`, ...; `hideLine` and `hideMarkers` draw only the bars). The bars can end with caps (`capSize:`), and a value can be marked as a limit, which draws its bar on one side only with an arrow (`lowerLimits:`, `upperLimits:`, `xLowerLimits:`, `xUpperLimits:`).

## Examples

```
MRErrorBarPlot examplePlotType.
MRErrorBarPlot exampleErrorBarFunction.
MRErrorBarPlot exampleErrorBarFeatures.
MRErrorBarPlot exampleLimits.
MRErrorBarPlot exampleSubsample.
MRErrorBarPlot exampleInteraction.
MRErrorBarPlotSeabornExamples examplePenguinsDodged
```

## Design Rationale

- I am a `MRLinePlot` rather than a plotter holding one: the points keep all the settings, the line style, the markers and the legend of a line plot, and I only add the bars.
- An error is a number for every point or one number per point; `yLowerErrors:upperErrors:` and `xLowerErrors:upperErrors:` give different errors below and above the points. I keep them as a pair, the lower then the upper errors, so symmetric errors are a pair of the same value. They are lengths, never negative. `noYErrors` removes the bars on y.
- A lower limit means the true value is above the point: its bar goes only up and ends with an arrow pointing up (`caret:`); an upper limit is the opposite. Limits are booleans for all points or one per point.
- The bars, caps and arrows take the color and width of my line unless `errorColor:` and `errorLineWidth:` are given, and are drawn below my line and markers unless `barsAboveLine` (`barsBelowLine` is the default). Caps and arrows are 1 point thick (`capLineWidth:`).
- With many points, `errorEvery:` draws one bar in n, and `errorEvery:startingAt:` shifts them so that two series sharing x values do not hide each other's bars.

## Usage

1. `MRLinePlot class>>xValues:yValues:` creates me with my points, `yErrors:` and `xErrors:` give my errors, and `MRChart>>addPlotter:` adds me to a chart, as `MRErrorBarPlot class>>exampleLimits` does with four series; see `MRPlotter` for the rest of the life cycle.
2. Each setter rebuilds my patches: `barPatches` (`MRPolygonPatch`es whose `dataset` is the index of their point) and `capPatches` (`MRMarkerPatch`es for caps and arrows), then those of my line.
3. My legend entry is the swatch of my line crossed by an error bar.

## Implementation Notes

- My patches are the x bars then the y bars, then the caps: at both ends of the bars that are not limits, then the arrows of the lower limits, then those of the upper limits, each followed by a cap on its point when I have caps.
- Arrows are open markers whose base is at the end of the bar, so they point away from it.
- I have one slot and setter per option, hence many slots.

## Invariants and Assumptions

- Errors and limit collections have one value per point; errors are checked each time I am rebuilt.
"
Class {
	#name : 'MRErrorBarPlot',
	#superclass : 'MRLinePlot',
	#instVars : [
		'errorColor',
		'errorLineWidth',
		'capSize',
		'errorStep',
		'errorStart',
		'lowerLimits',
		'upperLimits',
		'xLowerLimits',
		'xUpperLimits',
		'barPatches',
		'capPatches',
		'xErrors',
		'yErrors',
		'capLineWidth',
		'areBarsAbove'
	],
	#category : 'Miroplo-ErrorBar',
	#package : 'Miroplo',
	#tag : 'ErrorBar'
}

{ #category : 'examples' }
MRErrorBarPlot class >> baseAsymmetricErrors [
	"A decaying curve of circles whose errors on x are smaller on the left."

	<baseExample>
	^ self instanceAsymmetricErrors
]

{ #category : 'examples' }
MRErrorBarPlot class >> baseDecay [
	"A decaying curve with the same errors on every point, on x and on y."

	<baseExample>
	^ self instanceSameErrors
]

{ #category : 'examples' }
MRErrorBarPlot class >> baseMeasures [
	"Five measures drawn as circles with error bars and caps."

	<baseExample>
	^ self instanceMeasures
]

{ #category : 'base examples' }
MRErrorBarPlot class >> baseQuickStart [
	"Five measures with their errors, as circles with capped bars and no line."

	<baseExample>
	^ (self xValues: #( 1 2 3 4 5 ) yValues: #( 2.1 3.4 2.9 4.6 5.2 ))
		  yErrors: #( 0.3 0.5 0.4 0.6 0.3 );
		  marker: MRMarker circle;
		  hideLine;
		  capSize: 4;
		  yourself
]

{ #category : 'markers' }
MRErrorBarPlot class >> caret: aSymbol [
	"Answer the arrow drawn at the end of the error bar of a limit, pointing #up, #down, #left or #right, with its base on the end of the bar."

	| up directions |
	up := {
		      (-0.5 @ 0).
		      (0 @ 0.75).
		      (0.5 @ 0) }.
	directions := Dictionary new
		              at: #up put: up;
		              at: #down put: (up collect: [ :each | each x @ each y negated ]);
		              at: #right put: (up collect: [ :each | each y @ each x ]);
		              at: #left put: (up collect: [ :each | each y negated @ each x ]);
		              yourself.
	^ MRMarker kind: #lines vertices: (directions at: aSymbol ifAbsent: [ ^ self error: 'Unknown caret: ' , aSymbol printString ])
]

{ #category : 'private - demo' }
MRErrorBarPlot class >> decayCurve [
	"Answer the points of exp(-x) at the x of the gallery error bar demos, without errors yet."

	^ self xValues: self decayX yValues: (self decayX collect: [ :each | each negated exp ])
]

{ #category : 'private - demo' }
MRErrorBarPlot class >> decayErrors [
	"Answer the errors of the gallery error bar features demo, growing with x."

	^ self decayX collect: [ :each | 0.2 * each + 0.1 ]
]

{ #category : 'private - demo' }
MRErrorBarPlot class >> decayX [
	"Answer the x of the gallery error bar demos: 0.1 to 4 by 0.5."

	^ self arangeFrom: 0.1 to: 4 by: 0.5
]

{ #category : 'private - demo' }
MRErrorBarPlot class >> demoMeasureErrors [
	"Answer the errors of the five measures of the measure demos."

	^ #( 0.3 0.5 0.4 0.6 0.3 )
]

{ #category : 'private - demo' }
MRErrorBarPlot class >> demoMeasures [
	"Answer the five measures of the measure demos."

	^ #( 2.1 3.4 3.0 4.6 5.2 )
]

{ #category : 'examples' }
MRErrorBarPlot class >> exampleErrorBarFeatures [
	"Reproduce the gallery 'Different ways of specifying error bars': symmetric errors varying with x, then asymmetric x errors on a log scale."

	<example>
	| figure |
	figure := MRFigure rows: 2 columns: 1.
	figure extent: 640 @ 640.
	figure
		chartAtRow: 1 column: 1 put: (MRChart new
			 addPlotter: self instanceSymmetricErrors;
			 title: 'variable, symmetric error';
			 yourself);
		chartAtRow: 2 column: 1 put: (MRChart new
			 addPlotter: self instanceAsymmetricErrors;
			 title: 'variable, asymmetric error';
			 yScale: #log;
			 yourself).
	^ figure show: 'errorbar_features'
]

{ #category : 'examples' }
MRErrorBarPlot class >> exampleErrorBarFunction [
	"Reproduce the gallery 'Errorbar function': the same errors on every point."

	<example>
	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	chart
		addPlotter: self instanceSameErrors;
		title: 'Simplest errorbars, 0.2 in x, 0.4 in y'.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'errorbar'
]

{ #category : 'examples' }
MRErrorBarPlot class >> exampleInteraction [
	"Interaction handlers on error bars: hover a bar to thicken it, click it to see its measure in the title."

	<example>
	| figure chart errorBar |
	figure := MRFigure new.
	chart := MRChart new.
	chart title: 'Click an error bar'.
	errorBar := chart addPlotter: self instanceMeasures.
	errorBar
		whenPatch: BlMouseEnterEvent
		do: [ :event :patch |
			(errorBar barPatches includes: patch) ifTrue: [ patch border: (BlBorder paint: patch border paint width: 5) ] ];
		whenPatch: BlMouseLeaveEvent
		do: [ :event :patch |
			(errorBar barPatches includes: patch) ifTrue: [ patch border: (BlBorder paint: patch border paint width: 2) ] ];
		whenPatch: BlClickEvent do: [ :event :patch |
			(errorBar barPatches includes: patch) ifTrue: [
				chart title: ('measure {1}: {2} ± {3}' format: {
					 patch dataset.
					 (self demoMeasures at: patch dataset).
					 (self demoMeasureErrors at: patch dataset) }) ] ].
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'Error bar interaction'
]

{ #category : 'examples' }
MRErrorBarPlot class >> exampleLimits [
	"Reproduce the gallery 'Including upper and lower limits in error bars': limits on all points, on both sides, or on some points only."

	<example>
	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	chart
		addPlotter: self instanceBothLimits;
		addPlotter: self instanceUpperLimits;
		addPlotter: self instanceUpperAndLowerLimits;
		addPlotter: self instanceAlternateLimits;
		legend.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'errorbar_limits_simple'
]

{ #category : 'examples' }
MRErrorBarPlot class >> examplePlotType [
	"Reproduce the plot type errorbar(x, y, yerr, xerr): three circles with error bars in a chart of fixed limits and ticks."

	<example>
	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	chart addPlotter: self instanceThreeCircles.
	chart
		xLimits: #( 0 8 );
		xTicks: (1 to: 7);
		yLimits: #( 0 8 );
		yTicks: (1 to: 7).
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'errorbar(x, y, yerr, xerr)'
]

{ #category : 'examples' }
MRErrorBarPlot class >> exampleSubsample [
	"Reproduce the gallery 'Errorbar subsampling': all error bars, one in six, then the second series shifted by three points."

	<example>
	| figure |
	figure := MRFigure rows: 1 columns: 3.
	figure extent: 1000 @ 360.
	figure
		chartAtRow: 1 column: 1 put: (MRChart new
			 addPlotter: self instanceFastDecay;
			 addPlotter: self instanceSlowDecay;
			 title: 'all errorbars';
			 yourself);
		chartAtRow: 1 column: 2 put: (MRChart new
			 addPlotter: self instanceFastDecayEverySixth;
			 addPlotter: self instanceSlowDecayEverySixth;
			 title: 'only every 6th errorbar';
			 yourself);
		chartAtRow: 1 column: 3 put: (MRChart new
			 addPlotter: self instanceFastDecayEverySixth;
			 addPlotter: self instanceSlowDecayEverySixthShifted;
			 title: 'second series shifted by 3';
			 yourself).
	^ figure show: 'errorbar_subsample'
]

{ #category : 'private - demo' }
MRErrorBarPlot class >> fastDecaySeries [
	"Answer the first series of the gallery subsampling demo: exp(-x) with errors growing as the square root of x."

	| x |
	x := self subsampleX.
	^ (self xValues: x yValues: (x collect: [ :each | each negated exp ]))
		  yErrors: (x collect: [ :each | 0.1 * each sqrt + 0.1 ]);
		  yourself
]

{ #category : 'instances' }
MRErrorBarPlot class >> instanceAlternateLimits [
	"Gallery: Including upper and lower limits in error bars (errorbar_limits_simple), fourth series: odd points are upper limits and even points lower limits."

	<sampleInstance>
	^ (self limitSeriesShiftedBy: 0)
		  upperLimits: ((1 to: 10) collect: [ :each | each odd ]);
		  lowerLimits: ((1 to: 10) collect: [ :each | each even ]);
		  label: 'subsets of upperLimits and lowerLimits';
		  yourself
]

{ #category : 'instances' }
MRErrorBarPlot class >> instanceAsymmetricErrors [
	"Gallery: Different ways of specifying error bars (errorbar_features), second chart: errors on x, smaller on the left (see `MRErrorBarPlot>>xLowerErrors:upperErrors:`)."

	<sampleInstance>
	^ self decayCurve
		  xLowerErrors: (self decayErrors collect: [ :each | each * 0.4 ]) upperErrors: self decayErrors;
		  marker: MRMarker circle;
		  hideLine;
		  yourself
]

{ #category : 'instances' }
MRErrorBarPlot class >> instanceBothLimits [
	"Gallery: Including upper and lower limits in error bars (errorbar_limits_simple), first series: error bars on both sides, the default."

	<sampleInstance>
	^ (self limitSeriesShiftedBy: 3)
		  label: 'both limits (default)';
		  yourself
]

{ #category : 'instances' }
MRErrorBarPlot class >> instanceFastDecay [
	"Gallery: Errorbar subsampling (errorbar_subsample), first series with all its error bars."

	<sampleInstance>
	^ self fastDecaySeries
]

{ #category : 'instances' }
MRErrorBarPlot class >> instanceFastDecayEverySixth [
	"Gallery: Errorbar subsampling (errorbar_subsample), first series with one error bar in six (see `MRErrorBarPlot>>errorEvery:`)."

	<sampleInstance>
	^ self fastDecaySeries
		  errorEvery: 6;
		  yourself
]

{ #category : 'instances' }
MRErrorBarPlot class >> instanceMeasures [
	"Answer five measures drawn as circles with error bars and caps."

	<sampleInstance>
	^ (self xValues: (1 to: 5) yValues: self demoMeasures)
		  yErrors: self demoMeasureErrors;
		  marker: MRMarker circle;
		  hideLine;
		  capSize: 4;
		  yourself
]

{ #category : 'instances' }
MRErrorBarPlot class >> instanceSameErrors [
	"Gallery: Errorbar function (errorbar): the same errors on every point, 0.2 in x and 0.4 in y."

	<sampleInstance>
	^ self decayCurve
		  xErrors: 0.2;
		  yErrors: 0.4;
		  yourself
]

{ #category : 'instances' }
MRErrorBarPlot class >> instanceSlowDecay [
	"Gallery: Errorbar subsampling (errorbar_subsample), second series with all its error bars."

	<sampleInstance>
	^ self slowDecaySeries
]

{ #category : 'instances' }
MRErrorBarPlot class >> instanceSlowDecayEverySixth [
	"Gallery: Errorbar subsampling (errorbar_subsample), second series with one error bar in six."

	<sampleInstance>
	^ self slowDecaySeries
		  errorEvery: 6;
		  yourself
]

{ #category : 'instances' }
MRErrorBarPlot class >> instanceSlowDecayEverySixthShifted [
	"Gallery: Errorbar subsampling (errorbar_subsample), second series with one error bar in six from the fourth point, so that its bars fall between those of the first series (see `MRErrorBarPlot>>errorEvery:startingAt:`)."

	<sampleInstance>
	^ self slowDecaySeries
		  errorEvery: 6 startingAt: 4;
		  yourself
]

{ #category : 'instances' }
MRErrorBarPlot class >> instanceSymmetricErrors [
	"Gallery: Different ways of specifying error bars (errorbar_features), first chart: errors on y growing with x, the same below and above each point."

	<sampleInstance>
	^ self decayCurve
		  yErrors: self decayErrors;
		  marker: MRMarker circle;
		  yourself
]

{ #category : 'instances' }
MRErrorBarPlot class >> instanceThreeCircles [
	"Plot types: errorbar(x, y, yerr, xerr), three circles with 2 point wide error bars and caps."

	<sampleInstance>
	^ (self xValues: #( 2 4 6 ) yValues: #( 3.6 5 4.2 ))
		  yErrors: #( 0.9 1.2 0.5 );
		  marker: MRMarker circle;
		  hideLine;
		  lineWidth: 2;
		  capSize: 6;
		  yourself
]

{ #category : 'instances' }
MRErrorBarPlot class >> instanceUpperAndLowerLimits [
	"Gallery: Including upper and lower limits in error bars (errorbar_limits_simple), third series: every point is both an upper and a lower limit."

	<sampleInstance>
	^ (self limitSeriesShiftedBy: 1)
		  upperLimits: true;
		  lowerLimits: true;
		  label: 'upperLimits: true, lowerLimits: true';
		  yourself
]

{ #category : 'instances' }
MRErrorBarPlot class >> instanceUpperLimits [
	"Gallery: Including upper and lower limits in error bars (errorbar_limits_simple), second series: every point is an upper limit, drawn as an arrow down (see `MRErrorBarPlot>>upperLimits:`)."

	<sampleInstance>
	^ (self limitSeriesShiftedBy: 2)
		  upperLimits: true;
		  label: 'upperLimits: true';
		  yourself
]

{ #category : 'private - demo' }
MRErrorBarPlot class >> limitSeriesShiftedBy: aNumber [
	"Answer the series of the gallery limits demo shifted up by aNumber: ten points of a sine with errors from 0.05 to 0.2."

	| x |
	x := 0 to: 9.
	^ (self xValues: x yValues: (x collect: [ :each | (each / 20 * Float pi) sin * 2.5 + aNumber ]))
		  yErrors: (self linspaceFrom: 0.05 to: 0.2 count: 10);
		  yourself
]

{ #category : 'description' }
MRErrorBarPlot class >> parametersOn: aBuilder [
	"Declare the settings the Studio offers for error bars, then those of line plots."

	(aBuilder choice: #bars)
		option: #below send: #barsBelowLine;
		option: #above send: #barsAboveLine;
		default: #below;
		help: 'Draw the error bars below the line and markers, or above them.'.
	(aBuilder number: #capSize:)
		default: 0;
		minimum: 0;
		maximum: 20;
		step: 1;
		showing: #( 0 6 );
		help: 'Set the length of the caps at the ends of the error bars in points, on each side of the bar; 0 draws no cap.'.
	(aBuilder number: #capLineWidth:)
		default: 1;
		minimum: 0;
		maximum: 10;
		step: 0.5;
		showing: #( 1 3 );
		help: 'Set the width of the lines of the caps and limit arrows, in points.'.
	(aBuilder number: #errorLineWidth:)
		default: 1.5;
		minimum: 0;
		maximum: 10;
		step: 0.5;
		showing: #( 0.5 3 );
		help: 'Set the width of the error bars, in points (the width of the line by default).'.
	(aBuilder color: #errorColor:)
		showing: { Color red };
		help: 'Draw the error bars and the caps in this color (the color of the line by default).'.
	(aBuilder number: #errorEvery:)
		default: 1;
		minimum: 1;
		maximum: 10;
		step: 1;
		showing: #( 2 );
		help: 'Draw the error bars of one point in this many only.'.
	super parametersOn: aBuilder
]

{ #category : 'private - demo' }
MRErrorBarPlot class >> slowDecaySeries [
	"Answer the second series of the gallery subsampling demo: exp(-x/2) with errors growing as the square root of x/2."

	| x |
	x := self subsampleX.
	^ (self xValues: x yValues: (x collect: [ :each | (each / -2) exp ]))
		  yErrors: (x collect: [ :each | 0.1 * (each / 2) sqrt + 0.1 ]);
		  yourself
]

{ #category : 'private - demo' }
MRErrorBarPlot class >> subsampleX [
	"Answer the x of the gallery subsampling demo: 0.1 to 4 by 0.1."

	^ self arangeFrom: 0.1 to: 4 by: 0.1
]

{ #category : 'private - patches' }
MRErrorBarPlot >> addCapsOf: someEnds on: anAxis lowers: someLowerIndices uppers: someUpperIndices [
	"Add the caps of the error bars whose ends are someEnds (index -> ends): at both ends of the bars that are not limits, then the arrows of the lower limits at their upper end and those of the upper limits at their lower end."

	| cap free |
	cap := self capOn: anAxis.
	free := someEnds reject: [ :each | (someLowerIndices includes: each key) or: [ someUpperIndices includes: each key ] ].
	capSize > 0 ifTrue: [
		#( 1 2 ) do: [ :end | capPatches addAll: (free collect: [ :each | self newCap: cap at: (each value at: end) index: each key ]) ] ].
	self
		addLimitsOf: (someEnds select: [ :each | someLowerIndices includes: each key ])
		at: 2
		arrow: (self arrowsOn: anAxis) first
		cap: cap.
	self
		addLimitsOf: (someEnds select: [ :each | someUpperIndices includes: each key ])
		at: 1
		arrow: (self arrowsOn: anAxis) last
		cap: cap
]

{ #category : 'private - patches' }
MRErrorBarPlot >> addErrorsOn: anAxis [
	"Add the error bars on anAxis (#x or #y) of the points to draw, then their caps. The bar of a lower limit goes only up from its point, the bar of an upper limit only down."

	| errors lowers uppers ends |
	errors := self errorsOf: (self errorOn: anAxis) named: anAxis , 'Errors'.
	errors ifNil: [ ^ self ].
	lowers := self limitIndicesOf: (self lowerLimitsOn: anAxis).
	uppers := self limitIndicesOf: (self upperLimitsOn: anAxis).
	lowers do: [ :each |
		errors at: each put: {
			0.
			(errors at: each) last } ].
	uppers do: [ :each |
		errors at: each put: {
			(errors at: each) first.
			0 } ].
	ends := self errorIndices collect: [ :each | each -> (self endsOf: each on: anAxis errors: (errors at: each)) ].
	barPatches addAll: (ends collect: [ :each | self newBarFrom: each value first to: each value last index: each key ]).
	self
		addCapsOf: ends
		on: anAxis
		lowers: lowers
		uppers: uppers
]

{ #category : 'private - patches' }
MRErrorBarPlot >> addLimitsOf: someEnds at: anEndIndex arrow: aDirection cap: aMarker [
	"Add an arrow pointing to aDirection at one end (1 for the lower one, 2 for the upper one) of the error bars of limits someEnds (index -> ends), and a cap on their points when I have caps."

	| arrow |
	arrow := self class caret: aDirection.
	capPatches addAll: (someEnds collect: [ :each | self newCap: arrow at: (each value at: anEndIndex) index: each key ]).
	capSize > 0 ifTrue: [
		capPatches addAll: (someEnds collect: [ :each | self newCap: aMarker at: (points at: each key) index: each key ]) ]
]

{ #category : 'accessing' }
MRErrorBarPlot >> areBarsAbove [

	^ areBarsAbove
]

{ #category : 'private - computing' }
MRErrorBarPlot >> arrowsOn: anAxis [
	"Answer the directions of the arrows of the lower and of the upper limits on anAxis."

	^ anAxis = #y
		  ifTrue: [ #( #up #down ) ]
		  ifFalse: [ #( #right #left ) ]
]

{ #category : 'accessing' }
MRErrorBarPlot >> barPatches [

	^ barPatches
]

{ #category : 'options' }
MRErrorBarPlot >> barsAboveLine [
	"Draw the error bars above my line and markers."

	areBarsAbove := true.
	self refresh
]

{ #category : 'options' }
MRErrorBarPlot >> barsBelowLine [
	"Draw the error bars below my line and markers, the default."

	areBarsAbove := false.
	self refresh
]

{ #category : 'accessing' }
MRErrorBarPlot >> capLineWidth [
	"Answer the width of the lines of the caps and limit arrows, in points: 1 unless set."

	^ capLineWidth ifNil: [ 1 ]
]

{ #category : 'accessing' }
MRErrorBarPlot >> capLineWidth: aNumberOfPoints [
	"Set the width of the lines of the caps and limit arrows in points (1 by default)."

	capLineWidth := aNumberOfPoints.
	self refresh
]

{ #category : 'private - computing' }
MRErrorBarPlot >> capOn: anAxis [
	"Answer the marker of the caps of the error bars on anAxis: across the bars."

	^ anAxis = #y
		  ifTrue: [ MRMarker horizontalLine ]
		  ifFalse: [ MRMarker verticalLine ]
]

{ #category : 'accessing' }
MRErrorBarPlot >> capPatches [

	^ capPatches
]

{ #category : 'accessing' }
MRErrorBarPlot >> capSize [

	^ capSize
]

{ #category : 'accessing' }
MRErrorBarPlot >> capSize: aNumberOfPoints [
	"Set the length of the caps at the ends of the error bars in points, on each side of the bar (0, no caps, by default)."

	capSize := aNumberOfPoints.
	self refresh
]

{ #category : 'private - computing' }
MRErrorBarPlot >> compute [
	"Compute my points, and check my errors."

	super compute.
	self errorsOf: xErrors named: 'xErrors'.
	self errorsOf: yErrors named: 'yErrors'
]

{ #category : 'private - computing' }
MRErrorBarPlot >> endsOf: anIndex on: anAxis errors: aPair [
	"Answer the two ends of the error bar of the point anIndex on anAxis, aPair holding its lower and upper errors."

	| point value |
	point := points at: anIndex.
	value := anAxis = #y
		         ifTrue: [ point y ]
		         ifFalse: [ point x ].
	^ {
		  (self point: anIndex on: anAxis at: value - aPair first).
		  (self point: anIndex on: anAxis at: value + aPair last) }
]

{ #category : 'accessing' }
MRErrorBarPlot >> errorColor [

	^ errorColor
]

{ #category : 'accessing' }
MRErrorBarPlot >> errorColor: aColor [
	"Set the color of the error bars and caps (the color of my line by default)."

	errorColor := aColor.
	self refresh
]

{ #category : 'private - patches' }
MRErrorBarPlot >> errorColorValue [
	"Answer the color of my error bars: the error color, else the color of my line."

	^ errorColor ifNil: [ self lineColor ] ifNotNil: [ self colorOf: errorColor ]
]

{ #category : 'accessing' }
MRErrorBarPlot >> errorEvery: anInteger [
	"Draw the error bars of one point in anInteger only, from the first point."

	self errorEvery: anInteger startingAt: 1
]

{ #category : 'accessing' }
MRErrorBarPlot >> errorEvery: anInteger startingAt: anIndex [
	"Draw the error bars of one point in anInteger only, from the point at anIndex, so that the bars of several series sharing x values do not overlap."

	errorStep := anInteger.
	errorStart := anIndex.
	self refresh
]

{ #category : 'private - computing' }
MRErrorBarPlot >> errorIndices [
	"Answer the indices of the points whose error bars are drawn."

	^ errorStart to: points size by: errorStep
]

{ #category : 'accessing' }
MRErrorBarPlot >> errorLineWidth [
	"Answer the width of the error bars, in points: the width of my line unless set."

	^ errorLineWidth ifNil: [ lineWidth ]
]

{ #category : 'accessing' }
MRErrorBarPlot >> errorLineWidth: aNumberOfPoints [
	"Set the width of the error bars in points (the width of my line by default)."

	errorLineWidth := aNumberOfPoints.
	self refresh
]

{ #category : 'private - computing' }
MRErrorBarPlot >> errorOn: anAxis [

	^ anAxis = #y
		  ifTrue: [ yErrors ]
		  ifFalse: [ xErrors ]
]

{ #category : 'accessing' }
MRErrorBarPlot >> errorStart [

	^ errorStart
]

{ #category : 'accessing' }
MRErrorBarPlot >> errorStep [

	^ errorStep
]

{ #category : 'private - computing' }
MRErrorBarPlot >> errorsOf: anErrorOrNil named: aString [
	"Answer the lower and upper errors of each point, as pairs, or nil when there are none."

	| bounds |
	anErrorOrNil ifNil: [ ^ nil ].
	bounds := self lowersAndUppersOf: anErrorOrNil named: aString.
	(bounds allSatisfy: [ :each | each size = points size ]) ifFalse: [
		^ self error: ('{1} has {2} values for {3} points' format: {
			   aString.
			   bounds first size.
			   points size }) ].
	(bounds first , bounds last anySatisfy: [ :each | each negative ]) ifTrue: [ ^ self error: aString , ' must not be negative' ].
	^ bounds first with: bounds last collect: [ :lower :upper |
		  {
			  lower.
			  upper } ]
]

{ #category : 'initialization' }
MRErrorBarPlot >> initialize [

	super initialize.
	capSize := 0.
	errorStep := 1.
	errorStart := 1.
	areBarsAbove := false.
	barPatches := #(  ).
	capPatches := #(  )
]

{ #category : 'private - computing' }
MRErrorBarPlot >> isLimit: aBooleanOrCollection at: anIndex [

	aBooleanOrCollection ifNil: [ ^ false ].
	^ self setting: aBooleanOrCollection at: anIndex
]

{ #category : 'private - computing' }
MRErrorBarPlot >> limitIndicesOf: aBooleanOrCollection [
	"Answer the indices of the drawn points that aBooleanOrCollection marks as limits."

	^ self errorIndices select: [ :each | self isLimit: aBooleanOrCollection at: each ]
]

{ #category : 'accessing' }
MRErrorBarPlot >> lowerLimits [

	^ lowerLimits
]

{ #category : 'accessing' }
MRErrorBarPlot >> lowerLimits: aBooleanOrCollection [
	"Mark y values as lower limits, all of them or one boolean per point: their error bar goes only up, and ends with an arrow pointing up."

	lowerLimits := aBooleanOrCollection.
	self refresh
]

{ #category : 'private - computing' }
MRErrorBarPlot >> lowerLimitsOn: anAxis [

	^ anAxis = #y
		  ifTrue: [ lowerLimits ]
		  ifFalse: [ xLowerLimits ]
]

{ #category : 'private - computing' }
MRErrorBarPlot >> lowersAndUppersOf: aPair named: aString [
	"Answer the lower errors and the upper errors of aPair, each a number for every point or one number per point, as collections of one error per point."

	^ aPair collect: [ :each |
		  (self isMany: each)
			  ifTrue: [ each asArray ]
			  ifFalse: [ Array new: points size withAll: each ] ]
]

{ #category : 'private - patches' }
MRErrorBarPlot >> newBarFrom: aPoint to: anotherPoint index: anIndex [
	"Answer the error bar of the point anIndex, between two points in data coordinates."

	| bar |
	bar := MRPolygonPatch new
		       plotter: self;
		       dataset: anIndex;
		       closed: false;
		       dataVertices: {
			       aPoint.
			       anotherPoint };
		       yourself.
	bar border: (self strokeColor: self errorColorValue width: self errorLineWidth style: #solid).
	patchHandlers do: [ :each | self addHandler: each to: bar ].
	^ bar
]

{ #category : 'private - patches' }
MRErrorBarPlot >> newCap: aMarker at: aPoint index: anIndex [
	"Answer a cap or limit arrow of the point anIndex, at aPoint in data coordinates."

	| cap size |
	size := capSize > 0
		        ifTrue: [ 2 * capSize ]
		        ifFalse: [ self class defaultMarkerSize ].
	cap := MRMarkerPatch new
		       plotter: self;
		       index: anIndex;
		       dataPoint: aPoint;
		       area: size squared;
		       marker: aMarker;
		       yourself.
	cap updateShape.
	cap
		background: Color transparent;
		border: (BlBorder paint: self errorColorValue width: (capLineWidth ifNil: [ 1 ]) * self class pixelsPerPoint).
	patchHandlers do: [ :each | self addHandler: each to: cap ].
	^ cap
]

{ #category : 'private - computing' }
MRErrorBarPlot >> newPatches [
	"Answer my error bars and caps, below my line and markers unless my bars are above."

	| line |
	line := super newPatches.
	barPatches := OrderedCollection new.
	capPatches := OrderedCollection new.
	self addErrorsOn: #x.
	self addErrorsOn: #y.
	barPatches := barPatches asArray.
	capPatches := capPatches asArray.
	^ areBarsAbove
		  ifTrue: [ line , barPatches , capPatches ]
		  ifFalse: [ barPatches , capPatches , line ]
]

{ #category : 'private - computing' }
MRErrorBarPlot >> newSwatch [
	"Answer the swatch of my line and marker, crossed by an error bar: vertical when I have y errors, horizontal otherwise."

	| swatch extent |
	swatch := super newSwatch.
	(xErrors isNil and: [ yErrors isNil ]) ifTrue: [ ^ swatch ].
	extent := self class swatchExtent.
	swatch
		addChild: (BlElement new
			 geometry: (yErrors
				  ifNil: [ BlLineGeometry from: 0 @ (extent y / 2) to: extent x @ (extent y / 2) ]
				  ifNotNil: [ BlLineGeometry from: extent x / 2 @ 0 to: extent x / 2 @ extent y ]);
			 border: (self strokeColor: self errorColorValue width: (errorLineWidth ifNil: [ lineWidth ]) style: #solid);
			 extent: extent;
			 yourself)
		at: 1.
	^ swatch
]

{ #category : 'options' }
MRErrorBarPlot >> noYErrors [
	"Draw no error bar on y."

	yErrors := nil.
	self refresh
]

{ #category : 'private - computing' }
MRErrorBarPlot >> point: anIndex on: anAxis at: aValue [
	"Answer the point anIndex moved to aValue on anAxis (#x or #y)."

	| point |
	point := points at: anIndex.
	^ anAxis = #y
		  ifTrue: [ point x @ aValue ]
		  ifFalse: [ aValue @ point y ]
]

{ #category : 'accessing' }
MRErrorBarPlot >> upperLimits [

	^ upperLimits
]

{ #category : 'accessing' }
MRErrorBarPlot >> upperLimits: aBooleanOrCollection [
	"Mark y values as upper limits, all of them or one boolean per point: their error bar goes only down, and ends with an arrow pointing down."

	upperLimits := aBooleanOrCollection.
	self refresh
]

{ #category : 'private - computing' }
MRErrorBarPlot >> upperLimitsOn: anAxis [

	^ anAxis = #y
		  ifTrue: [ upperLimits ]
		  ifFalse: [ xUpperLimits ]
]

{ #category : 'accessing' }
MRErrorBarPlot >> xErrors [
	"Answer the lower and the upper errors on x, each a number or one number per point, or nil."

	^ xErrors
]

{ #category : 'accessing' }
MRErrorBarPlot >> xErrors: aNumberOrCollection [
	"Set the errors on x, the same left and right of each point: a number for every point, or one number per point."

	self xLowerErrors: aNumberOrCollection upperErrors: aNumberOrCollection
]

{ #category : 'accessing' }
MRErrorBarPlot >> xLowerErrors: someLowerErrors upperErrors: someUpperErrors [
	"Set the errors on x left and right of each point: each a number for every point, or one number per point."

	xErrors := {
		           someLowerErrors.
		           someUpperErrors }.
	self refresh
]

{ #category : 'accessing' }
MRErrorBarPlot >> xLowerLimits [

	^ xLowerLimits
]

{ #category : 'accessing' }
MRErrorBarPlot >> xLowerLimits: aBooleanOrCollection [
	"Mark x values as lower limits, all of them or one boolean per point: their error bar goes only right, and ends with an arrow pointing right."

	xLowerLimits := aBooleanOrCollection.
	self refresh
]

{ #category : 'accessing' }
MRErrorBarPlot >> xUpperLimits [

	^ xUpperLimits
]

{ #category : 'accessing' }
MRErrorBarPlot >> xUpperLimits: aBooleanOrCollection [
	"Mark x values as upper limits, all of them or one boolean per point: their error bar goes only left, and ends with an arrow pointing left."

	xUpperLimits := aBooleanOrCollection.
	self refresh
]

{ #category : 'accessing' }
MRErrorBarPlot >> yErrors [
	"Answer the lower and the upper errors on y, each a number or one number per point, or nil."

	^ yErrors
]

{ #category : 'accessing' }
MRErrorBarPlot >> yErrors: aNumberOrCollection [
	"Set the errors on y, the same below and above each point: a number for every point, or one number per point."

	self yLowerErrors: aNumberOrCollection upperErrors: aNumberOrCollection
]

{ #category : 'accessing' }
MRErrorBarPlot >> yLowerErrors: someLowerErrors upperErrors: someUpperErrors [
	"Set the errors on y below and above each point: each a number for every point, or one number per point."

	yErrors := {
		           someLowerErrors.
		           someUpperErrors }.
	self refresh
]
