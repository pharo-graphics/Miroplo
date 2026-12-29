"
I am a histogram of a `MRChart`. I bin one or several datasets with a `MRHistogramBinning`, chosen by `binNumber:` (10 by default), `binEdges:` or `binStrategy:`, compute the values of the bins (normalization, stacking, cumulative sums), and build the patches that draw them. Two independent choices say how: the arrangement of the datasets in the bins (`beGrouped`, the default, `beStacked` or `beOverlaid`) and the shape of each (`displayedAsBars`, the default, one `MRRectanglePatch` per bin; `displayedAsAreas` or `displayedAsOutlines`, one `MRPolygonPatch` per dataset, closed and filled or open). `whenPatch:do:` adds an interaction handler to all my patches.

## Examples

```
MRHistogramPlot exampleHistTypes.
MRHistogramPlot exampleMultiHist.
MRHistogramPlot exampleMultiHistStyles.
MRHistogramPlot exampleHist.
MRHistogramPlot exampleOptions.
MRHistogramPlot exampleInteraction.
MRHistogramPlot exampleArrangementsAndShapes.
MRHistogramPlot exampleGrouped.
MRHistogramPlot exampleStacked.
MRHistogramPlot exampleOverlaid.
MRHistogramPlot exampleAreas.
MRHistogramPlot exampleOutlines
```

## Design Rationale

- Each configuration has one spelling: matplotlib's histtype #bar is the default, #barstacked is `beStacked`, #stepfilled is `beOverlaid; displayedAsAreas` and #step is `displayedAsOutlines`. Areas and outlines cannot be split within a bin, so grouped they are overlaid: `displayedAsOutlines` alone draws matplotlib's #step. Nothing is filled but bars and areas, so there is no fill: setting.
- Bar-like plotters share their vocabulary: as `MRBarPlot`, I answer `beGrouped`, `beStacked`, `beHorizontal`, `beVertical`, `width:` (the part of its bin a group takes, a fraction since bins can have different widths) and `barGap:` (the part of the slot of each bar left empty).
- The normalization is one choice among four messages, `normalizedAsCounts` (the default), `normalizedAsProbabilities`, `normalizedAsPercents` and `normalizedAsDensity`, rather than booleans that could contradict each other; MiroploImplementationConcerns (doc/MiroploImplementationConcerns.md) explains them.
- Some settings take symbols (`binStrategy: #auto`, `lineStyles: #( #solid #dashed )`); the line style of all datasets is chosen by a message (`lineStyleDashed`, see `TMRLineStyled`). The results are `counts`, `binEdges` and `patches`.
- The datasets share their edges; stacked values are running sums, normalized together (by the total of the top of the stack), while side by side or overlaid datasets are normalized each on its own; a group of bars fills its bin unless `width:` says otherwise; an outline is drawn with the color of its dataset, not with `faceColor:`.
- I have one slot and setter per option, hence many slots and methods.

## Usage

1. `MRHistogramPlot class>>xValues:` creates me with the data, and `MRChart>>addPlotter:` adds me to a chart (see `MRPlotter`), which takes one color of its palette per dataset (`colorCount`). `MRHistogramPlot class>>exampleHistTypes` adds two of us to the same chart.
2. My chart reads my `stickyValuesOn:` (the bottoms of the bins) and `logAxes` (the value axis when `log:` is true).

- The style setters take one value or one per dataset.

## Implementation Notes

- Not supported yet: hatches, the data keyword, the `stone` bin strategy.
"
Class {
	#name : 'MRHistogramPlot',
	#superclass : 'MRPlotter',
	#traits : 'TMRLineStyled',
	#classTraits : 'TMRLineStyled classTrait',
	#instVars : [
		'x',
		'datasets',
		'range',
		'weights',
		'cumulative',
		'bottom',
		'align',
		'log',
		'color',
		'edges',
		'tops',
		'lineWidth',
		'edgeColor',
		'lineStyle',
		'faceColor',
		'binning',
		'arrangement',
		'shape',
		'barGap',
		'width',
		'normalization',
		'isHorizontal'
	],
	#category : 'Miroplo-Histogram',
	#package : 'Miroplo',
	#tag : 'Histogram'
}

