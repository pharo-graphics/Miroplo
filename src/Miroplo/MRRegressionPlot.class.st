"
I am a regression plot of a `MRChart`: points, the polynomial fitted to them by least squares, and the confidence band of that curve, as seaborn's regplot. I show a trend and how sure the data make it.

## Examples

```
MRRegressionPlotSeabornExamples exampleAnscombe.
MRRegressionPlotSeabornExamples examplePenguins
```

## Design Rationale

- One plotter draws the points, the band and the curve, in that order and in one color, so that several regressions on one chart (one per group, as seaborn's hue) take one color of the palette each and one legend entry (`label:`).
- The fit is a `MRPolynomialFit` of degree `order:` (1, a line, by default). The band is analytic: the fitted value plus or minus the t quantile (`criticalValue`) times the standard error of the fitted mean. Seaborn bootstraps it instead; the analytic band is close, does not change from one drawing to the next, and costs nothing.
- The t quantile comes from the normal quantile (`normalQuantile:`, a rational approximation) by its Cornish-Fisher expansion: within a few percent from 3 degrees of freedom, exact enough for a band.
- The curve covers the range of the data (`truncate`, the default) or the whole x axis (`extendToLimits`). The x limits are only known once the chart has autoscaled, from the data among others: the extended curve and band are `MRFittedCurvePatch`es, sampled over the limits when the plot area measures them, while autoscaling sees only the data range.
- Booleans are set by message pairs: `showBand` / `hideBand`, `showPoints` / `hidePoints`, `truncate` / `extendToLimits`.

## Usage

1. `MRRegressionPlot class>>xValues:yValues:` creates me; `MRChart>>addPlotter:` shows me.
2. Each setting refits and rebuilds my patches; `fit` answers the polynomial, `hasFit` tells whether there were enough points for one.
"
Class {
	#name : 'MRRegressionPlot',
	#superclass : 'MRPlotter',
	#instVars : [
		'xValues',
		'yValues',
		'order',
		'fit',
		'confidence',
		'showsPoints',
		'showsBand',
		'isTruncated',
		'color',
		'marker',
		'markerSize',
		'lineWidth',
		'bandAlpha',
		'sampleCount'
	],
	#category : 'Miroplo-Regression',
	#package : 'Miroplo',
	#tag : 'Regression'
}

