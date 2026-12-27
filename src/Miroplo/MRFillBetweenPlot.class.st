"
I am the area between two curves of a `MRChart`. Both curves share their x values; `y1` and `y2` give one value per x, or one for all (a horizontal line, 0 by default). I fill one closed `MRPolygonPatch` per region: `where:` selects the x values to fill and splits the area into separate regions, `interpolate:` ends the regions where the curves cross, and `stepsBefore`, `stepsAfter` or `stepsMiddle` draw the curves as steps (`MRStepping`).

## Examples

```
MRFillBetweenPlot examplePlotType.
MRFillBetweenPlot exampleFillBetweenDemo.
MRFillBetweenPlot exampleSelectiveFill.
MRFillBetweenPlot exampleConfidenceBand.
MRFillBetweenPlot exampleFillBetweenX.
MRFillBetweenPlot exampleSteps.
MRFillBetweenPlot exampleInteraction
```

## Design Rationale

- I compute my polygons as follows: for each run of true values of `where`, the polygon starts at the first x on `y2`, goes along `y1`, comes back along `y2`; with `interpolate:` its two ends are the points where `y1 - y2` changes sign, found by linear interpolation; my stepping (`MRNoSteps` by default, see `MRStepping`) turns the x values and the values of each run into the vertices of its curves before.
- I keep the vocabulary of `MRFillBetweenPlot class>>xValues:y1Values:y2Values:` whatever my orientation: `x` is the independent axis, `y1` and `y2` the dependent one. `MRFillBetweenPlot class>>yValues:x1Values:x2Values:` maps its arguments on them.
- Without color, the fill takes the next color of the palette of my chart and has no outline; `color:` sets both the fill and the outline, `faceColor:` only the fill, `edgeColor:` only the outline; `alpha:` makes both transparent; the line style messages of `TMRLineStyled` style the outline.
- Like all patches, my polygons are drawn above the grid.

## Usage

1. `MRFillBetweenPlot class>>xValues:y1Values:` (down to 0), `MRFillBetweenPlot class>>xValues:y1Values:y2Values:`, and their horizontal counterparts `MRFillBetweenPlot class>>yValues:x1Values:` and `MRFillBetweenPlot class>>yValues:x1Values:x2Values:` create me with my data, and `MRChart>>addPlotter:` adds me to a chart (see `MRPlotter`), which gives me one color of its palette.
2. My chart reads my polygons (`patches`) for autoscaling and my `legendEntries` (a filled rectangle).

## Implementation Notes

- I have one slot and setter per argument, hence many slots.
- Not supported yet: hatches, masked or NaN values.
- I take a color of the palette even when `color:` or `faceColor:` is given, because my chart gives it to me before I am configured.

## Invariants and Assumptions

- `y1`, `y2` and `where`, when they are collections, have the size of `x`; `xValues:y1Values:y2Values:` changes the data at once.
"
Class {
	#name : 'MRFillBetweenPlot',
	#superclass : 'MRPlotter',
	#traits : 'TMRLineStyled',
	#classTraits : 'TMRLineStyled classTrait',
	#instVars : [
		'x',
		'y1',
		'y2',
		'where',
		'interpolate',
		'color',
		'faceColor',
		'edgeColor',
		'lineWidth',
		'isHorizontal',
		'stepping',
		'lineStyle',
		'isFilled',
		'edgeAlpha'
	],
	#category : 'Miroplo-Fill',
	#package : 'Miroplo',
	#tag : 'Fill'
}

