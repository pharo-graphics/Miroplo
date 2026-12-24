"
I hold the histograms of the Plotly gallery (https://plotly.com/python/histograms/), one example per section Miroplo can draw, with Plotly's data, so that Miroplo's histogram API can be compared with Plotly's. I am the histogram counterpart of `MRBarPlotPlotlyExamples`.

## Examples

```
MRHistogramPlotlyExamples exampleBasic.
MRHistogramPlotlyExamples exampleNumberOfBins.
MRHistogramPlotlyExamples exampleNormalization.
MRHistogramPlotlyExamples exampleProbability.
MRHistogramPlotlyExamples exampleAspect.
MRHistogramPlotlyExamples exampleHorizontal.
MRHistogramPlotlyExamples exampleOverlaid.
MRHistogramPlotlyExamples exampleStacked.
MRHistogramPlotlyExamples exampleStyled.
MRHistogramPlotlyExamples exampleCumulative.
MRHistogramPlotlyExamples exampleSharedBins.
MRHistogramPlotlyExamples exampleCounts.
MRHistogramPlotlyExamples exampleBySex
```

## Design Rationale

- Each example builds its histogram with a `basePlotly…` method, then its chart and figure (`MRFigure`). The `basePlotly…` methods are marked `<baseExampleOf: #MRHistogram>`: they are listed among the base examples of `MRHistogram`, in the studio (`MRStudioPresenter`) next to `MRHistogram class>>baseShiftedDistributions`. They answer the plot only, and name their classes, since the studio copies their body as code.
- The data are Plotly's: the total bills of its tips dataset (`tipsBills`, `tipsBillsOfWomen`, `tipsBillsOfMen`), and normal samples standing for `np.random.randn`, from a seeded generator so that the examples draw the same each time.
- When Miroplo cannot yet draw everything Plotly shows, the example draws what it can and its comment says what is missing: the list of what remains to do.
- Plotly's `barmode` overlay and stack are `beOverlaid` and `beStacked`, its `bargap` is `1 - width:`, its `bargroupgap` is `barGap:`, its `xbins` are `binEdges:`, `histnorm` 'probability', 'percent' and 'probability density' are `normalizedAsProbabilities`, `normalizedAsPercents` and `normalizedAsDensity`, `cumulative_enabled` is `cumulative: true`, `log_y` is `log: true`. The datasets of a histogram always share their bins, so Plotly's `bingroup` is not needed.
- Left out: the sections on categorical data and category order (counting categories is a bar plot), dates and custom date bins (no date axis), other aggregation functions (`histfunc`), marginal plots, patterns, text on the bars, and the Dash and See also sections.

## Usage

I have no instances: evaluate and inspect my class-side examples, or send `show:` to their figure for a window.
"
Class {
	#name : 'MRHistogramPlotlyExamples',
	#superclass : 'Object',
	#category : 'Miroplo-Histogram',
	#package : 'Miroplo',
	#tag : 'Histogram'
}

{ #category : 'base examples' }
MRHistogramPlotlyExamples class >> basePlotlyAspect [
	"Plotly Aspect of the histogram plot: translucent indian red bars on a logarithmic scale."

	<baseExampleOf: #MRHistogram>
	^ (MRHistogram xValues: MRHistogramPlotlyExamples tipsBills)
		"opacity=0.8: let the grid and the other plots show through the bars."
		alpha: 0.8;
		"log_y=True: a logarithmic scale for the counts."
		log: true;
		"color_discrete_sequence=['indianred']."
		faceColor: (Color r: 205 g: 92 b: 92 range: 255);
		yourself
]

{ #category : 'base examples' }
MRHistogramPlotlyExamples class >> basePlotlyBasic [
	"Plotly Basic Histogram: 500 standard normal values."

	<baseExampleOf: #MRHistogram>
	"go.Histogram(x=np.random.randn(500)): the values are counted in 10 bins of equal width, the default."
	^ MRHistogram xValues: (MRHistogramPlotlyExamples normalSamples: 500 shiftedBy: 0)
]

{ #category : 'base examples' }
MRHistogramPlotlyExamples class >> basePlotlyBySex [
	"Plotly Several histograms for the different values of one column: the total bills of the tables paid by women and by men, stacked as Plotly Express does."

	<baseExampleOf: #MRHistogram>
	"color='sex': one dataset per value of the column."
	^ (MRHistogram xValues: {
			MRHistogramPlotlyExamples tipsBillsOfWomen.
			MRHistogramPlotlyExamples tipsBillsOfMen })
		"Plotly Express stacks the datasets (its barmode is 'relative')."
		beStacked;
		label: #( 'Female' 'Male' );
		yourself
]

{ #category : 'base examples' }
MRHistogramPlotlyExamples class >> basePlotlyCumulative [
	"Plotly Cumulative Histogram: 500 standard normal values, each bin counting the values up to its end."

	<baseExampleOf: #MRHistogram>
	^ (MRHistogram xValues: (MRHistogramPlotlyExamples normalSamples: 500 shiftedBy: 0))
		"cumulative_enabled=True: each bin adds the bins before it, the last one holds all the values."
		cumulative: true;
		yourself
]

{ #category : 'base examples' }
MRHistogramPlotlyExamples class >> basePlotlyHorizontal [
	"Plotly Horizontal Histogram: 500 standard normal values along the y axis."

	<baseExampleOf: #MRHistogram>
	^ (MRHistogram xValues: (MRHistogramPlotlyExamples normalSamples: 500 shiftedBy: 0))
		"go.Histogram(y=...): the bins on the y axis, the bars along the x axis."
		beHorizontal;
		yourself
]

{ #category : 'base examples' }
MRHistogramPlotlyExamples class >> basePlotlyNormalization [
	"Plotly Type of normalization: the total bills as a probability density."

	<baseExampleOf: #MRHistogram>
	^ (MRHistogram xValues: MRHistogramPlotlyExamples tipsBills)
		"histnorm='probability density': divide each count by the number of bills and by the bin width, so that the area of the bars is 1."
		normalizedAsDensity;
		yourself
]

{ #category : 'base examples' }
MRHistogramPlotlyExamples class >> basePlotlyNumberOfBins [
	"Plotly Choosing the number of bins: the total bills of the tips dataset in 20 bins."

	<baseExampleOf: #MRHistogram>
	^ (MRHistogram xValues: MRHistogramPlotlyExamples tipsBills)
		"nbins=20: cut the range of the bills into 20 bins of equal width."
		binNumber: 20;
		yourself
]

{ #category : 'base examples' }
MRHistogramPlotlyExamples class >> basePlotlyOverlaid [
	"Plotly Overlaid Histogram: two traces of 500 normal values, the second shifted by 1, over each other."

	<baseExampleOf: #MRHistogram>
	"Two traces: one dataset each, sharing their bins."
	^ (MRHistogram xValues: {
			(MRHistogramPlotlyExamples normalSamples: 500 shiftedBy: 0).
			(MRHistogramPlotlyExamples normalSamples: 500 shiftedBy: 1) })
		"barmode='overlay': each dataset on whole bins, drawn over the previous one."
		beOverlaid;
		"opacity=0.75: see the first dataset through the second."
		alpha: 0.75;
		"The names of the traces, shown in the legend."
		label: #( 'trace 0' 'trace 1' );
		yourself
]

{ #category : 'base examples' }
MRHistogramPlotlyExamples class >> basePlotlyProbability [
	"Plotly Normalized Histogram: 500 standard normal values, each bin giving the fraction of the values in it."

	<baseExampleOf: #MRHistogram>
	^ (MRHistogram xValues: (MRHistogramPlotlyExamples normalSamples: 500 shiftedBy: 0))
		"histnorm='probability': divide each count by the number of values, so that the bars sum to 1."
		normalizedAsProbabilities;
		yourself
]

{ #category : 'base examples' }
MRHistogramPlotlyExamples class >> basePlotlySharedBins [
	"Plotly Share bins between histograms: 100 and 20 random integers from 0 to 6, overlaid in the same bins."

	<baseExampleOf: #MRHistogram>
	| random |
	random := Random seed: 7.
	"np.random.randint(7, size=100) and size=20."
	^ (MRHistogram xValues: (#( 100 20 ) collect: [ :size | (1 to: size) collect: [ :each | (random nextInteger: 7) - 1 ] ]))
		"One bin per integer, centered on it. bingroup=1 is not needed: the datasets of a histogram share their bins."
		binEdges: (-0.5 to: 6.5) asArray;
		"barmode='overlay'."
		beOverlaid;
		"bargap=0.1."
		width: 0.9;
		"Plotly names the traces it is not given a name for: shown in the legend."
		label: #( 'trace 0' 'trace 1' );
		yourself
]

{ #category : 'base examples' }
MRHistogramPlotlyExamples class >> basePlotlyStacked [
	"Plotly Stacked Histograms: two traces of 2000 normal values, the second shifted by 1, on top of each other."

	<baseExampleOf: #MRHistogram>
	^ (MRHistogram xValues: {
			(MRHistogramPlotlyExamples normalSamples: 2000 shiftedBy: 0).
			(MRHistogramPlotlyExamples normalSamples: 2000 shiftedBy: 1) })
		"barmode='stack': the bar of the second dataset starts on top of the first."
		beStacked;
		label: #( 'trace 0' 'trace 1' );
		yourself
]

{ #category : 'base examples' }
MRHistogramPlotlyExamples class >> basePlotlyStyled [
	"Plotly Styled Histogram: a control and an experimental group in percents, in bins of 0.5, with gaps between and within the bins."

	<baseExampleOf: #MRHistogram>
	^ (MRHistogram xValues: {
			(MRHistogramPlotlyExamples normalSamples: 500 shiftedBy: 0).
			(MRHistogramPlotlyExamples normalSamples: 500 shiftedBy: 1) })
		"xbins=dict(start=-4, end=4, size=0.5): the edges of the bins, shared by both datasets."
		binEdges: (-4 to: 4 by: 0.5) asArray;
		"histnorm='percent': each dataset sums to 100."
		normalizedAsPercents;
		"bargap=0.2: the group of bars takes 0.8 of its bin."
		width: 0.8;
		"bargroupgap=0.1: a tenth of the slot of each bar is left empty."
		barGap: 0.1;
		alpha: 0.75;
		"marker_color of each trace."
		faceColor: {
			(Color fromHexString: 'EB89B5').
			(Color fromHexString: '330C73') };
		label: #( 'control' 'experimental' );
		yourself
]

{ #category : 'examples' }
MRHistogramPlotlyExamples class >> exampleAspect [
	"Plotly: Aspect of the histogram plot. opacity is alpha:, log_y is log: true. Complete."

	<example>
	^ self figureOf: (MRChart new
		   addPlotter: self basePlotlyAspect;
		   title: 'Histogram of bills';
		   xLabel: 'total bill';
		   yourself)
]

{ #category : 'examples' }
MRHistogramPlotlyExamples class >> exampleBasic [
	"Plotly: Basic Histogram. Complete."

	<example>
	^ self figureOf: (MRChart new
		   addPlotter: self basePlotlyBasic;
		   yourself)
]

{ #category : 'examples' }
MRHistogramPlotlyExamples class >> exampleBySex [
	"Plotly: Several histograms for the different values of one column (color='sex'). Plotly Express stacks the traces: beStacked. Complete."

	<example>
	^ self figureOf: (MRChart new
		   addPlotter: self basePlotlyBySex;
		   xLabel: 'total_bill';
		   legend;
		   yourself)
]

{ #category : 'examples' }
MRHistogramPlotlyExamples class >> exampleCounts [
	"Plotly: Accessing the counts (y-axis) values. The counts of a histogram of the total bills in bins of 5 from 0 to 55, drawn as bars at the centers of the bins, as Plotly does with np.histogram and px.bar. The width of a bar plot is in data units: 4 leaves a fifth of each bin empty, as Plotly's bargap. Complete."

	<example>
	| histogram edges centers |
	histogram := (MRHistogram xValues: self tipsBills)
		             binEdges: (0 to: 55 by: 5) asArray;
		             yourself.
	edges := histogram binEdges.
	centers := (1 to: edges size - 1) collect: [ :index | (edges at: index) + (edges at: index + 1) / 2 ].
	^ self figureOf: (MRChart new
		   addPlotter: ((MRBarPlot barXValues: centers heightValues: histogram counts)
			    width: 4;
			    yourself);
		   xLabel: 'total_bill';
		   yLabel: 'count';
		   yourself)
]

{ #category : 'examples' }
MRHistogramPlotlyExamples class >> exampleCumulative [
	"Plotly: Cumulative Histogram. cumulative_enabled is cumulative: true. Complete."

	<example>
	^ self figureOf: (MRChart new
		   addPlotter: self basePlotlyCumulative;
		   yourself)
]

{ #category : 'examples' }
MRHistogramPlotlyExamples class >> exampleHorizontal [
	"Plotly: Horizontal Histogram. Plotly's y= is beHorizontal. Complete."

	<example>
	^ self figureOf: (MRChart new
		   addPlotter: self basePlotlyHorizontal;
		   yourself)
]

{ #category : 'examples' }
MRHistogramPlotlyExamples class >> exampleNormalization [
	"Plotly: Type of normalization. histnorm='probability density' is normalizedAsDensity. Complete."

	<example>
	^ self figureOf: (MRChart new
		   addPlotter: self basePlotlyNormalization;
		   xLabel: 'total_bill';
		   yLabel: 'probability density';
		   yourself)
]

{ #category : 'examples' }
MRHistogramPlotlyExamples class >> exampleNumberOfBins [
	"Plotly: Choosing the number of bins (nbins=20). Complete."

	<example>
	^ self figureOf: (MRChart new
		   addPlotter: self basePlotlyNumberOfBins;
		   xLabel: 'total_bill';
		   yLabel: 'count';
		   yourself)
]

{ #category : 'examples' }
MRHistogramPlotlyExamples class >> exampleOverlaid [
	"Plotly: Overlaid Histogram. barmode='overlay' is beOverlaid. Complete."

	<example>
	^ self figureOf: (MRChart new
		   addPlotter: self basePlotlyOverlaid;
		   legend;
		   yourself)
]

{ #category : 'examples' }
MRHistogramPlotlyExamples class >> exampleProbability [
	"Plotly: Normalized Histogram. histnorm='probability' is normalizedAsProbabilities. Complete."

	<example>
	^ self figureOf: (MRChart new
		   addPlotter: self basePlotlyProbability;
		   yLabel: 'probability';
		   yourself)
]

{ #category : 'examples' }
MRHistogramPlotlyExamples class >> exampleSharedBins [
	"Plotly: Share bins between histograms. The datasets of a histogram always share their bins, so Plotly's bingroup is not needed; its bargap of 0.1 is width: 0.9. Complete."

	<example>
	^ self figureOf: (MRChart new
		   addPlotter: self basePlotlySharedBins;
		   yourself)
]

{ #category : 'examples' }
MRHistogramPlotlyExamples class >> exampleStacked [
	"Plotly: Stacked Histograms. barmode='stack' is beStacked. Complete."

	<example>
	^ self figureOf: (MRChart new
		   addPlotter: self basePlotlyStacked;
		   legend;
		   yourself)
]

{ #category : 'examples' }
MRHistogramPlotlyExamples class >> exampleStyled [
	"Plotly: Styled Histogram. Plotly's histnorm='percent' is normalizedAsPercents, its bargap of 0.2 is width: 0.8, its bargroupgap of 0.1 is barGap: 0.1, its xbins are binEdges:. Missing: a bin range per trace (the datasets share their bins)."

	<example>
	^ self figureOf: (MRChart new
		   addPlotter: self basePlotlyStyled;
		   title: 'Sampled Results';
		   xLabel: 'Value';
		   yLabel: 'Count';
		   legend;
		   yourself)
]

{ #category : 'private' }
MRHistogramPlotlyExamples class >> figureOf: aChart [
	"Answer a figure showing aChart alone."

	| figure |
	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: aChart.
	^ figure
]

{ #category : 'data' }
MRHistogramPlotlyExamples class >> normalSamples: aNumber shiftedBy: aShift [
	"Answer aNumber standard normal samples plus aShift, as Plotly's np.random.randn(aNumber) + aShift. The generator is seeded, so that the examples draw the same each time."

	^ (MRHistogram normalSamples: aNumber from: (Random seed: 1 + aShift)) collect: [ :each | each + aShift ]
]

{ #category : 'data' }
MRHistogramPlotlyExamples class >> tipsBills [
	"Answer the total bills of the 244 tables of Plotly's tips dataset: the total_bill column of px.data.tips()."

	^ self tipsBillsOfWomen , self tipsBillsOfMen
]

{ #category : 'data' }
MRHistogramPlotlyExamples class >> tipsBillsOfMen [
	"Answer the total bills of the 157 tables paid by a man in Plotly's tips dataset (px.data.tips())."

	^ #( 10.34 21.01 23.68 25.29 8.77 26.88 15.04 14.78 10.27 15.42 18.43 21.58 16.29 20.65 17.92 39.42 19.82 17.81 13.37 12.69 21.7
	     9.55 18.35 17.78 24.06 16.31 18.69 31.27 16.04 17.46 13.94 9.68 30.4 18.29 22.23 32.4 28.55 18.04 12.54 9.94 25.56 19.49
	     38.01 11.24 48.27 20.29 13.81 11.02 18.29 17.59 20.08 20.23 15.01 12.02 10.51 17.92 27.2 22.76 17.29 19.44 16.66 32.68 15.98
	     13.03 18.28 24.71 21.16 28.97 22.49 40.17 27.28 12.03 21.01 12.46 15.36 20.49 25.21 18.24 14.0 38.07 23.95 29.93 11.69 14.26
	     15.95 8.52 22.82 19.08 16.0 34.3 41.19 9.78 7.51 14.07 13.13 17.26 24.55 19.77 48.17 16.49 21.5 12.66 13.81 24.52 20.76
	     31.71 50.81 15.81 7.25 31.85 16.82 32.9 17.89 14.48 34.63 34.65 23.33 45.35 23.17 40.55 20.69 30.46 23.1 15.69 28.44 15.48
	     16.58 7.56 10.34 13.51 18.71 20.53 26.59 38.73 24.27 30.06 25.89 48.33 28.15 11.59 7.74 12.16 8.58 13.42 20.45 13.28 24.01
	     15.69 11.61 10.77 15.53 10.07 12.6 32.83 29.03 22.67 17.82 )
]

{ #category : 'data' }
MRHistogramPlotlyExamples class >> tipsBillsOfWomen [
	"Answer the total bills of the 87 tables paid by a woman in Plotly's tips dataset (px.data.tips())."

	^ #( 16.99 24.59 35.26 14.83 10.33 16.97 20.29 15.77 19.65 15.06 20.69 16.93 10.29 34.81 26.41 16.45 3.07 17.07 26.86 25.28 14.73
	     10.07 34.83 5.75 16.32 22.75 11.35 15.38 44.3 22.42 20.92 14.31 7.25 25.71 17.31 10.65 12.43 24.08 13.42 12.48 29.8 14.52
	     11.38 20.27 11.17 12.26 18.26 8.51 10.33 14.15 13.16 17.47 27.05 16.43 8.35 18.64 11.87 29.85 25.0 13.39 16.21 17.51 10.59
	     10.63 9.6 20.9 18.15 19.81 43.11 13.0 12.74 13.0 16.4 16.47 12.76 13.27 28.17 12.9 30.14 13.42 15.98 16.27 10.09 22.12 35.83
	     27.18 18.78 )
]