{ #category : 'base examples' }
MRRegressionPlot class >> baseAnscombeFirst [
	"The first dataset of Anscombe's quartet, its fitted line and its 95% confidence band."

	<baseExample>
	^ self instanceAnscombeFirst
]

{ #category : 'composites' }
MRRegressionPlot class >> canBeDisplayedIn: aCompositeClass [
	"Answer true for a composite showing pairs of values, such as `MRJointPlot`: I show points (x, y)."

	^ aCompositeClass showsPairsOfValues
]

{ #category : 'instances' }
MRRegressionPlot class >> instanceAnscombeFirst [
	"Answer the regression of the first dataset of Anscombe's quartet."

	<sampleInstance>
	| dataset |
	dataset := MRRegressionPlotSeabornExamples anscombe first.
	^ (self xValues: dataset key yValues: dataset value)
		  markerSize: 8;
		  yourself
]

{ #category : 'computing' }
MRRegressionPlot class >> normalQuantile: aProbability [
	"Answer the quantile of the standard normal distribution at aProbability, between 0 and 1 excluded, by the rational approximation 26.2.23 of Abramowitz and Stegun (error below 5e-4)."

	| p t magnitude |
	p := aProbability < 0.5 ifTrue: [ aProbability ] ifFalse: [ 1 - aProbability ].
	t := (-2 * p ln) sqrt.
	magnitude := t - ((2.515517 + (0.802853 * t) + (0.010328 * t squared)) / (1 + (1.432788 * t) + (0.189269 * t squared) + (0.001308 * (t ** 3)))).
	^ aProbability < 0.5 ifTrue: [ magnitude negated ] ifFalse: [ magnitude ]
]

{ #category : 'description' }
MRRegressionPlot class >> parametersOn: aBuilder [
	"Declare the settings the Studio offers for regression plots."

	(aBuilder number: #order:)
		default: 1;
		minimum: 1;
		maximum: 5;
		step: 1;
		showing: #( 2 3 );
		help: 'Fit a polynomial of this degree: 1 is a line.'.
	(aBuilder choice: #band)
		option: #shown send: #showBand;
		option: #hidden send: #hideBand;
		default: #shown;
		help: 'Draw the confidence band of the fitted curve, or the curve alone.'.
	(aBuilder number: #confidence:)
		default: 0.95;
		minimum: 0.5;
		maximum: 0.999;
		step: 0.01;
		showing: #( 0.68 0.99 );
		help: 'Set the confidence of the band.'.
	(aBuilder choice: #points)
		option: #shown send: #showPoints;
		option: #hidden send: #hidePoints;
		default: #shown;
		help: 'Draw the points under the curve, or the curve alone.'.
	(aBuilder choice: #extent)
		option: #truncated send: #truncate;
		option: #extended send: #extendToLimits;
		default: #truncated;
		help: 'Draw the curve over the range of the data, or over the whole x axis.'.
	(aBuilder color: #color:)
		showing: { Color black };
		help: 'Draw the points, the curve and the band in this color.'.
	(aBuilder number: #markerSize:)
		default: 5;
		minimum: 1;
		maximum: 20;
		step: 1;
		showing: #( 10 );
		help: 'Set the size of the markers of the points, in points.'.
	(aBuilder number: #lineWidth:)
		default: 1.5;
		minimum: 0.5;
		maximum: 6;
		step: 0.5;
		showing: #( 3 );
		help: 'Set the width of the fitted curve, in points.'.
	(aBuilder number: #bandAlpha:)
		default: 0.15;
		minimum: 0;
		maximum: 1;
		step: 0.05;
		showing: #( 0.4 );
		help: 'Set the opacity of the confidence band.'.
	super parametersOn: aBuilder
]

{ #category : 'instance creation' }
MRRegressionPlot class >> xValues: someXs yValues: someYs [
	"Answer a regression plot of the points, one y value per x value."

	^ self new
		xValues: someXs yValues: someYs;
		yourself
]

{ #category : 'accessing - style' }
MRRegressionPlot >> bandAlpha [

	^ bandAlpha
]

{ #category : 'accessing - style' }
MRRegressionPlot >> bandAlpha: aFraction [
	"Set the opacity of the confidence band (0.15 by default)."

	bandAlpha := aFraction.
	self refresh
]

{ #category : 'computing' }
MRRegressionPlot >> bandFrom: aLow to: aHigh [
	"Answer the vertices of the confidence band between aLow and aHigh: its upper side, then its lower side back."

	| xs critical |
	xs := self curveXsFrom: aLow to: aHigh.
	critical := self criticalValue.
	^ (xs collect: [ :x | x @ ((fit valueAt: x) + (critical * (fit standardErrorAt: x))) ])
	, (xs reversed collect: [ :x | x @ ((fit valueAt: x) - (critical * (fit standardErrorAt: x))) ])
]

{ #category : 'accessing - style' }
MRRegressionPlot >> color [
	"Answer my color, or the one my chart gave me."

	color ifNotNil: [ ^ color ].
	^ defaultColors
		ifNil: [ self paletteColorAt: 1 ]
		ifNotNil: [ :colors | colors first ]
]

{ #category : 'accessing - style' }
MRRegressionPlot >> color: aColor [
	"Draw the points, the curve and the band in aColor."

	color := aColor.
	self refresh
]

{ #category : 'composites' }
MRRegressionPlot >> colorOfPoints [
	"Answer my color."

	^ self color
]

{ #category : 'private - computing' }
MRRegressionPlot >> compute [
	"Fit the polynomial of my order to my points, when there are more of them than its coefficients."

	fit := nil.
	xValues size > (order + 1) ifTrue: [
		fit := MRPolynomialFit xValues: xValues yValues: yValues degree: order ]
]

{ #category : 'options' }
MRRegressionPlot >> confidence [

	^ confidence
]

{ #category : 'options' }
MRRegressionPlot >> confidence: aFraction [
	"Set the confidence of the band around the fitted curve, 0.95 by default (seaborn's ci=95)."

	confidence := aFraction.
	self refresh
]

{ #category : 'computing' }
MRRegressionPlot >> criticalValue [
	"Answer the quantile of the t distribution of the residual degrees of freedom for my confidence, by its Cornish-Fisher expansion from the normal quantile: the half width of the band in standard errors."

	| z freedom |
	z := self class normalQuantile: (1 + confidence) / 2.
	freedom := (xValues size - order - 1) max: 1.
	^ z + (((z ** 3) + z) / (4 * freedom)) + ((((5 * (z ** 5)) + (16 * (z ** 3))) + (3 * z)) / (96 * (freedom ** 2)))
]

{ #category : 'computing' }
MRRegressionPlot >> curveFrom: aLow to: aHigh [
	"Answer the vertices of the fitted curve between aLow and aHigh."

	^ (self curveXsFrom: aLow to: aHigh) collect: [ :x | x @ (fit valueAt: x) ]
]

{ #category : 'computing' }
MRRegressionPlot >> curveXsFrom: aLow to: aHigh [
	"Answer the x values at which the fitted curve is sampled between aLow and aHigh."

	^ (0 to: sampleCount - 1) collect: [ :i | aLow + ((aHigh - aLow) * i / (sampleCount - 1)) ]
]

{ #category : 'options' }
MRRegressionPlot >> extendToLimits [
	"Draw the fitted curve over the whole x axis of my chart, as seaborn's truncate=False."

	isTruncated := false.
	self refresh
]

{ #category : 'accessing - data' }
MRRegressionPlot >> fit [
	"Answer the polynomial fitted to my points, a MRPolynomialFit."

	^ fit
]

{ #category : 'testing' }
MRRegressionPlot >> hasFit [
	"Answer whether I have enough points to fit my polynomial and give it a confidence band: more than its number of coefficients."

	^ fit isNotNil
]

{ #category : 'options' }
MRRegressionPlot >> hideBand [
	"Draw the fitted curve alone, without its confidence band (seaborn's ci=None)."

	showsBand := false.
	self refresh
]

{ #category : 'options' }
MRRegressionPlot >> hidePoints [
	"Draw the fitted curve without the points (seaborn's scatter=False)."

	showsPoints := false.
	self refresh
]

{ #category : 'initialization' }
MRRegressionPlot >> initialize [

	super initialize.
	xValues := #(  ).
	yValues := #(  ).
	order := 1.
	confidence := 0.95.
	showsPoints := true.
	showsBand := true.
	isTruncated := true.
	marker := MRMarker circle.
	markerSize := 5.
	lineWidth := 1.5.
	bandAlpha := 0.15.
	sampleCount := 100
]

{ #category : 'testing' }
MRRegressionPlot >> isTruncated [

	^ isTruncated
]

{ #category : 'axes' }
MRRegressionPlot >> legendEntries [
	"Answer my label and a marker on a line of my color, when I have a label."

	label ifNil: [ ^ #(  ) ].
	^ { label asString -> (BlElement new
		extent: 20 @ 2;
		background: (self paintOf: self color);
		yourself) }
]

{ #category : 'accessing - style' }
MRRegressionPlot >> lineWidth [

	^ lineWidth
]

{ #category : 'accessing - style' }
MRRegressionPlot >> lineWidth: aNumberOfPoints [
	"Set the width of the fitted curve, in points (1.5 by default)."

	lineWidth := aNumberOfPoints.
	self refresh
]

{ #category : 'accessing - style' }
MRRegressionPlot >> marker [

	^ marker
]

{ #category : 'accessing - style' }
MRRegressionPlot >> marker: aMarker [
	"Draw the points with aMarker, a circle by default."

	marker := aMarker.
	self refresh
]

{ #category : 'accessing - style' }
MRRegressionPlot >> markerSize [

	^ markerSize
]

{ #category : 'accessing - style' }
MRRegressionPlot >> markerSize: aNumberOfPoints [
	"Set the size of the markers of the points, in points (5 by default)."

	markerSize := aNumberOfPoints.
	self refresh
]

{ #category : 'private' }
MRRegressionPlot >> newBand [

	^ (self newPolygonBy: [ :low :high | self bandFrom: low to: high ] closed: true)
		background: ((self paintOf: self color) alpha: bandAlpha * (self paintOf: self color) alpha);
		yourself
]

{ #category : 'private' }
MRRegressionPlot >> newCurve [

	^ (self newPolygonBy: [ :low :high | self curveFrom: low to: high ] closed: false)
		border: (BlBorder paint: (self paintOf: self color) width: lineWidth * self class pixelsPerPoint);
		yourself
]

{ #category : 'private - computing' }
MRRegressionPlot >> newPatches [
	"Answer the points, then the band and the fitted curve drawn over them, as seaborn does."

	| result |
	result := OrderedCollection new.
	showsPoints ifTrue: [ result addAll: self newPoints ].
	fit ifNotNil: [
		showsBand ifTrue: [ result add: self newBand ].
		result add: self newCurve ].
	^ result asArray
]

{ #category : 'private' }
MRRegressionPlot >> newPoints [

	^ (1 to: xValues size) collect: [ :index |
		| point |
		point := MRMarkerPatch new
			plotter: self;
			dataset: 1;
			index: index;
			dataPoint: (xValues at: index) @ (yValues at: index);
			area: markerSize squared;
			amount: (yValues at: index);
			marker: marker;
			yourself.
		point updateShape.
		point
			background: (self paintOf: self color);
			border: (BlBorder paint: Color white width: 0.5 * self class pixelsPerPoint).
		patchHandlers do: [ :each | self addHandler: each to: point ].
		point ]
]

{ #category : 'private' }
MRRegressionPlot >> newPolygonBy: aBlock closed: aBoolean [
	"Answer a polygon whose vertices aBlock answers between two x values: over the range of my x values, or resampled over the x limits of the plot area when I extend to them."

	| polygon |
	polygon := isTruncated
		ifTrue: [ MRPolygonPatch new ]
		ifFalse: [ MRFittedCurvePatch new verticesBlock: aBlock; yourself ].
	polygon
		plotter: self;
		dataset: 1;
		closed: aBoolean;
		dataVertices: (aBlock value: xValues min value: xValues max).
	patchHandlers do: [ :each | self addHandler: each to: polygon ].
	^ polygon
]

{ #category : 'options' }
MRRegressionPlot >> order [

	^ order
]

{ #category : 'options' }
MRRegressionPlot >> order: anInteger [
	"Fit a polynomial of degree anInteger, 1 (a line) by default, as seaborn's order."

	order := anInteger.
	self refresh
]

{ #category : 'composites' }
MRRegressionPlot >> pairsOfValues [
	"Answer my x values and my y values, for the marginal plots of a composite chart."

	^ { xValues. yValues }
]

{ #category : 'options' }
MRRegressionPlot >> showBand [
	"Draw the confidence band of the fitted curve, the default."

	showsBand := true.
	self refresh
]

{ #category : 'options' }
MRRegressionPlot >> showPoints [
	"Draw the points under the fitted curve, the default."

	showsPoints := true.
	self refresh
]

{ #category : 'testing' }
MRRegressionPlot >> showsBand [

	^ showsBand
]

{ #category : 'testing' }
MRRegressionPlot >> showsPoints [

	^ showsPoints
]

{ #category : 'options' }
MRRegressionPlot >> truncate [
	"Draw the fitted curve over the range of the x values, the default (seaborn's truncate=True)."

	isTruncated := true.
	self refresh
]

{ #category : 'accessing - data' }
MRRegressionPlot >> xValues [

	^ xValues
]

{ #category : 'accessing - data' }
MRRegressionPlot >> xValues: someXs yValues: someYs [
	"Set the points I fit, one y value per x value."

	xValues := someXs asArray.
	yValues := someYs asArray.
	self refresh
]

{ #category : 'accessing - data' }
MRRegressionPlot >> yValues [

	^ yValues
]