{ #category : 'base examples' }
MRHistogramPlot class >> baseOneDistribution [
	"1000 standard normal samples in 20 bins."

	<baseExample>
	^ (MRHistogramPlot xValues: MRHistogramPlot thousandNormalSamples)
		  binNumber: 20;
		  yourself
]

{ #category : 'base examples' }
MRHistogramPlot class >> baseShiftedDistributions [
	"Three overlapping distributions: how they share the bins and what they are drawn as."

	<baseExample>
	^ (MRHistogramPlot xValues: MRHistogramPlot shiftedDatasets)
		  binNumber: 20;
		  label: #( 'A' 'B' 'C' );
		  yourself
]

{ #category : 'private - constants' }
MRHistogramPlot class >> dashArrays [
	"Answer the dash pattern of each line style (#solid '-', #dashed '--', #dotted ':', #dashdot '-.')."

	^ Dictionary new
		  at: #solid put: #(  );
		  at: #dashed put: #( 6 3 );
		  at: #dotted put: #( 1.5 2.5 );
		  at: #dashdot put: #( 6 2.5 1.5 2.5 );
		  yourself
]

{ #category : 'examples' }
MRHistogramPlot class >> exampleAreas [
	"Show three distributions as half transparent areas (displayedAsAreas)."

	<example>
	^ self show: self instanceAreaDistributions titled: 'displayedAsAreas; alpha: 0.5'
]

{ #category : 'examples' }
MRHistogramPlot class >> exampleArrangementsAndShapes [
	"Show the nine combinations of an arrangement (rows: beGrouped, beStacked, beOverlaid) and a shape (columns: displayedAsBars, displayedAsAreas, displayedAsOutlines) on the same three distributions. Grouped areas and outlines are overlaid, since they cannot be split within a bin."

	<example>
	| figure arrangements shapes |
	arrangements := {
		                ('beGrouped' -> [ :histogram | histogram beGrouped ]).
		                ('beStacked' -> [ :histogram | histogram beStacked ]).
		                ('beOverlaid' -> [ :histogram | histogram beOverlaid ]) }.
	shapes := {
		          ('displayedAsBars' -> [ :histogram | histogram displayedAsBars ]).
		          ('displayedAsAreas' -> [ :histogram | histogram displayedAsAreas ]).
		          ('displayedAsOutlines' -> [ :histogram | histogram displayedAsOutlines ]) }.
	figure := MRFigure rows: 3 columns: 3.
	figure extent: 1200 @ 900.
	arrangements withIndexDo: [ :arrangement :row |
		shapes withIndexDo: [ :shape :column |
			| histogram |
			histogram := self instanceGroupedDistributions.
			arrangement value value: histogram.
			shape value value: histogram.
			histogram alpha: 0.6.
			figure chartAtRow: row column: column put: (MRChart new
				 addPlotter: histogram;
				 title: ('{1}; {2}' format: {
					  arrangement key.
					  shape key });
				 yourself) ] ].
	^ figure show: 'Histogram arrangements and shapes'
]

{ #category : 'examples' }
MRHistogramPlot class >> exampleGrouped [
	"Show three distributions as bars side by side in each bin (beGrouped, the default)."

	<example>
	^ self show: self instanceGroupedDistributions titled: 'beGrouped'
]

{ #category : 'examples' }
MRHistogramPlot class >> exampleHist [
	"Reproduce the two first figures of the gallery 'Histograms': two distributions, then bars colored by height with viridis (normalized between the lowest and the highest bar) and a density with percent labels."

	<example>
	| figure chart histogram lowest highest palette |
	figure := MRFigure rows: 1 columns: 2.
	figure
		chartAtRow: 1 column: 1 put: (MRChart new
			 addPlotter: self instanceStandardNormal;
			 yourself);
		chartAtRow: 1 column: 2 put: (MRChart new
			 addPlotter: self instanceShiftedNormal;
			 yourself).
	figure show: 'hist: two distributions'.
	figure := MRFigure rows: 1 columns: 2.
	chart := MRChart new.
	palette := MRInterpolatedPalette viridis.
	figure chartAtRow: 1 column: 1 put: chart.
	histogram := chart addPlotter: self instanceStandardNormal.
	lowest := histogram counts min.
	highest := histogram counts max.
	histogram patches do: [ :each | each background: (palette colorAt: each amount - lowest / (highest - lowest)) ].
	chart := MRChart new.
	chart
		addPlotter: self instanceStandardNormalDensity;
		yTickFormatter: [ :value | (value * 100) rounded printString , '%' ].
	figure chartAtRow: 1 column: 2 put: chart.
	^ figure show: 'hist: color by height'
]

{ #category : 'examples' }
MRHistogramPlot class >> exampleHistTypes [
	"Reproduce the gallery 'Demo of the histogram function''s different histtype settings': stepfilled, step, barstacked and bars on unequal bins."

	<example>
	| figure |
	figure := MRFigure rows: 2 columns: 2.
	figure
		chartAtRow: 1 column: 1 put: (MRChart new
			 addPlotter: self instanceStepFilled;
			 title: 'displayedAsAreas';
			 yourself);
		chartAtRow: 1 column: 2 put: (MRChart new
			 addPlotter: self instanceStep;
			 title: 'displayedAsOutlines';
			 yourself);
		chartAtRow: 2 column: 1 put: (MRChart new
			 addPlotter: self instanceBarStacked;
			 addPlotter: self instanceBarStackedNarrow;
			 title: 'beStacked';
			 yourself);
		chartAtRow: 2 column: 2 put: (MRChart new
			 addPlotter: self instanceUnequalBins;
			 title: 'displayedAsBars, unequal bins';
			 yourself).
	^ figure show: 'histogram_histtypes'
]

{ #category : 'examples' }
MRHistogramPlot class >> exampleInteraction [
	"Interaction handlers on the bars of a histogram: hover a bar to highlight it, click it to see its bin and count in the title."

	<example>
	| figure chart histogram |
	figure := MRFigure new.
	chart := MRChart new.
	histogram := chart addPlotter: self instanceClickableBars.
	chart title: 'Click a bar'.
	histogram
		whenPatch: BlMouseEnterEvent do: [ :event :bar | bar background: (chart palette colorAt: 2) ];
		whenPatch: BlMouseLeaveEvent do: [ :event :bar | bar background: (chart palette colorAt: 1) ];
		whenPatch: BlClickEvent do: [ :event :bar |
			chart title: ('[{1}, {2}): {3} values' format: {
				 ((histogram binEdges at: bar bin) printShowingDecimalPlaces: 2).
				 ((histogram binEdges at: bar bin + 1) printShowingDecimalPlaces: 2).
				 bar amount }) ].
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'Histogram interaction'
]

{ #category : 'examples' }
MRHistogramPlot class >> exampleMultiHist [
	"Reproduce the gallery 'Plot multiple data sets as histograms': bars with a legend, stacked bars, stacked unfilled steps, and datasets of different sizes."

	<example>
	| figure |
	figure := MRFigure rows: 2 columns: 2.
	figure
		chartAtRow: 1 column: 1 put: (MRChart new
			 addPlotter: self instanceLabeledDatasets;
			 legend;
			 title: 'bars with legend';
			 yourself);
		chartAtRow: 1 column: 2 put: (MRChart new
			 addPlotter: self instanceStackedBars;
			 title: 'beStacked';
			 yourself);
		chartAtRow: 2 column: 1 put: (MRChart new
			 addPlotter: self instanceStackedSteps;
			 title: 'displayedAsOutlines; beStacked';
			 yourself);
		chartAtRow: 2 column: 2 put: (MRChart new
			 addPlotter: self instanceDifferentSampleSizes;
			 title: 'different sample sizes';
			 yourself).
	^ figure show: 'histogram_multihist'
]

{ #category : 'examples' }
MRHistogramPlot class >> exampleMultiHistStyles [
	"Reproduce the second part of the gallery 'Plot multiple data sets as histograms': one edge color, face color, line width or line style per dataset."

	<example>
	| figure |
	figure := MRFigure rows: 2 columns: 2.
	figure
		chartAtRow: 1 column: 1 put: (MRChart new
			 addPlotter: self instanceEdgeColors;
			 legend;
			 title: 'Stacked Steps with Edgecolors';
			 yourself);
		chartAtRow: 1 column: 2 put: (MRChart new
			 addPlotter: self instanceFaceColors;
			 legend;
			 title: 'Bars with different Facecolors';
			 yourself);
		chartAtRow: 2 column: 1 put: (MRChart new
			 addPlotter: self instanceLineWidths;
			 legend;
			 title: 'Bars with Linewidths';
			 yourself);
		chartAtRow: 2 column: 2 put: (MRChart new
			 addPlotter: self instanceLineStyles;
			 legend;
			 title: 'Bars with Linestyles';
			 yourself).
	^ figure show: 'histogram_multihist styles'
]

{ #category : 'examples' }
MRHistogramPlot class >> exampleOptions [
	"Show the other options of `MRHistogramPlot`: cumulative, orientation, log, align, bottom, bin strategies, range and weights, in a figure larger than the default one."

	<example>
	| figure |
	figure := MRFigure rows: 2 columns: 3.
	figure extent: 900 @ 520.
	figure
		chartAtRow: 1 column: 1 put: (MRChart new
			 addPlotter: self instanceCumulative;
			 addPlotter: self instanceReverseCumulative;
			 title: 'cumulative: true and -1';
			 yourself);
		chartAtRow: 1 column: 2 put: (MRChart new
			 addPlotter: self instanceHorizontal;
			 title: 'beHorizontal';
			 yourself);
		chartAtRow: 1 column: 3 put: (MRChart new
			 addPlotter: self instanceLogScale;
			 title: 'log: true';
			 yourself);
		chartAtRow: 2 column: 1 put: (MRChart new
			 addPlotter: self instanceLeftAligned;
			 title: 'align: #left, bottom: 50';
			 yourself);
		chartAtRow: 2 column: 2 put: (MRChart new
			 addPlotter: self instanceFreedmanDiaconisBins;
			 title: 'binStrategy: #fd';
			 yourself);
		chartAtRow: 2 column: 3 put: (MRChart new
			 addPlotter: self instanceWeighted;
			 title: 'range: #(0 3), weights: 0.5';
			 yourself).
	^ figure show: 'hist options'
]

{ #category : 'examples' }
MRHistogramPlot class >> exampleOutlines [
	"Show three distributions as outlines (displayedAsOutlines)."

	<example>
	^ self show: self instanceOutlineDistributions titled: 'displayedAsOutlines'
]

{ #category : 'examples' }
MRHistogramPlot class >> exampleOverlaid [
	"Show three distributions as half transparent bars over whole bins (beOverlaid)."

	<example>
	^ self show: self instanceOverlaidDistributions titled: 'beOverlaid; alpha: 0.5'
]

{ #category : 'examples' }
MRHistogramPlot class >> exampleStacked [
	"Show three distributions as bars stacked on each other (beStacked)."

	<example>
	^ self show: self instanceStackedDistributions titled: 'beStacked'
]

{ #category : 'private - demo' }
MRHistogramPlot class >> histTypesNarrowSamples [
	"Answer the second 100 samples of the histtypes demo (mean 200, deviation 10). The demo draws them after the first ones from one generator, so those are skipped."

	| random |
	random := self demoRandom.
	self normalSamples: 100 from: random.
	^ self
		  normalSamples: 100
		  mean: 200
		  deviation: 10
		  from: random
]

{ #category : 'private - demo' }
MRHistogramPlot class >> histTypesSamples [
	"Answer the 100 samples of the histtypes demo (mean 200, deviation 25)."

	^ self
		  normalSamples: 100
		  mean: 200
		  deviation: 25
		  from: self demoRandom
]

{ #category : 'private - demo' }
MRHistogramPlot class >> hundredThousandNormalSamples [
	"Answer the 100000 standard normal samples of the hist demo."

	^ self normalSamples: 100000 from: self demoRandom
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceAreaDistributions [
	"Answer three distributions as half transparent areas, each with a single contour."

	<sampleInstance>
	^ (self xValues: self shiftedDatasets)
		  binNumber: 20;
		  label: #( 'A' 'B' 'C' );
		  displayedAsAreas;
		  alpha: 0.5;
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceBarStacked [
	"Gallery: Demo of the histogram function's different histtype settings (histogram_histtypes), third chart, first histogram: the barstacked density of 100 normal samples (deviation 25)."

	<sampleInstance>
	^ (self xValues: self histTypesSamples) normalizedAsDensity;
		  beStacked;
		  width: 0.8;
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceBarStackedNarrow [
	"Gallery: Demo of the histogram function's different histtype settings (histogram_histtypes), third chart, second histogram: the barstacked density of 100 normal samples of a smaller deviation (10)."

	<sampleInstance>
	^ (self xValues: self histTypesNarrowSamples) normalizedAsDensity;
		  beStacked;
		  width: 0.8;
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceClickableBars [
	"Answer 1000 standard normal samples in 20 bins edged with the lightest grey, so that a handler can highlight the bars."

	<sampleInstance>
	^ (self xValues: self thousandNormalSamples)
		  binNumber: 20;
		  edgeColor: ((MRSequentialPalette greys: 9) colorAt: 1);
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceCumulative [
	"Answer the cumulative density of 1000 standard normal samples, drawn as a step (see `MRHistogramPlot>>cumulative:`)."

	<sampleInstance>
	^ (self xValues: self thousandNormalSamples)
		  binNumber: 30;
		  normalizedAsDensity;
		  cumulative: true;
		  displayedAsOutlines;
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceDifferentSampleSizes [
	"Gallery: Plot multiple data sets as histograms (histogram_multihist), fourth chart: datasets of 10000, 5000 and 2000 samples. The demo draws them after the three datasets of 1000 samples from one generator, so those are skipped."

	<sampleInstance>
	| random |
	random := self demoRandom.
	self normalSamples: 3000 from: random.
	^ (self xValues: (#( 10000 5000 2000 ) collect: [ :each | self normalSamples: each from: random ]))
		  binNumber: 10;
		  displayedAsBars;
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceEdgeColors [
	"Gallery: Plot multiple data sets as histograms (histogram_multihist), style settings, first chart: stacked outlines, one edge color per dataset."

	<sampleInstance>
	^ (self xValues: self threeDatasets)
		  binNumber: 10;
		  displayedAsOutlines;
		  beStacked;
		  edgeColor: self stylesDemoColors;
		  label: #( 'green' 'red' 'blue' );
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceFaceColors [
	"Gallery: Plot multiple data sets as histograms (histogram_multihist), style settings, second chart: stacked bars, one face color per dataset."

	<sampleInstance>
	^ (self xValues: self threeDatasets)
		  binNumber: 10;
		  beStacked;
		  faceColor: self stylesDemoColors;
		  label: #( 'green' 'red' 'blue' );
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceFreedmanDiaconisBins [
	"Answer a filled step histogram of 1000 standard normal samples whose bins come from the Freedman Diaconis strategy (binStrategy: #fd), edged with the darkest grey."

	<sampleInstance>
	^ (self xValues: self thousandNormalSamples)
		  binStrategy: #fd;
		  displayedAsAreas;
		  edgeColor: ((MRSequentialPalette greys: 9) colorAt: 9);
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceGroupedDistributions [
	"Answer three distributions as bars side by side in each bin, the default arrangement."

	<sampleInstance>
	^ (self xValues: self shiftedDatasets)
		  binNumber: 20;
		  label: #( 'A' 'B' 'C' );
		  beGrouped;
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceHorizontal [
	"Answer a horizontal histogram of 1000 standard normal samples (see `MRHistogramPlot>>beHorizontal`)."

	<sampleInstance>
	^ (self xValues: self thousandNormalSamples)
		  binNumber: 15;
		  beHorizontal;
		  width: 0.9;
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceLabeledDatasets [
	"Gallery: Plot multiple data sets as histograms (histogram_multihist), first chart: three datasets side by side, one color and one label each."

	<sampleInstance>
	^ (self xValues: self threeDatasets)
		  binNumber: 10;
		  normalizedAsDensity;
		  displayedAsBars;
		  color: (#( 1 7 3 ) collect: [ :each | MRQualitativePalette set1 colorAt: each ]);
		  label: #( 'red' 'brown' 'green' );
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceLeftAligned [
	"Answer a histogram of 1000 standard normal samples on given bin edges, with narrow bars aligned on the left edges and starting at 50 (see `MRHistogramPlot>>align:` and `MRHistogramPlot>>bottom:`)."

	<sampleInstance>
	^ (self xValues: self thousandNormalSamples)
		  binEdges: #( -3 -2 -1 0 1 2 3 );
		  align: #left;
		  width: 0.5;
		  bottom: 50;
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceLineStyles [
	"Gallery: Plot multiple data sets as histograms (histogram_multihist), style settings, fourth chart: one line style per dataset. The gallery draws empty bars; outlines show the styles as well."

	<sampleInstance>
	^ (self xValues: self threeDatasets)
		  binNumber: 10;
		  displayedAsOutlines;
		  lineStyles: #( #solid #dotted #dashed );
		  edgeColor: self stylesDemoColors;
		  label: #( 'solid' 'dotted' 'dashed' );
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceLineWidths [
	"Gallery: Plot multiple data sets as histograms (histogram_multihist), style settings, third chart: one line width per dataset. The gallery draws empty bars; outlines show the widths as well."

	<sampleInstance>
	^ (self xValues: self threeDatasets)
		  binNumber: 10;
		  displayedAsOutlines;
		  lineWidth: #( 1 2 3 );
		  edgeColor: self stylesDemoColors;
		  label: #( '1' '2' '3' );
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceLogScale [
	"Answer a histogram of 1000 standard normal samples whose counts are on a log scale (see `MRHistogramPlot>>log:`)."

	<sampleInstance>
	^ (self xValues: self thousandNormalSamples)
		  binNumber: 30;
		  log: true;
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceNormalSamples [
	"Answer a histogram of 100 normal samples (mean 200, deviation 25) in 20 bins."

	<sampleInstance>
	^ (self xValues: self histTypesSamples)
		  binNumber: 20;
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceOutlineDistributions [
	"Answer three distributions as outlines: nothing is filled, so none hides the others."

	<sampleInstance>
	^ (self xValues: self shiftedDatasets)
		  binNumber: 20;
		  label: #( 'A' 'B' 'C' );
		  displayedAsOutlines;
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceOverlaidDistributions [
	"Answer three distributions as bars over whole bins, half transparent so that the earlier ones show through."

	<sampleInstance>
	^ (self xValues: self shiftedDatasets)
		  binNumber: 20;
		  label: #( 'A' 'B' 'C' );
		  beOverlaid;
		  alpha: 0.5;
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceReverseCumulative [
	"Answer the reversed cumulative density of 1000 standard normal samples (cumulative: -1), drawn as a step."

	<sampleInstance>
	^ (self xValues: self thousandNormalSamples)
		  binNumber: 30;
		  normalizedAsDensity;
		  cumulative: -1;
		  displayedAsOutlines;
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceShiftedNormal [
	"Gallery: Histograms (hist), first figure, second chart: 100000 normal samples of mean 5 and deviation 0.4 in 20 bins. The demo draws them after the standard ones from one generator, so those are skipped."

	<sampleInstance>
	| random |
	random := self demoRandom.
	self normalSamples: 100000 from: random.
	^ (self xValues: (self
		    normalSamples: 100000
		    mean: 5
		    deviation: 0.4
		    from: random))
		  binNumber: 20;
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceStackedBars [
	"Gallery: Plot multiple data sets as histograms (histogram_multihist), second chart: the densities of three datasets stacked as bars."

	<sampleInstance>
	^ (self xValues: self threeDatasets)
		  binNumber: 10;
		  normalizedAsDensity;
		  displayedAsBars;
		  beStacked;
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceStackedDistributions [
	"Answer three distributions as bars stacked on each other: the top is the count of all."

	<sampleInstance>
	^ (self xValues: self shiftedDatasets)
		  binNumber: 20;
		  label: #( 'A' 'B' 'C' );
		  beStacked;
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceStackedSteps [
	"Gallery: Plot multiple data sets as histograms (histogram_multihist), third chart: three datasets stacked as outlines."

	<sampleInstance>
	^ (self xValues: self threeDatasets)
		  binNumber: 10;
		  displayedAsOutlines;
		  beStacked;
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceStandardNormal [
	"Gallery: Histograms (hist), first figure, first chart: 100000 standard normal samples in 20 bins."

	<sampleInstance>
	^ (self xValues: self hundredThousandNormalSamples)
		  binNumber: 20;
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceStandardNormalDensity [
	"Gallery: Histograms (hist), second figure, second chart: the density of 100000 standard normal samples in 20 bins."

	<sampleInstance>
	^ (self xValues: self hundredThousandNormalSamples)
		  binNumber: 20;
		  normalizedAsDensity;
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceStep [
	"Gallery: Demo of the histogram function's different histtype settings (histogram_histtypes), second chart: the step density of the same samples, unfilled."

	<sampleInstance>
	^ (self xValues: self histTypesSamples)
		  binNumber: 20;
		  normalizedAsDensity;
		  displayedAsOutlines;
		  faceColor: (MRQualitativePalette set1 colorAt: 3);
		  alpha: 0.75;
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceStepFilled [
	"Gallery: Demo of the histogram function's different histtype settings (histogram_histtypes), first chart: a filled step density of 100 normal samples, half transparent."

	<sampleInstance>
	^ (self xValues: self histTypesSamples)
		  binNumber: 20;
		  normalizedAsDensity;
		  displayedAsAreas;
		  faceColor: (MRQualitativePalette set1 colorAt: 3);
		  alpha: 0.75;
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceUnequalBins [
	"Gallery: Demo of the histogram function's different histtype settings (histogram_histtypes), fourth chart: a bar density on unequally spaced bin edges."

	<sampleInstance>
	^ (self xValues: self histTypesSamples)
		  binEdges: #( 100 150 180 195 205 220 250 300 );
		  normalizedAsDensity;
		  displayedAsBars;
		  width: 0.8;
		  yourself
]

{ #category : 'instances' }
MRHistogramPlot class >> instanceWeighted [
	"Answer a histogram of the 1000 standard normal samples between 0 and 3, each weighing 0.5 (see `MRHistogramPlot>>range:` and `MRHistogramPlot>>weights:`)."

	<sampleInstance>
	| samples |
	samples := self thousandNormalSamples.
	^ (self xValues: samples)
		  binNumber: 20;
		  range: #( 0 3 );
		  weights: (samples collect: [ :each | 0.5 ]);
		  yourself
]

{ #category : 'private - demo' }
MRHistogramPlot class >> normalSamples: aCount from: aRandom [
	"Answer aCount samples of the standard normal distribution drawn from aRandom."

	^ (1 to: aCount) collect: [ :each | aRandom nextNormal ]
]

{ #category : 'private - demo' }
MRHistogramPlot class >> normalSamples: aCount mean: aMean deviation: aDeviation from: aRandom [
	"Answer aCount samples of the normal distribution of aMean and aDeviation drawn from aRandom."

	^ (1 to: aCount) collect: [ :each | aRandom nextNormalMean: aMean deviation: aDeviation ]
]

{ #category : 'description' }
MRHistogramPlot class >> parametersOn: aBuilder [

	(aBuilder choice: #arrangement)
		option: #grouped send: #beGrouped;
		option: #stacked send: #beStacked;
		option: #overlaid send: #beOverlaid;
		default: #grouped;
		baseExample: self class >> #baseShiftedDistributions;
		help: 'Put the bars of the datasets side by side in each bin, on top of each other, or over each other on whole bins.'.
	(aBuilder choice: #shape)
		option: #bars send: #displayedAsBars;
		option: #areas send: #displayedAsAreas;
		option: #outlines send: #displayedAsOutlines;
		default: #bars;
		baseExample: self class >> #baseShiftedDistributions;
		help:
			'Draw a box per bin, one filled shape per dataset, or one open line per dataset. Areas and outlines cannot be grouped: they are then overlaid.'.
	(aBuilder choice: #orientation)
		option: #vertical send: #beVertical;
		option: #horizontal send: #beHorizontal;
		default: #vertical;
		help: 'Stand the bars up, or lay them along the x axis with the bins on the y axis.'.
	(aBuilder number: #width:)
		default: 1;
		minimum: 0.1;
		maximum: 1;
		step: 0.1;
		showing: #( 0.5 0.8 1 );
		baseExample: self class >> #baseShiftedDistributions;
		help: 'Give each group of bars this part of its bin.'.
	(aBuilder number: #barGap:)
		default: 0;
		minimum: 0;
		maximum: 0.9;
		step: 0.1;
		showing: #( 0 0.1 0.3 );
		baseExample: self class >> #baseShiftedDistributions;
		help: 'Leave this fraction of the slot of each bar empty, so that the bars do not touch.'.
	(aBuilder number: #binNumber:)
		default: 10;
		minimum: 1;
		step: 1;
		showing: #( 5 40 );
		help: 'Cut the values into this number of bins of equal width.'.
	(aBuilder choice: #normalization)
		option: #counts send: #normalizedAsCounts;
		option: #probabilities send: #normalizedAsProbabilities;
		option: #percents send: #normalizedAsPercents;
		option: #density send: #normalizedAsDensity;
		default: #counts;
		help:
			'Show in each bin the number of values, their fraction, their percentage, or their fraction divided by the bin width so that the area is 1.'.
	(aBuilder boolean: #cumulative:)
		default: false;
		help: 'Show in each bin the count of the values up to its end.'.
	(aBuilder boolean: #log:)
		default: false;
		help: 'Use a logarithmic scale for the counts.'.
	super parametersOn: aBuilder
]

{ #category : 'private - demo' }
MRHistogramPlot class >> shiftedDatasets [
	"Answer three datasets of 1000 normal samples centered on 0, 1.5 and 3, so that they overlap in part."

	| random |
	random := self demoRandom.
	^ #( 0 1.5 3 ) collect: [ :center | (self normalSamples: 1000 from: random) collect: [ :each | each + center ] ]
]

{ #category : 'private - demo' }
MRHistogramPlot class >> show: aHistogram titled: aString [
	"Show aHistogram alone in a chart with a legend, titled aString, in its own figure."

	| figure |
	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: (MRChart new
		 addPlotter: aHistogram;
		 title: aString;
		 legend;
		 yourself).
	^ figure show: aString
]

{ #category : 'private - demo' }
MRHistogramPlot class >> stylesDemoColors [
	"Answer the colors of the multihist style demo, one per dataset."

	^ #( 3 1 2 ) collect: [ :each | MRQualitativePalette set1 colorAt: each ]
]

{ #category : 'private - demo' }
MRHistogramPlot class >> thousandNormalSamples [
	"Answer the 1000 standard normal samples of the interaction and option demos."

	^ self normalSamples: 1000 from: self demoRandom
]

{ #category : 'private - demo' }
MRHistogramPlot class >> threeDatasets [
	"Answer the three datasets of 1000 standard normal samples of the multihist demos."

	| random |
	random := self demoRandom.
	^ (1 to: 3) collect: [ :each | self normalSamples: 1000 from: random ]
]

{ #category : 'instance creation' }
MRHistogramPlot class >> xValues: aCollection [
	"Answer a histogram of aCollection: numbers, or one collection of numbers per dataset (see `MRHistogramPlot>>xValues:`)."

	^ self new
		  xValues: aCollection;
		  yourself
]

{ #category : 'private - computing' }
MRHistogramPlot >> accumulate: aRow [
	"Answer the running sums of aRow, from the last bin when cumulative is negative. Densities are first multiplied by the bin widths, so that the last sum is 1."

	| values sum sums |
	values := normalization = #density
		          ifTrue: [ aRow with: self binWidths collect: [ :value :binWidth | value * binWidth ] ]
		          ifFalse: [ aRow ].
	self accumulatesBackward ifTrue: [ values := values reversed ].
	sum := 0.
	sums := values collect: [ :each | sum := sum + each ].
	^ self accumulatesBackward
		  ifTrue: [ sums reversed ]
		  ifFalse: [ sums ]
]

{ #category : 'private - computing' }
MRHistogramPlot >> accumulatesBackward [

	^ cumulative isNumber and: [ cumulative < 0 ]
]

{ #category : 'accessing - options' }
MRHistogramPlot >> align [

	^ align
]

{ #category : 'accessing - options' }
MRHistogramPlot >> align: aSymbol [
	"Set where bars are centered: #left (on the left edge of their bin), #mid (in the middle) or #right (on the right edge)."

	align := aSymbol.
	self refresh
]

{ #category : 'private - patches' }
MRHistogramPlot >> alignOffsetFor: aBinWidth [

	^ align = #mid
		  ifTrue: [ aBinWidth / 2 ]
		  ifFalse: [
			  align = #right
				  ifTrue: [ aBinWidth ]
				  ifFalse: [ 0 ] ]
]

{ #category : 'axes' }
MRHistogramPlot >> allPatches [
	"Answer the patches of all my datasets in one collection."

	^ patches flatCollect: [ :each | each ]
]

{ #category : 'accessing - style' }
MRHistogramPlot >> alpha [

	^ alpha
]

{ #category : 'accessing' }
MRHistogramPlot >> arrangement [
	"Answer how my datasets share the bins: #grouped, #stacked or #overlaid."

	^ arrangement
]

{ #category : 'accessing' }
MRHistogramPlot >> barGap [

	^ barGap
]

{ #category : 'options' }
MRHistogramPlot >> barGap: aNumber [
	"Leave this fraction of the slot of each bar empty, half on each side, so that the bars do not touch (0 by default): side by side, the bars of a bin; stacked or overlaid, the columns of neighbouring bins. width: sets the part of its bin a group of bars takes. As MRBarPlot>>barGap:."

	(aNumber >= 0 and: [ aNumber < 1 ]) ifFalse: [ ^ self error: 'The bar gap is a fraction of a slot, from 0 to less than 1' ].
	barGap := aNumber.
	self refresh
]

{ #category : 'private - patches' }
MRHistogramPlot >> barGeometry [
	"Answer, per bin, the width of the bars (#widths: their slot less the bar gap), the shift from one dataset to the next (#steps: a slot when side by side, 0 otherwise) and the offset of the center of the first bar from the left edge (#offsets)."

	| count ratio totals slots steps offsets |
	count := datasets size.
	ratio := self barWidthRatio.
	totals := self binWidths.
	self isSideBySide
		ifTrue: [
			slots := totals collect: [ :each | ratio * each / count ].
			steps := slots.
			offsets := totals collect: [ :each | -0.5 * ratio * each * (1 - (1 / count)) ] ]
		ifFalse: [
			slots := totals collect: [ :each | ratio * each ].
			steps := totals collect: [ :each | 0 ].
			offsets := totals collect: [ :each | 0 ] ].
	^ Dictionary new
		  at: #widths put: (slots collect: [ :each | each * (1 - barGap) ]);
		  at: #steps put: steps;
		  at: #offsets put: (offsets with: totals collect: [ :offset :each | offset + (self alignOffsetFor: each) ]);
		  yourself
]

{ #category : 'private - patches' }
MRHistogramPlot >> barWidthRatio [
	"Answer the part of its bin a bar group takes."

	^ width
]

{ #category : 'options' }
MRHistogramPlot >> beGrouped [
	"Put the bars of my datasets side by side in each bin, the default. Areas and outlines cannot be split within a bin: grouped, they are overlaid."

	arrangement := #grouped.
	self refresh
]

{ #category : 'options' }
MRHistogramPlot >> beHorizontal [
	"Lay the bars along the x axis, the bins on the y axis. As MRBarPlot>>beHorizontal."

	isHorizontal := true.
	self refresh
]

{ #category : 'options' }
MRHistogramPlot >> beOverlaid [
	"Draw each dataset over whole bins and from the bottom, over the previous one: later datasets can hide earlier ones, which alpha: can make visible."

	arrangement := #overlaid.
	self refresh
]

{ #category : 'options' }
MRHistogramPlot >> beStacked [
	"Draw each dataset on top of the previous one, so that the top of the last one is the sum of all."

	arrangement := #stacked.
	self refresh
]

{ #category : 'options' }
MRHistogramPlot >> beVertical [
	"Stand the bars up, the bins on the x axis, the default. As MRBarPlot>>beVertical."

	isHorizontal := false.
	self refresh
]

{ #category : 'accessing - results' }
MRHistogramPlot >> binEdges [
	"Answer the edges of the bins, shared by all datasets."

	^ edges
]

{ #category : 'options' }
MRHistogramPlot >> binEdges: aCollection [
	"Put the bins between the increasing edges of aCollection, so they can have different widths; the range is then ignored. This replaces the number of bins or the strategy set before."

	binning := MREdgeBinning edges: aCollection.
	self refresh
]

{ #category : 'options' }
MRHistogramPlot >> binNumber: anInteger [
	"Cut the values, or the range when one is set, into anInteger bins of equal width. A new histogram has 10. This replaces the edges or the strategy set before."

	binning := MREqualBinning count: anInteger.
	self refresh
]

{ #category : 'options' }
MRHistogramPlot >> binStrategy: aSymbol [
	"Let a rule compute the bin width from the values, as numpy: #auto, #fd, #doane, #scott, #rice, #sturges or #sqrt (MRStrategyBinning strategies). It cannot be used with weights. This replaces the number of bins or the edges set before."

	binning := MRStrategyBinning strategy: aSymbol.
	self refresh
]

{ #category : 'private - computing' }
MRHistogramPlot >> binWidths [

	^ (1 to: edges size - 1) collect: [ :index | (edges at: index + 1) - (edges at: index) ]
]

{ #category : 'accessing' }
MRHistogramPlot >> binning [
	"Answer how my bins are chosen: a `MREqualBinning`, a `MREdgeBinning` or a `MRStrategyBinning`."

	^ binning
]

{ #category : 'accessing - options' }
MRHistogramPlot >> bottom [

	^ bottom
]

{ #category : 'accessing - options' }
MRHistogramPlot >> bottom: aNumberOrCollection [
	"Set where the bars start: one value, or one value per bin."

	bottom := aNumberOrCollection.
	self refresh
]

{ #category : 'private - computing' }
MRHistogramPlot >> bottomValues [
	"Answer where the patches start, one value per bin."

	bottom ifNil: [ ^ Array new: edges size - 1 withAll: 0 ].
	bottom isNumber ifTrue: [ ^ Array new: edges size - 1 withAll: bottom ].
	^ bottom asArray
]

{ #category : 'accessing - style' }
MRHistogramPlot >> color [

	^ color
]

{ #category : 'accessing - style' }
MRHistogramPlot >> color: aColorOrCollection [
	"Set the color of the datasets: one color, or one per dataset. Without it, the datasets take the next colors of the palette of my chart."

	color := aColorOrCollection.
	self refresh
]

{ #category : 'private - style' }
MRHistogramPlot >> colorAt: aDatasetIndex [

	^ (self setting: color at: aDatasetIndex) ifNil: [ defaultColors at: aDatasetIndex - 1 \\ defaultColors size + 1 ]
]

{ #category : 'axes' }
MRHistogramPlot >> colorCount [
	"Answer one color of the palette per dataset."

	^ datasets size
]

{ #category : 'private - computing' }
MRHistogramPlot >> compute [
	"Compute the bin edges and the values of the bins (tops). Raise an error when the weights do not match the values."

	datasets ifEmpty: [
		edges := #(  ).
		tops := #(  ).
		^ self ].
	weights checkMatch: datasets.
	edges := binning edgesFor: (datasets flatCollect: [ :each | each ]) weights: weights concatenated range: range.
	tops := self topsIn: edges
]

{ #category : 'accessing - results' }
MRHistogramPlot >> counts [
	"Answer the values of the bins: an array for one dataset, an array of arrays for several. Stacked datasets answer their running sums."

	^ self isSingleDataset
		  ifTrue: [ tops ifEmpty: [ #(  ) ] ifNotEmpty: [ tops first ] ]
		  ifFalse: [ tops ]
]

{ #category : 'accessing - options' }
MRHistogramPlot >> cumulative [

	^ cumulative
]

{ #category : 'accessing - options' }
MRHistogramPlot >> cumulative: aBooleanOrNumber [
	"When true, each bin also counts the bins before it; a negative number accumulates from the last bin."

	cumulative := aBooleanOrNumber.
	self refresh
]

{ #category : 'accessing - data' }
MRHistogramPlot >> datasets [

	^ datasets
]

{ #category : 'private - data' }
MRHistogramPlot >> datasetsOf: aCollection [
	"Answer aCollection as an array of datasets, each an array: one dataset when it is flat, one per element otherwise.
	A flat collection is wrapped in a one-element list, and a nested one is kept as it is. The values and the weights are both cut this way."

	(self isFlat: aCollection) ifTrue: [ ^ { aCollection asArray } ].
	^ aCollection asArray collect: [ :each | each asArray ]
]

{ #category : 'options' }
MRHistogramPlot >> displayedAsAreas [
	"Draw each dataset as one filled shape under the tops of its bins, with a single contour."

	shape := #areas.
	self refresh
]

{ #category : 'options' }
MRHistogramPlot >> displayedAsBars [
	"Draw one filled box per bin and dataset, the default."

	shape := #bars.
	self refresh
]

{ #category : 'options' }
MRHistogramPlot >> displayedAsOutlines [
	"Draw each dataset as one open line along the tops of its bins, in its color, with nothing filled: several datasets stay visible over each other."

	shape := #outlines.
	self refresh
]

{ #category : 'accessing - style' }
MRHistogramPlot >> edgeColor [

	^ edgeColor
]

{ #category : 'accessing - style' }
MRHistogramPlot >> edgeColor: aColorOrCollection [
	"Set the outline color of the patches, one or one per dataset. Bars have no outline by default."

	edgeColor := aColorOrCollection.
	self refresh
]

{ #category : 'private - style' }
MRHistogramPlot >> edgeColorAt: aDatasetIndex [
	"Answer the outline color of a dataset, nil for none: outlines are drawn with their color, bars and areas only when edgeColor: is given."

	^ (self setting: edgeColor at: aDatasetIndex) ifNil: [ self isFilled ifFalse: [ self colorAt: aDatasetIndex ] ]
]

{ #category : 'accessing - style' }
MRHistogramPlot >> faceColor [

	^ faceColor
]

{ #category : 'accessing - style' }
MRHistogramPlot >> faceColor: aColorOrCollection [
	"Set the fill color of the patches, one or one per dataset, instead of their color."

	faceColor := aColorOrCollection.
	self refresh
]

{ #category : 'private - style' }
MRHistogramPlot >> faceColorAt: aDatasetIndex [
	"Answer the fill color of a dataset, nil when not filled. An unfilled step ignores faceColor:."

	self isFilled ifFalse: [ ^ nil ].
	^ (self setting: faceColor at: aDatasetIndex) ifNil: [ self colorAt: aDatasetIndex ]
]

{ #category : 'initialization' }
MRHistogramPlot >> initialize [

	super initialize.
	datasets := #(  ).
	binning := MREqualBinning count: 10.
	weights := MRNoWeights new.
	normalization := #counts.
	cumulative := false.
	arrangement := #grouped.
	shape := #bars.
	align := #mid.
	isHorizontal := false.
	barGap := 0.
	width := 1.
	log := false.
	lineWidth := 1.
	lineStyle := #solid.
	edges := #(  ).
	tops := #(  )
]

{ #category : 'private - computing' }
MRHistogramPlot >> isCumulative [

	^ cumulative isNumber
		  ifTrue: [ cumulative ~= 0 ]
		  ifFalse: [ cumulative ]
]

{ #category : 'private - style' }
MRHistogramPlot >> isFilled [
	"Answer whether my patches are filled: all shapes but outlines."

	^ shape ~= #outlines
]

{ #category : 'private - data' }
MRHistogramPlot >> isFlat: aCollection [
	"Answer whether aCollection is one dataset, numbers, rather than a collection of datasets: empty, or starting with a number."

	^ aCollection isEmpty or: [ aCollection first isNumber ]
]

{ #category : 'accessing - options' }
MRHistogramPlot >> isHorizontal [
	"Answer whether my bars grow along the x axis (see beHorizontal)."

	^ isHorizontal
]

{ #category : 'testing' }
MRHistogramPlot >> isSideBySide [
	"Answer whether the bars of my datasets share each bin side by side: only bars can be grouped."

	^ arrangement = #grouped and: [ shape = #bars ]
]

{ #category : 'accessing - data' }
MRHistogramPlot >> isSingleDataset [
	"Answer whether my values (xValues) are one collection of numbers rather than a collection of datasets."

	^ x isNil or: [ self isFlat: x ]
]

{ #category : 'accessing - options' }
MRHistogramPlot >> isStacked [
	"Answer whether my datasets are stacked on each other (see beStacked)."

	^ arrangement = #stacked
]

{ #category : 'accessing - style' }
MRHistogramPlot >> label [

	^ label
]

{ #category : 'private - style' }
MRHistogramPlot >> labelAt: aDatasetIndex [

	^ self setting: label at: aDatasetIndex
]

{ #category : 'axes' }
MRHistogramPlot >> legendEntries [
	"Answer, for each dataset with a label, its label and a swatch drawn like its patches."

	tops ifEmpty: [ ^ #(  ) ].
	^ (1 to: datasets size)
	select: [ :index | (self labelAt: index) isNotNil ]
	thenCollect: [ :index | (self labelAt: index) asString -> (self newSwatchFor: index) ]
]

{ #category : 'accessing - style' }
MRHistogramPlot >> lineStyle [

	^ lineStyle
]

{ #category : 'accessing - style' }
MRHistogramPlot >> lineStyles: aCollectionOfSymbols [
	"Give each dataset its line style, in order: #solid, #dashed, #dotted or #dashdot. The lineStyle... messages give all of them the same style."

	self setLineStyle: aCollectionOfSymbols
]

{ #category : 'accessing - style' }
MRHistogramPlot >> lineWidth [

	^ lineWidth
]

{ #category : 'accessing - style' }
MRHistogramPlot >> lineWidth: aNumberOrCollection [
	"Set the width of the outlines in points (1 by default), one or one per dataset."

	lineWidth := aNumberOrCollection.
	self refresh
]

{ #category : 'accessing - options' }
MRHistogramPlot >> log [

	^ log
]

{ #category : 'accessing - options' }
MRHistogramPlot >> log: aBoolean [
	"When true, the value axis of my chart uses a log scale."

	log := aBoolean.
	self refresh
]

{ #category : 'axes' }
MRHistogramPlot >> logAxes [
	"With log true, my value axis is on a log scale."

	log ifFalse: [ ^ #(  ) ].
	^ isHorizontal
		  ifTrue: [ #( #x ) ]
		  ifFalse: [ #( #y ) ]
]

{ #category : 'private - patches' }
MRHistogramPlot >> newBarAt: aBinIndex dataset: aDatasetIndex amount: aNumber bounds: aRectangle [

	| bar |
	bar := MRRectanglePatch new
		       plotter: self;
		       dataset: aDatasetIndex;
		       bin: aBinIndex;
		       amount: aNumber;
		       dataBounds: aRectangle;
		       yourself.
	self style: bar.
	^ bar
]

{ #category : 'private - patches' }
MRHistogramPlot >> newBars [
	"Answer the bars of each dataset: side by side in each bin for #bar, on top of each other when stacked."

	| geometry bottoms previousTops |
	geometry := self barGeometry.
	bottoms := self bottomValues.
	previousTops := Array new: bottoms size withAll: 0.
	^ tops withIndexCollect: [ :row :datasetIndex |
		  | bars |
		  bars := row withIndexCollect: [ :top :binIndex |
			          | center half base height |
			          center := (edges at: binIndex) + ((geometry at: #offsets) at: binIndex)
			                    + (datasetIndex - 1 * ((geometry at: #steps) at: binIndex)).
			          half := ((geometry at: #widths) at: binIndex) / 2.
			          base := (bottoms at: binIndex) + (previousTops at: binIndex).
			          height := top - (previousTops at: binIndex).
			          self
				          newBarAt: binIndex
				          dataset: datasetIndex
				          amount: height
				          bounds: (Rectangle encompassing: {
					           (self oriented: center - half @ base).
					           (self oriented: center + half @ (base + height)) }) ].
		  self isStacked ifTrue: [ previousTops := row copy ].
		  bars ]
]

{ #category : 'private - computing' }
MRHistogramPlot >> newPatches [
	"Answer, for each dataset, the patches drawing it: one bar per bin, or one area or outline."

	tops ifEmpty: [ ^ #(  ) ].
	^ shape = #bars
		  ifTrue: [ self newBars ]
		  ifFalse: [ self newSteps ]
]

{ #category : 'private - patches' }
MRHistogramPlot >> newStepFor: aDatasetIndex top: aTopRow base: aBaseRow shift: aNumber [

	| points step |
	points := OrderedCollection new.
	points add: edges first @ aBaseRow first.
	aTopRow withIndexDo: [ :each :index |
		points
			add: (edges at: index) @ each;
			add: (edges at: index + 1) @ each ].
	points add: edges last @ aBaseRow last.
	self isFilled ifTrue: [
		aBaseRow size to: 1 by: -1 do: [ :index |
			points
				add: (edges at: index + 1) @ (aBaseRow at: index);
				add: (edges at: index) @ (aBaseRow at: index) ] ].
	step := MRPolygonPatch new
		        plotter: self;
		        dataset: aDatasetIndex;
		        closed: self isFilled;
		        dataVertices: (points collect: [ :each | self oriented: each x + aNumber @ each y ]);
		        yourself.
	self style: step.
	^ step
]

{ #category : 'private - patches' }
MRHistogramPlot >> newSteps [
	"Answer one outline per dataset: it starts and ends on its base (the bottom, or the previous dataset when stacked)."

	| shift bottoms base |
	shift := align = #left
		         ifTrue: [ edges second - edges first / -2 ]
		         ifFalse: [
			         align = #right
				         ifTrue: [ edges second - edges first / 2 ]
				         ifFalse: [ 0 ] ].
	bottoms := self bottomValues.
	base := bottoms.
	^ tops withIndexCollect: [ :row :datasetIndex |
		  | top step |
		  top := row with: bottoms collect: [ :value :each | value + each ].
		  step := self
			          newStepFor: datasetIndex
			          top: top
			          base: base
			          shift: shift.
		  self isStacked ifTrue: [ base := top ].
		  { step } ]
]

{ #category : 'private - legend' }
MRHistogramPlot >> newSwatchFor: aDatasetIndex [

	| swatch |
	swatch := BlElement new
		          extent: 20 @ 10;
		          yourself.
	self paint: swatch dataset: aDatasetIndex.
	^ swatch
]

{ #category : 'accessing' }
MRHistogramPlot >> normalization [
	"Answer how the bins are normalized: #counts, #probabilities, #percents or #density."

	^ normalization
]

{ #category : 'private - computing' }
MRHistogramPlot >> normalize: aRow total: aNumber [
	"Answer the values of aRow, one per bin, normalized as I am told, aNumber being the count of all the values."

	aNumber = 0 ifTrue: [ ^ aRow ].
	normalization = #probabilities ifTrue: [ ^ aRow collect: [ :each | each / aNumber ] ].
	normalization = #percents ifTrue: [ ^ aRow collect: [ :each | each * 100 / aNumber ] ].
	normalization = #density ifTrue: [ ^ aRow with: self binWidths collect: [ :each :binWidth | each / aNumber / binWidth ] ].
	^ aRow
]

{ #category : 'options - normalization' }
MRHistogramPlot >> normalizedAsCounts [
	"Give each bin the number of values in it, the default. Plotly's histnorm=''."

	normalization := #counts.
	self refresh
]

{ #category : 'options - normalization' }
MRHistogramPlot >> normalizedAsDensity [
	"Give each bin the fraction of the values in it divided by its width, so that the area of the histogram is 1 and a density curve can be drawn over it. Plotly's histnorm='probability density', numpy's and matplotlib's density=True."

	normalization := #density.
	self refresh
]

{ #category : 'options - normalization' }
MRHistogramPlot >> normalizedAsPercents [
	"Give each bin the percentage of the values in it, so that the bins sum to 100. Plotly's histnorm='percent'."

	normalization := #percents.
	self refresh
]

{ #category : 'options - normalization' }
MRHistogramPlot >> normalizedAsProbabilities [
	"Give each bin the fraction of the values in it, so that the bins sum to 1. Plotly's histnorm='probability'."

	normalization := #probabilities.
	self refresh
]

{ #category : 'private - patches' }
MRHistogramPlot >> oriented: aPoint [
	"Answer aPoint, given as (bin position @ value), in data coordinates: swapped for horizontal histograms."

	^ isHorizontal
		  ifTrue: [ aPoint y @ aPoint x ]
		  ifFalse: [ aPoint ]
]

{ #category : 'private - style' }
MRHistogramPlot >> paint: anElement dataset: aDatasetIndex [
	"Give anElement the fill, outline and opacity of a dataset."

	| face edge |
	face := self faceColorAt: aDatasetIndex.
	edge := self edgeColorAt: aDatasetIndex.
	anElement background: (face ifNil: [ Color transparent ]).
	edge ifNotNil: [
		anElement border: (BlBorder builder
			 paint: edge;
			 width: (self setting: lineWidth at: aDatasetIndex) * self class pixelsPerPoint;
			 dashArray: (self class dashArrays at: (self setting: lineStyle at: aDatasetIndex));
			 build) ].
	alpha ifNotNil: [ anElement opacity: alpha ]
]

{ #category : 'accessing' }
MRHistogramPlot >> patches [
	"Answer the patches drawing the histogram: for one dataset its patches, for several an array of them per dataset."

	^ self isSingleDataset
		  ifTrue: [ patches ifEmpty: [ #(  ) ] ifNotEmpty: [ patches first ] ]
		  ifFalse: [ patches ]
]

{ #category : 'accessing - options' }
MRHistogramPlot >> range [

	^ range
]

{ #category : 'accessing - options' }
MRHistogramPlot >> range: aCollectionOrNil [
	"Set the lower and upper values covered by the bins; values outside are ignored."

	range := aCollectionOrNil.
	self refresh
]

{ #category : 'private - computing' }
MRHistogramPlot >> runningSumsOf: aCollectionOfRows [

	| sum |
	sum := nil.
	^ aCollectionOfRows collect: [ :each | sum := sum ifNil: [ each copy ] ifNotNil: [ sum with: each collect: [ :a :b | a + b ] ] ]
]

{ #category : 'private - style' }
MRHistogramPlot >> setLineStyle: aSymbolOrCollection [

	lineStyle := aSymbolOrCollection.
	self refresh
]

{ #category : 'accessing' }
MRHistogramPlot >> shape [
	"Answer what each dataset is drawn as: #bars, #areas or #outlines."

	^ shape
]

{ #category : 'axes' }
MRHistogramPlot >> stickyValuesOn: anAxis [
	"Answer the values autoscaling margins must not go past on anAxis: the bottoms of the bins on the value axis."

	^ anAxis = #y = isHorizontal not
		  ifTrue: [ self bottomValues asSet asArray ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'private - style' }
MRHistogramPlot >> style: aPatch [
	"Give aPatch the look and the interaction handlers of its dataset."

	self paint: aPatch dataset: aPatch dataset.
	patchHandlers do: [ :each | self addHandler: each to: aPatch ]
]

{ #category : 'private - computing' }
MRHistogramPlot >> topsIn: anArrayOfEdges [
	"Answer the values of the bins of each dataset in anArrayOfEdges: their counts, summed when stacked, then normalized (per dataset when not stacked, together when stacked: by the total of the top row), then accumulated when cumulative."

	| result |
	result := datasets withIndexCollect: [ :each :index |
		          MRHistogramBinning countsOf: each weights: (weights ofDataset: index) in: anArrayOfEdges ].
	self isStacked
		ifTrue: [
			| total |
			result := self runningSumsOf: result.
			total := result last sum: [ :each | each ].
			result := result collect: [ :each | self normalize: each total: total ] ]
		ifFalse: [ result := result collect: [ :each | self normalize: each total: (each sum: [ :count | count ]) ] ].
	self isCumulative ifTrue: [ result := result collect: [ :each | self accumulate: each ] ].
	^ result
]

{ #category : 'accessing - data' }
MRHistogramPlot >> weights [
	"Answer the weights of my values, a `MRWeights`: `MRNoWeights` unless weights: was sent."

	^ weights
]

{ #category : 'accessing - data' }
MRHistogramPlot >> weights: aCollection [
	"Set a weight for each value, shaped as my values (xValues:): one number per value of a single dataset, or one collection of numbers per dataset. Each value counts for its weight instead of 1."

	weights := MRGivenWeights perDataset: (self datasetsOf: aCollection).
	self refresh
]

{ #category : 'accessing - options' }
MRHistogramPlot >> width [

	^ width
]

{ #category : 'accessing - options' }
MRHistogramPlot >> width: aNumber [
	"Set the part of its bin a group of bars takes, from more than 0 to 1 (1 by default: the bins touch, as in a classic histogram). As MRBarPlot>>width:, in fractions of a bin since bins can have different widths."

	(aNumber > 0 and: [ aNumber <= 1 ]) ifFalse: [ ^ self error: 'The width is a fraction of a bin, from more than 0 to 1' ].
	width := aNumber.
	self refresh
]

{ #category : 'accessing - data' }
MRHistogramPlot >> xValues [

	^ x
]

{ #category : 'accessing - data' }
MRHistogramPlot >> xValues: aCollection [
	"Set the data: a collection of numbers, or a collection of such collections (one dataset each, of any size)."

	x := aCollection.
	datasets := self datasetsOf: aCollection.
	self refresh
]