{ #category : 'base examples' }
MRFillBetweenPlot class >> baseBetweenTwoCurves [
	"The area between two sines."

	<baseExample>
	^ MRFillBetweenPlot xValues: MRFillBetweenPlot demoX y1Values: MRFillBetweenPlot demoY1 y2Values: MRFillBetweenPlot demoY2
]

{ #category : 'base examples' }
MRFillBetweenPlot class >> baseConfidenceBand [
	"A band of plus or minus 0.5 around a line, mostly transparent."

	<baseExample>
	| x |
	x := (0 to: 10) asArray.
	^ (MRFillBetweenPlot xValues: x y1Values: (x collect: [ :each | each / 2 + 1.5 ]) y2Values: (x collect: [ :each | each / 2 + 0.5 ]))
		  alpha: 0.3;
		  yourself
]

{ #category : 'base examples' }
MRFillBetweenPlot class >> baseHorizontalBand [
	"The area between two curves of y, laid along the y axis."

	<baseExample>
	| y |
	y := MRFillBetweenPlot linspaceFrom: 0 to: 2 * Float pi count: 40.
	^ MRFillBetweenPlot yValues: y x1Values: (y collect: [ :each | each sin + 2 ]) x2Values: (y collect: [ :each | each cos / 2 ])
]

{ #category : 'base examples' }
MRFillBetweenPlot class >> baseOutlinedArea [
	"The area under eight points down to 0, outlined in black."

	<baseExample>
	^ (MRFillBetweenPlot xValues: MRFillBetweenPlot stepDemoX y1Values: MRFillBetweenPlot stepDemoY)
		  edgeColor: Color black;
		  yourself
]

{ #category : 'base examples' }
MRFillBetweenPlot class >> basePositiveHumps [
	"A sine filled down to 0 only where it is positive: one region per hump, ending where the sine crosses 0."

	<baseExample>
	| x y |
	x := MRFillBetweenPlot linspaceFrom: 0 to: 4 * Float pi count: 50.
	y := x collect: [ :each | each sin ].
	^ (MRFillBetweenPlot xValues: x y1Values: y)
		  where: (y collect: [ :each | each >= 0 ]);
		  interpolate: true;
		  yourself
]

{ #category : 'base examples' }
MRFillBetweenPlot class >> baseWhereFirstIsHigher [
	"Two crossing curves filled only where the first is above the second, the regions ending where they cross."

	<baseExample>
	| x y1 y2 |
	x := MRFillBetweenPlot linspaceFrom: 0 to: 2 * Float pi count: 60.
	y1 := x collect: [ :each | each sin ].
	y2 := x collect: [ :each | (2 * each) cos / 2 ].
	^ (MRFillBetweenPlot xValues: x y1Values: y1 y2Values: y2)
		  where: (y1 with: y2 collect: [ :a :b | a > b ]);
		  interpolate: true;
		  yourself
]

{ #category : 'private - demo' }
MRFillBetweenPlot class >> confidenceBandOf: someXs and: someYs [
	"Answer the lower and upper curves of the confidence band of the least squares line fitting (someXs, someYs): the fit plus or minus std(x) * sqrt(1/n + (x - mean)^2 / sum((x - mean)^2))."

	| n meanX meanY centered sumSquares slope intercept deviation |
	n := someXs size.
	meanX := someXs sum / n.
	meanY := someYs sum / n.
	centered := someXs collect: [ :each | each - meanX ].
	sumSquares := (centered collect: [ :each | each squared ]) sum.
	slope := (centered with: someYs collect: [ :dx :each | dx * (each - meanY) ]) sum / sumSquares.
	intercept := meanY - (slope * meanX).
	deviation := (sumSquares / n) sqrt.
	^ #( -1 1 ) collect: [ :sign |
		  someXs
			  with: centered
			  collect: [ :each :dx | slope * each + intercept + (sign * deviation * (1 / n + (dx squared / sumSquares)) sqrt) ] ]
]

{ #category : 'private - demo' }
MRFillBetweenPlot class >> confidenceX [
	"Answer the x of the confidence band demo: 0 to 10."

	^ self linspaceFrom: 0 to: 10 count: 11
]

{ #category : 'private - demo' }
MRFillBetweenPlot class >> confidenceY [
	"Answer the measures of the confidence band demo, one per x."

	^ #( 3.9 4.4 10.8 10.3 11.2 13.1 14.1 9.9 13.9 15.1 12.5 )
]

{ #category : 'private - demo' }
MRFillBetweenPlot class >> demoX [
	"Answer the x of the basic usage demo: 0 to 2 by 0.01."

	^ self arangeFrom: 0.0 to: 2 by: 0.01
]

{ #category : 'private - demo' }
MRFillBetweenPlot class >> demoY1 [
	"Answer the first curve of the basic usage demo, a sine of period 1."

	^ self demoX collect: [ :each | (2 * Float pi * each) sin ]
]

{ #category : 'private - demo' }
MRFillBetweenPlot class >> demoY2 [
	"Answer the second curve of the basic usage demo, a sine of period 0.5 and amplitude 0.8."

	^ self demoX collect: [ :each | 0.8 * (4 * Float pi * each) sin ]
]

{ #category : 'examples' }
MRFillBetweenPlot class >> exampleConfidenceBand [
	"Reproduce the confidence band figure of the gallery 'Fill the area between two lines': the linear fit of the measures, its confidence band and the measures."

	<example>
	| figure chart band |
	band := self confidenceBandOf: self confidenceX and: self confidenceY.
	figure := MRFigure new.
	chart := MRChart new.
	chart addPlotter: (MRLinePlot xValues: self confidenceX yValues: (band first with: band last collect: [ :low :high | low + high / 2 ])).
	chart addPlotter: self instanceConfidenceBand.
	(chart addPlotter: ((MRLinePlot xValues: self confidenceX yValues: self confidenceY)
		  marker: MRMarker circle;
		  hideLine;
		  yourself)) color: (chart palette colorAt: 6).
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'fill_between confidence band'
]

{ #category : 'examples' }
MRFillBetweenPlot class >> exampleFillBetweenDemo [
	"Reproduce the basic usage figure of the gallery 'Fill the area between two lines': between y1 and 0, y1 and 1, y1 and y2."

	<example>
	| figure |
	figure := MRFigure rows: 3 columns: 1.
	figure extent: 600 @ 600.
	figure
		chartAtRow: 1 column: 1 put: (MRChart new
			 addPlotter: self instanceDownToZero;
			 title: 'fill between y1 and 0';
			 yourself);
		chartAtRow: 2 column: 1 put: (MRChart new
			 addPlotter: self instanceUpToOne;
			 title: 'fill between y1 and 1';
			 yourself);
		chartAtRow: 3 column: 1 put: (MRChart new
			 addPlotter: self instanceBetweenTwoCurves;
			 title: 'fill between y1 and y2';
			 yourself).
	^ figure show: 'fill_between_demo'
]

{ #category : 'examples' }
MRFillBetweenPlot class >> exampleFillBetweenX [
	"Reproduce the gallery 'Fill the area between two vertical lines' (`MRFillBetweenPlot class>>yValues:x1Values:x2Values:`): between (x1, 0), (x1, 1) and (x1, x2) along y."

	<example>
	| figure |
	figure := MRFigure rows: 1 columns: 3.
	figure extent: 600 @ 600.
	figure
		chartAtRow: 1 column: 1 put: (MRChart new
			 addPlotter: self instanceHorizontalFromZero;
			 title: 'between (x1, 0)';
			 yourself);
		chartAtRow: 1 column: 2 put: (MRChart new
			 addPlotter: self instanceHorizontalToOne;
			 title: 'between (x1, 1)';
			 yourself);
		chartAtRow: 1 column: 3 put: (MRChart new
			 addPlotter: self instanceHorizontalBetweenTwoCurves;
			 title: 'between (x1, x2)';
			 yourself).
	^ figure show: 'fill_betweenx_demo'
]

{ #category : 'examples' }
MRFillBetweenPlot class >> exampleInteraction [
	"Interaction handlers on filled regions: hover a hump to outline it, click it to see its x range in the title."

	<example>
	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	chart title: 'Click a hump'.
	{
		self instancePositiveHumps.
		self instanceNegativeHumps } do: [ :fill |
			chart addPlotter: fill.
			fill
				whenPatch: BlMouseEnterEvent
				do: [ :event :polygon | polygon border: (BlBorder paint: ((MRSequentialPalette greys: 9) colorAt: 9) width: 2) ];
				whenPatch: BlMouseLeaveEvent do: [ :event :polygon | fill paint: polygon ];
				whenPatch: BlClickEvent do: [ :event :polygon |
					chart title: ('from x = {1} to x = {2}' format: {
						 ((polygon dataVertices collect: [ :each | each x ]) min printShowingDecimalPlaces: 2).
						 ((polygon dataVertices collect: [ :each | each x ]) max printShowingDecimalPlaces: 2) }) ] ].
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'Fill interaction'
]

{ #category : 'examples' }
MRFillBetweenPlot class >> examplePlotType [
	"Reproduce the plot type fill_between(x, y1, y2): a band between two noisy lines and the line in its middle, in a chart of fixed limits and ticks, with a grid."

	<example>
	| figure chart curves |
	curves := self noisyBandCurves.
	figure := MRFigure new.
	chart := MRChart new.
	chart addPlotter: self instanceNoisyBand.
	(chart addPlotter: (MRLinePlot xValues: curves first yValues: (curves second with: curves third collect: [ :a :b | a + b / 2 ]))) lineWidth: 2.
	chart
		xLimits: #( 0 8 );
		xTicks: (1 to: 7);
		yLimits: #( 0 8 );
		yTicks: (1 to: 7);
		grid: true.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'fill_between(x, y1, y2)'
]

{ #category : 'examples' }
MRFillBetweenPlot class >> exampleSelectiveFill [
	"Reproduce the selective filling figure of the gallery 'Fill the area between two lines': where y1 > y2 in the first color of the palette, where y1 < y2 in the second, without and with interpolation at the crossing."

	<example>
	| figure |
	figure := MRFigure rows: 2 columns: 1.
	{
		('interpolation=False' -> {
			 self instanceWhereFirstIsHigher.
			 self instanceWhereFirstIsLower }).
		('interpolation=True' -> {
			 self instanceWhereFirstIsHigherInterpolated.
			 self instanceWhereFirstIsLowerInterpolated }) } withIndexDo: [ :each :row |
			| chart |
			chart := MRChart new.
			chart title: each key.
			{
				self selectiveY1.
				self selectiveY2 } do: [ :y |
					chart addPlotter: ((MRLinePlot xValues: self selectiveX yValues: y)
						 marker: MRMarker circle;
						 lineStyleDashed;
						 yourself) ].
			each value do: [ :fill | chart addPlotter: fill ].
			figure chartAtRow: row column: 1 put: chart ].
	^ figure show: 'fill_between where'
]

{ #category : 'examples' }
MRFillBetweenPlot class >> exampleSteps [
	"Show the three step styles of a fill (stepsBefore, stepsAfter and stepsMiddle), with the data points marked."

	<example>
	| figure |
	figure := MRFigure rows: 1 columns: 3.
	figure extent: 900 @ 320.
	{
		('stepsBefore' -> self instanceStepsBefore).
		('stepsAfter' -> self instanceStepsAfter).
		('stepsMiddle' -> self instanceStepsMiddle) } withIndexDo: [ :each :column |
			| chart |
			chart := MRChart new.
			chart addPlotter: each value.
			chart addPlotter: ((MRLinePlot xValues: self stepDemoX yValues: self stepDemoY)
				 marker: MRMarker circle;
				 hideLine;
				 yourself).
			chart title: each key.
			figure chartAtRow: 1 column: column put: chart ].
	^ figure show: 'fill_between step'
]

{ #category : 'private - demo' }
MRFillBetweenPlot class >> humpsWhere: aBlock colorAt: anIndex [
	"Answer the fill of a sine down to 0 where aBlock answers true for its values, interpolated at the crossings, in the color anIndex of the default palette: one polygon per hump."

	| y |
	y := self humpsX collect: [ :each | each sin ].
	^ (self xValues: self humpsX y1Values: y)
		  where: (y collect: aBlock);
		  interpolate: true;
		  color: (MRPalette default colorAt: anIndex);
		  yourself
]

{ #category : 'private - demo' }
MRFillBetweenPlot class >> humpsX [
	"Answer the x of the interaction demo: 200 points over two periods of a sine."

	^ self linspaceFrom: 0 to: 4 * Float pi count: 200
]

{ #category : 'instances' }
MRFillBetweenPlot class >> instanceArea [
	"Answer the area under a sine between 0 and pi."

	<sampleInstance>
	| x |
	x := self linspaceFrom: 0 to: Float pi count: 50.
	^ self xValues: x y1Values: (x collect: [ :each | each sin ])
]

{ #category : 'instances' }
MRFillBetweenPlot class >> instanceBetweenTwoCurves [
	"Gallery: Fill the area between two lines (fill_between_demo), basic usage: the area between two sines."

	<sampleInstance>
	^ self xValues: self demoX y1Values: self demoY1 y2Values: self demoY2
]

{ #category : 'instances' }
MRFillBetweenPlot class >> instanceConfidenceBand [
	"Gallery: Fill the area between two lines (fill_between_demo), confidence bands: the confidence band of the linear fit of the measures, mostly transparent."

	<sampleInstance>
	| band |
	band := self confidenceBandOf: self confidenceX and: self confidenceY.
	^ (self xValues: self confidenceX y1Values: band first y2Values: band last)
		  alpha: 0.2;
		  yourself
]

{ #category : 'instances' }
MRFillBetweenPlot class >> instanceDownToZero [
	"Gallery: Fill the area between two lines (fill_between_demo), basic usage: the area between a sine and 0."

	<sampleInstance>
	^ self xValues: self demoX y1Values: self demoY1
]

{ #category : 'instances' }
MRFillBetweenPlot class >> instanceHorizontalBetweenTwoCurves [
	"Gallery: Fill the area between two vertical lines (fill_betweenx_demo): the area between two sines along y, the second of amplitude 1.2."

	<sampleInstance>
	^ self yValues: self demoX x1Values: self demoY1 x2Values: (self demoX collect: [ :each | 1.2 * (4 * Float pi * each) sin ])
]

{ #category : 'instances' }
MRFillBetweenPlot class >> instanceHorizontalFromZero [
	"Gallery: Fill the area between two vertical lines (fill_betweenx_demo): the area between 0 and a sine along y."

	<sampleInstance>
	^ self yValues: self demoX x1Values: 0 x2Values: self demoY1
]

{ #category : 'instances' }
MRFillBetweenPlot class >> instanceHorizontalToOne [
	"Gallery: Fill the area between two vertical lines (fill_betweenx_demo): the area between a sine along y and 1."

	<sampleInstance>
	^ self yValues: self demoX x1Values: self demoY1 x2Values: 1
]

{ #category : 'instances' }
MRFillBetweenPlot class >> instanceNegativeHumps [
	"Answer a sine filled up to 0 where it is negative, one polygon per hump, in the second color of the palette."

	<sampleInstance>
	^ self humpsWhere: [ :each | each <= 0 ] colorAt: 2
]

{ #category : 'instances' }
MRFillBetweenPlot class >> instanceNoisyBand [
	"Plot types: fill_between(x, y1, y2), a half transparent band without outline between two noisy lines."

	<sampleInstance>
	| curves |
	curves := self noisyBandCurves.
	^ (self xValues: curves first y1Values: curves second y2Values: curves third)
		  alpha: 0.5;
		  lineWidth: 0;
		  yourself
]

{ #category : 'instances' }
MRFillBetweenPlot class >> instancePositiveHumps [
	"Answer a sine filled down to 0 where it is positive, one polygon per hump, in the first color of the palette."

	<sampleInstance>
	^ self humpsWhere: [ :each | each >= 0 ] colorAt: 1
]

{ #category : 'instances' }
MRFillBetweenPlot class >> instanceStepsAfter [
	"Answer a fill whose steps hold each value after its x (see `MRFillBetweenPlot>>stepsAfter`)."

	<sampleInstance>
	^ self stepFill: #stepsAfter
]

{ #category : 'instances' }
MRFillBetweenPlot class >> instanceStepsBefore [
	"Answer a fill whose steps hold each value before its x (see `MRFillBetweenPlot>>stepsBefore`)."

	<sampleInstance>
	^ self stepFill: #stepsBefore
]

{ #category : 'instances' }
MRFillBetweenPlot class >> instanceStepsMiddle [
	"Answer a fill whose steps change halfway between the x (see `MRFillBetweenPlot>>stepsMiddle`)."

	<sampleInstance>
	^ self stepFill: #stepsMiddle
]

{ #category : 'instances' }
MRFillBetweenPlot class >> instanceUpToOne [
	"Gallery: Fill the area between two lines (fill_between_demo), basic usage: the area between a sine and 1."

	<sampleInstance>
	^ self xValues: self demoX y1Values: self demoY1 y2Values: 1
]

{ #category : 'instances' }
MRFillBetweenPlot class >> instanceWhereFirstIsHigher [
	"Gallery: Fill the area between two lines (fill_between_demo), selective filling, first chart: the region where y1 > y2, in the first color of the palette, ending at the last x selected (see `MRFillBetweenPlot>>where:`)."

	<sampleInstance>
	^ self selectiveFillWhere: [ :a :b | a > b ] colorAt: 1 interpolate: false
]

{ #category : 'instances' }
MRFillBetweenPlot class >> instanceWhereFirstIsHigherInterpolated [
	"Gallery: Fill the area between two lines (fill_between_demo), selective filling, second chart: the region where y1 > y2, ending where the curves cross (see `MRFillBetweenPlot>>interpolate:`)."

	<sampleInstance>
	^ self selectiveFillWhere: [ :a :b | a > b ] colorAt: 1 interpolate: true
]

{ #category : 'instances' }
MRFillBetweenPlot class >> instanceWhereFirstIsLower [
	"Gallery: Fill the area between two lines (fill_between_demo), selective filling, first chart: the region where y1 < y2, in the second color of the palette."

	<sampleInstance>
	^ self selectiveFillWhere: [ :a :b | a < b ] colorAt: 2 interpolate: false
]

{ #category : 'instances' }
MRFillBetweenPlot class >> instanceWhereFirstIsLowerInterpolated [
	"Gallery: Fill the area between two lines (fill_between_demo), selective filling, second chart: the region where y1 < y2, starting where the curves cross."

	<sampleInstance>
	^ self selectiveFillWhere: [ :a :b | a < b ] colorAt: 2 interpolate: true
]

{ #category : 'private - demo' }
MRFillBetweenPlot class >> noisyBandCurves [
	"Answer the x, the upper and the lower curves of the plot type demo: two noisy lines over 16 points from 0 to 8."

	| random x |
	random := Random seed: 1.
	x := self linspaceFrom: 0 to: 8 count: 16.
	^ {
		  x.
		  (x collect: [ :each | 3 + (4 * each / 8) + (random next * 0.5) ]).
		  (x collect: [ :each | 1 + (2 * each / 8) + (random next * 0.5) ]) }
]

{ #category : 'description' }
MRFillBetweenPlot class >> parametersOn: aBuilder [

	(aBuilder choice: #shape)
		option: #areas send: #displayedAsAreas;
		option: #outlines send: #displayedAsOutlines;
		default: #areas;
		help: 'Fill the area between the curves, or draw only its outline.'.
	(aBuilder choice: #steps)
		option: #none send: #noSteps;
		option: #before send: #stepsBefore;
		option: #after send: #stepsAfter;
		option: #middle send: #stepsMiddle;
		default: #none;
		baseExample: self class >> #baseOutlinedArea;
		help: 'Join the points by straight lines, or draw steps holding each value before its x, after it, or around it.'.
	(aBuilder choice: #orientation)
		option: #vertical send: #beVertical;
		option: #horizontal send: #beHorizontal;
		default: #vertical;
		help: 'Fill between curves of x, or lay the area along the y axis, between curves of y.'.
	(aBuilder color: #color:)
		showing: {
			Color orange.
			Color gray };
		help:
			'Set the color of the fill and of the outline. Without it, the fill takes the next color of the palette of its chart and has no outline.'.
	(aBuilder color: #faceColor:)
		showing: { Color lightGray };
		help: 'Set the color of the fill only.'.
	(aBuilder color: #edgeColor:)
		showing: { Color black };
		help: 'Set the color of the outline only.'.
	(aBuilder number: #lineWidth:)
		default: 1;
		minimum: 0;
		maximum: 10;
		step: 0.5;
		showing: #( 1 3 );
		baseExample: self class >> #baseOutlinedArea;
		help: 'Set the width of the outline, in points; 0 removes it.'.
	(aBuilder choice: #lineStyle)
		option: #solid send: #lineStyleSolid;
		option: #dashed send: #lineStyleDashed;
		option: #dotted send: #lineStyleDotted;
		option: #dashdot send: #lineStyleDashdot;
		default: #solid;
		baseExample: self class >> #baseOutlinedArea;
		help: 'Draw the outline solid, with dashes, dots, or both.'.
	(aBuilder number: #edgeAlpha:)
		default: 1;
		minimum: 0;
		maximum: 1;
		step: 0.1;
		showing: #( 0.3 1 );
		baseExample: self class >> #baseOutlinedArea;
		help: 'Set the opacity of the outline alone, between 0 and 1. Without it, the outline takes the opacity of the fill.'.
	super parametersOn: aBuilder
]

{ #category : 'private - demo' }
MRFillBetweenPlot class >> selectiveFillWhere: aBlock colorAt: anIndex interpolate: aBoolean [
	"Answer the fill between the two curves of the selective fill demo where aBlock answers true for their values, in the color anIndex of the default palette, half transparent."

	^ (self xValues: self selectiveX y1Values: self selectiveY1 y2Values: self selectiveY2)
		  where: (self selectiveY1 with: self selectiveY2 collect: aBlock);
		  color: (MRPalette default colorAt: anIndex);
		  alpha: 0.3;
		  interpolate: aBoolean;
		  yourself
]

{ #category : 'private - demo' }
MRFillBetweenPlot class >> selectiveX [
	"Answer the x of the selective fill demo."

	^ #( 0 1 2 3 )
]

{ #category : 'private - demo' }
MRFillBetweenPlot class >> selectiveY1 [
	"Answer the first curve of the selective fill demo, high then low."

	^ #( 0.8 0.8 0.2 0.2 )
]

{ #category : 'private - demo' }
MRFillBetweenPlot class >> selectiveY2 [
	"Answer the second curve of the selective fill demo, low then high."

	^ #( 0 0 1 1 )
]

{ #category : 'private - demo' }
MRFillBetweenPlot class >> stepDemoX [
	"Answer the x of the step demo."

	^ 1 to: 8
]

{ #category : 'private - demo' }
MRFillBetweenPlot class >> stepDemoY [
	"Answer the values of the step demo, one per x."

	^ #( 2 4 3 6 5 7 4 6 )
]

{ #category : 'private - demo' }
MRFillBetweenPlot class >> stepFill: aSelector [
	"Answer the fill of the step demo down to 0, drawn as steps by aSelector (#stepsBefore, ...), half transparent."

	^ (self xValues: self stepDemoX y1Values: self stepDemoY)
		  perform: aSelector;
		  alpha: 0.4;
		  yourself
]

{ #category : 'instance creation' }
MRFillBetweenPlot class >> xValues: aCollection y1Values: aCollectionOrNumber [
	"Answer the area between the curve aCollectionOrNumber over aCollection and 0."

	^ self xValues: aCollection y1Values: aCollectionOrNumber y2Values: 0
]

{ #category : 'instance creation' }
MRFillBetweenPlot class >> xValues: aCollection y1Values: aCollectionOrNumber y2Values: anotherCollectionOrNumber [
	"Answer the area between two curves over aCollection, each one value per x or one for all."

	^ self new
		  xValues: aCollection y1Values: aCollectionOrNumber y2Values: anotherCollectionOrNumber;
		  yourself
]

{ #category : 'instance creation' }
MRFillBetweenPlot class >> yValues: aCollection x1Values: aCollectionOrNumber [
	"Answer the area between the curve aCollectionOrNumber over the y values aCollection and 0 (see `MRFillBetweenPlot class>>yValues:x1Values:x2Values:`)."

	^ self yValues: aCollection x1Values: aCollectionOrNumber x2Values: 0
]

{ #category : 'instance creation' }
MRFillBetweenPlot class >> yValues: aCollection x1Values: aCollectionOrNumber x2Values: anotherCollectionOrNumber [
	"Answer the area between two curves over the y values aCollection, the horizontal counterpart of `MRFillBetweenPlot class>>xValues:y1Values:y2Values:`. The fill keeps the vocabulary of `xValues:y1Values:y2Values:`: its x values are the y values, its y1 and y2 values the x1 and x2 values."

	^ self new
		  beHorizontal;
		  xValues: aCollection y1Values: aCollectionOrNumber y2Values: anotherCollectionOrNumber;
		  yourself
]

{ #category : 'options' }
MRFillBetweenPlot >> beHorizontal [
	"Fill between curves of x over y (`MRChart>>fillBetweenY:x1:x2:`), keeping the vocabulary of `MRFillBetweenPlot class>>xValues:y1Values:y2Values:`."

	isHorizontal := true.
	self refresh
]

{ #category : 'options' }
MRFillBetweenPlot >> beVertical [
	"Fill between curves of y over x (`MRChart>>fillBetweenX:y1:y2:`), the default."

	isHorizontal := false.
	self refresh
]

{ #category : 'accessing - style' }
MRFillBetweenPlot >> color [

	^ color
]

{ #category : 'accessing - style' }
MRFillBetweenPlot >> color: aColor [
	"Set the color of the fill and of its outline."

	color := aColor.
	self refresh
]

{ #category : 'private - computing' }
MRFillBetweenPlot >> compute [
	"Check that y1, y2 and where have one value per x."

	{
		(#y1 -> y1).
		(#y2 -> y2).
		(#where -> where) } do: [ :each |
			((self isMany: each value) and: [ each value size ~= x size ]) ifTrue: [
				^ self error: ('{1} has {2} values for {3} x values' format: {
					   each key.
					   each value size.
					   x size }) ] ]
]

{ #category : 'private - computing' }
MRFillBetweenPlot >> crossingBetween: anIndex and: anotherIndex tops: someTops bottoms: someBottoms [
	"Answer the point of the top curve where top - bottom is zero between two neighbor indices, by linear interpolation clamped to them."

	| xs root |
	xs := {
		      (x at: anIndex).
		      (x at: anotherIndex) }.
	root := self
		        linearValueAt: 0
		        positions: {
			        ((someTops at: anIndex) - (someBottoms at: anIndex)).
			        ((someTops at: anotherIndex) - (someBottoms at: anotherIndex)) }
		        values: xs.
	^ root @ (self linearValueAt: root positions: xs values: {
		   (someTops at: anIndex).
		   (someTops at: anotherIndex) })
]

{ #category : 'options' }
MRFillBetweenPlot >> displayedAsAreas [
	"Fill the area between my curves, the default. As MRHistogramPlot>>displayedAsAreas."

	isFilled := true.
	self refresh
]

{ #category : 'options' }
MRFillBetweenPlot >> displayedAsOutlines [
	"Draw only the outline of the area between my curves, in my edge color, else my color, else the color my chart gave me. As MRHistogramPlot>>displayedAsOutlines."

	isFilled := false.
	self refresh
]

{ #category : 'accessing - style' }
MRFillBetweenPlot >> edgeAlpha [

	^ edgeAlpha
]

{ #category : 'accessing - style' }
MRFillBetweenPlot >> edgeAlpha: aNumber [
	"Set the opacity of my outline alone, between 0 and 1."

	edgeAlpha := aNumber.
	self refresh
]

{ #category : 'accessing - style' }
MRFillBetweenPlot >> edgeColor [

	^ edgeColor
]

{ #category : 'accessing - style' }
MRFillBetweenPlot >> edgeColor: aColor [
	"Set the color of the outline only. The fill has no outline by default."

	edgeColor := aColor.
	self refresh
]

{ #category : 'accessing - style' }
MRFillBetweenPlot >> faceColor [

	^ faceColor
]

{ #category : 'accessing - style' }
MRFillBetweenPlot >> faceColor: aColor [
	"Set the color of the fill only; `Color transparent` leaves it empty."

	faceColor := aColor.
	self refresh
]

{ #category : 'options' }
MRFillBetweenPlot >> fillEverywhere [
	"Fill at all the x values, the default."

	where := nil.
	self refresh
]

{ #category : 'initialization' }
MRFillBetweenPlot >> initialize [

	super initialize.
	x := #(  ).
	y1 := #(  ).
	y2 := 0.
	interpolate := false.
	isHorizontal := false.
	isFilled := true.
	stepping := MRNoSteps new.
	lineWidth := 1.
	lineStyle := #solid
]

{ #category : 'accessing - options' }
MRFillBetweenPlot >> interpolate [

	^ interpolate
]

{ #category : 'accessing - options' }
MRFillBetweenPlot >> interpolate: aBoolean [
	"When true, each region selected by where ends where y1 and y2 cross, instead of on its last selected x."

	interpolate := aBoolean.
	self refresh
]

{ #category : 'testing' }
MRFillBetweenPlot >> isFilled [
	"Answer whether the area between my curves is filled (see displayedAsAreas)."

	^ isFilled
]

{ #category : 'accessing - options' }
MRFillBetweenPlot >> isHorizontal [

	^ isHorizontal
]

{ #category : 'axes' }
MRFillBetweenPlot >> legendEntries [
	"Answer my label with a rectangle filled and outlined as my polygons."

	(label isNil or: [ patches isEmpty ]) ifTrue: [ ^ #(  ) ].
	^ { (label asString -> (BlElement new
		    extent: 20 @ 10;
		    in: [ :swatch | self paint: swatch ];
		    yourself)) }
]

{ #category : 'accessing - style' }
MRFillBetweenPlot >> lineStyle [

	^ lineStyle
]

{ #category : 'accessing - style' }
MRFillBetweenPlot >> lineWidth [

	^ lineWidth
]

{ #category : 'accessing - style' }
MRFillBetweenPlot >> lineWidth: aNumber [
	"Set the width of the outline in points (1 by default); 0 removes it."

	lineWidth := aNumber.
	self refresh
]

{ #category : 'private - computing' }
MRFillBetweenPlot >> linearValueAt: aNumber positions: twoPositions values: twoValues [
	"Answer the value at aNumber of the line through (twoPositions, twoValues), clamped to the values at its ends, as numpy interp."

	| low high slope |
	low := 1.
	high := 2.
	twoPositions first > twoPositions last ifTrue: [
		low := 2.
		high := 1 ].
	aNumber <= (twoPositions at: low) ifTrue: [ ^ twoValues at: low ].
	aNumber >= (twoPositions at: high) ifTrue: [ ^ twoValues at: high ].
	slope := (twoValues at: high) - (twoValues at: low) / ((twoPositions at: high) - (twoPositions at: low)).
	^ (twoValues at: low) + (slope * (aNumber - (twoPositions at: low)))
]

{ #category : 'private - computing' }
MRFillBetweenPlot >> newPatches [
	"Answer one closed polygon per region."

	| tops bottoms |
	tops := self valuesOf: y1.
	bottoms := self valuesOf: y2.
	^ self regions collect: [ :each | self newPolygonThrough: (self verticesOf: each tops: tops bottoms: bottoms) ] as: Array
]

{ #category : 'private - patches' }
MRFillBetweenPlot >> newPolygonThrough: somePoints [
	"Answer a closed polygon through somePoints, given as (x @ y) of `MRChart>>fillBetweenX:y1:y2:`, styled and with my handlers."

	| polygon |
	polygon := MRPolygonPatch new
		           plotter: self;
		           dataset: 1;
		           closed: true;
		           dataVertices: (somePoints collect: [ :each | self oriented: each ]);
		           yourself.
	self paint: polygon.
	patchHandlers do: [ :each | self addHandler: each to: polygon ].
	^ polygon
]

{ #category : 'options - steps' }
MRFillBetweenPlot >> noSteps [
	"Join the points by straight lines, the default."

	stepping := MRNoSteps new.
	self refresh
]

{ #category : 'private - patches' }
MRFillBetweenPlot >> oriented: aPoint [
	"Answer aPoint, given as (x @ y) of `MRFillBetweenPlot class>>xValues:y1Values:y2Values:`, in data coordinates: swapped when I am horizontal (`MRFillBetweenPlot class>>yValues:x1Values:x2Values:`)."

	^ isHorizontal
		  ifTrue: [ aPoint y @ aPoint x ]
		  ifFalse: [ aPoint ]
]

{ #category : 'private - style' }
MRFillBetweenPlot >> paint: anElement [
	"Give anElement my fill and outline: color sets both, faceColor and edgeColor one each; no outline by default, unless I am displayed as outlines. My edge alpha, when given, replaces my alpha on the outline."

	| edge |
	anElement background: (isFilled
		 ifTrue: [ self paintOf: (faceColor ifNil: [ color ifNil: [ defaultColors first ] ]) ]
		 ifFalse: [ Color transparent ]).
	edge := edgeColor ifNil: [ color ].
	(edge isNil and: [ isFilled not ]) ifTrue: [ edge := defaultColors first ].
	(edge isNil or: [ lineWidth isZero ]) ifTrue: [ ^ self ].
	anElement border:
		(self
			 strokeColor: (edgeAlpha ifNil: [ self paintOf: edge ] ifNotNil: [ edge alpha: edgeAlpha ])
			 width: lineWidth
			 style: lineStyle)
]

{ #category : 'private - computing' }
MRFillBetweenPlot >> regions [
	"Answer the runs of consecutive indices whose where value is true, as intervals."

	| flags runs start |
	flags := where ifNil: [ Array new: x size withAll: true ] ifNotNil: [ where asArray ].
	runs := OrderedCollection new.
	start := nil.
	flags withIndexDo: [ :each :index |
		each
			ifTrue: [ start ifNil: [ start := index ] ]
			ifFalse: [
				start ifNotNil: [
					runs add: (start to: index - 1).
					start := nil ] ] ].
	start ifNotNil: [ runs add: (start to: flags size) ].
	^ runs
]

{ #category : 'options' }
MRFillBetweenPlot >> sameEdgeAlpha [
	"Give my outline my alpha, as my fill, the default."

	edgeAlpha := nil.
	self refresh
]

{ #category : 'private - style' }
MRFillBetweenPlot >> setLineStyle: aSymbol [

	lineStyle := aSymbol.
	self refresh
]

{ #category : 'options - steps' }
MRFillBetweenPlot >> stepsAfter [
	"Draw the curves as steps that hold each value on the interval after its x, until the next one."

	stepping := MRStepsAfter new.
	self refresh
]

{ #category : 'options - steps' }
MRFillBetweenPlot >> stepsBefore [
	"Draw the curves as steps that hold each value on the interval before its x."

	stepping := MRStepsBefore new.
	self refresh
]

{ #category : 'options - steps' }
MRFillBetweenPlot >> stepsMiddle [
	"Draw the curves as steps that hold each value around its x, changing halfway between two x."

	stepping := MRStepsMiddle new.
	self refresh
]

{ #category : 'private - computing' }
MRFillBetweenPlot >> valuesOf: aValueOrCollection [
	"Answer one value per x: aValueOrCollection itself, or one value repeated."

	^ (1 to: x size) collect: [ :index | self setting: aValueOrCollection at: index ]
]

{ #category : 'private - computing' }
MRFillBetweenPlot >> verticesOf: anInterval tops: someTops bottoms: someBottoms [
	"Answer the vertices of the polygon of a region: its start on the bottom curve (or the crossing when interpolating), along the top curve, its end, and back along the bottom curve."

	| xs tops bottoms start end |
	xs := stepping positions: (anInterval collect: [ :index | x at: index ]).
	tops := stepping values: (anInterval collect: [ :index | someTops at: index ]).
	bottoms := stepping values: (anInterval collect: [ :index | someBottoms at: index ]).
	interpolate
		ifTrue: [
			start := self
				         crossingBetween: (anInterval first - 1 max: 1)
				         and: anInterval first
				         tops: someTops
				         bottoms: someBottoms.
			end := self
				       crossingBetween: anInterval last
				       and: (anInterval last + 1 min: x size)
				       tops: someTops
				       bottoms: someBottoms ]
		ifFalse: [
			start := xs first @ bottoms first.
			end := xs last @ bottoms last ].
	^ { start } , (xs with: tops collect: [ :eachX :each | eachX @ each ]) , { end }
	  , (xs reversed with: bottoms reversed collect: [ :eachX :each | eachX @ each ])
]

{ #category : 'accessing - options' }
MRFillBetweenPlot >> where [

	^ where
]

{ #category : 'accessing - options' }
MRFillBetweenPlot >> where: aCollectionOfBooleans [
	"Fill only at the x values whose boolean is true; each run of true values is a separate region."

	where := aCollectionOfBooleans.
	self refresh
]

{ #category : 'accessing - data' }
MRFillBetweenPlot >> xValues [

	^ x
]

{ #category : 'accessing - data' }
MRFillBetweenPlot >> xValues: aCollection y1Values: aCollectionOrNumber y2Values: anotherCollectionOrNumber [
	"Set the x values and the two curves to fill between: one value per x, or one for all."

	x := aCollection asArray.
	y1 := aCollectionOrNumber.
	y2 := anotherCollectionOrNumber.
	self refresh
]

{ #category : 'accessing - data' }
MRFillBetweenPlot >> y1Values [

	^ y1
]

{ #category : 'accessing - data' }
MRFillBetweenPlot >> y2Values [

	^ y2
]
