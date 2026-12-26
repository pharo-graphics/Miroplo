"
I hold the filled area charts of the Plotly gallery (https://plotly.com/python/filled-area-plots/), one example per section Miroplo can draw, with Plotly's data, so that Miroplo's fill API (`MRFillBetweenPlot`) can be compared with Plotly's. I am the fill counterpart of `MRLinePlotPlotlyExamples`.

## Examples

```
MRFillBetweenPlotPlotlyExamples exampleBasicOverlaid.
MRFillBetweenPlotPlotlyExamples exampleOverlaidWithoutBoundaryLines.
MRFillBetweenPlotPlotlyExamples exampleInteriorFilling.
MRFillBetweenPlotPlotlyExamples exampleGradientFill.
MRFillBetweenPlotPlotlyExamples exampleSelectHoverPoints
```

## Design Rationale

- Each example builds its chart with a `basePlotly…` method, then its figure (`MRFigure`). The `basePlotly…` methods are marked `<baseExampleOf: #MRFillBetweenPlot>`: they are listed among the base examples of `MRFillBetweenPlot` in the studio (`MRStudioPresenter`). They name their classes, since the studio copies their body as code.
- Plotly's `fill='tozeroy'` is `MRFillBetweenPlot class>>xValues:y1Values:` (down to 0), `fill='tonexty'` is `MRFillBetweenPlot class>>xValues:y1Values:y2Values:` with the previous trace as y2. A Plotly fill is its line color, half transparent: `faceColor:` then `alpha: 0.5`.
- A Plotly trace also draws its line, with markers when it has few points (mode 'lines+markers', the default): an `MRLinePlot` drawn over the fill. mode 'none' draws only the fill.
- The colors are Plotly's first trace colors (#636efa, #EF553B) and its named colors.
- When Miroplo cannot yet draw everything Plotly shows, the example draws what it can and its comment says what is missing.
- Not drawn yet: the horizontal gradient of Gradient Fill (`fillgradient`; the fill is royalblue, its middle color), and the hover texts of Select Hover Points. Plotly's `fill='toself'` peaks start and end at 0, so they are areas down to 0.
- Left out: the Plotly Express sections (gapminder data frames, pattern fills), and the stacked area charts, which belong to `MRStackPlot`.

## Usage

I have no instances: evaluate and inspect my class-side examples, or send `show:` to their figure for a window.
"
Class {
	#name : 'MRFillBetweenPlotPlotlyExamples',
	#superclass : 'Object',
	#category : 'Miroplo-Fill',
	#package : 'Miroplo',
	#tag : 'Fill'
}

{ #category : 'base examples' }
MRFillBetweenPlotPlotlyExamples class >> basePlotlyBasicOverlaid [

	<baseExampleOf: #MRFillBetweenPlot>
	| blue red |
	blue := Color r: 99 g: 110 b: 250 range: 255.
	red := Color r: 239 g: 85 b: 59 range: 255.
	^ MRChart new
		addPlotter: ((MRFillBetweenPlot xValues: #( 1 2 3 4 ) y1Values: #( 0 2 3 5 ))
			faceColor: blue;
			alpha: 0.5;
			yourself);
		addPlotter: ((MRFillBetweenPlot xValues: #( 1 2 3 4 ) y1Values: #( 3 5 1 7 ) y2Values: #( 0 2 3 5 ))
			faceColor: red;
			alpha: 0.5;
			yourself);
		addPlotter: ((MRLinePlot xValues: #( 1 2 3 4 ) yValues: #( 0 2 3 5 ))
			color: blue;
			marker: MRMarker circle;
			label: 'trace 0';
			yourself);
		addPlotter: ((MRLinePlot xValues: #( 1 2 3 4 ) yValues: #( 3 5 1 7 ))
			color: red;
			marker: MRMarker circle;
			label: 'trace 1';
			yourself);
		legend;
		yourself
]

{ #category : 'base examples' }
MRFillBetweenPlotPlotlyExamples class >> basePlotlyGradientFill [

	<baseExampleOf: #MRFillBetweenPlot>
	| darkBlue |
	darkBlue := Color r: 0 g: 0 b: 139 range: 255.
	^ MRChart new
		addPlotter: ((MRFillBetweenPlot xValues: #( 1 2 3 4 ) y1Values: #( 1 6 2 6 ) y2Values: #( 3 4 8 3 ))
			faceColor: (Color r: 65 g: 105 b: 225 range: 255);
			alpha: 0.5;
			yourself);
		addPlotter: ((MRLinePlot xValues: #( 1 2 3 4 ) yValues: #( 3 4 8 3 ))
			color: darkBlue;
			yourself);
		addPlotter: ((MRLinePlot xValues: #( 1 2 3 4 ) yValues: #( 1 6 2 6 ))
			color: darkBlue;
			yourself);
		yourself
]

{ #category : 'base examples' }
MRFillBetweenPlotPlotlyExamples class >> basePlotlyInteriorFilling [

	<baseExampleOf: #MRFillBetweenPlot>
	| indigo |
	indigo := Color r: 75 g: 0 b: 130 range: 255.
	^ MRChart new
		addPlotter: ((MRFillBetweenPlot xValues: #( 1 2 3 4 ) y1Values: #( 1 6 2 6 ) y2Values: #( 3 4 8 3 ))
			faceColor: indigo;
			alpha: 0.5;
			yourself);
		addPlotter: ((MRLinePlot xValues: #( 1 2 3 4 ) yValues: #( 3 4 8 3 ))
			color: indigo;
			label: 'trace 0';
			yourself);
		addPlotter: ((MRLinePlot xValues: #( 1 2 3 4 ) yValues: #( 1 6 2 6 ))
			color: indigo;
			label: 'trace 1';
			yourself);
		legend;
		yourself
]

{ #category : 'base examples' }
MRFillBetweenPlotPlotlyExamples class >> basePlotlyOverlaidWithoutBoundaryLines [

	<baseExampleOf: #MRFillBetweenPlot>
	^ MRChart new
		addPlotter: ((MRFillBetweenPlot xValues: #( 1 2 3 4 ) y1Values: #( 0 2 3 5 ))
			faceColor: (Color r: 99 g: 110 b: 250 range: 255);
			alpha: 0.5;
			label: 'trace 0';
			yourself);
		addPlotter: ((MRFillBetweenPlot xValues: #( 1 2 3 4 ) y1Values: #( 3 5 1 7 ) y2Values: #( 0 2 3 5 ))
			faceColor: (Color r: 239 g: 85 b: 59 range: 255);
			alpha: 0.5;
			label: 'trace 1';
			yourself);
		legend;
		yourself
]

{ #category : 'base examples' }
MRFillBetweenPlotPlotlyExamples class >> basePlotlySelectHoverPoints [

	<baseExampleOf: #MRFillBetweenPlot>
	| darkViolet violet |
	darkViolet := Color r: 148 g: 0 b: 211 range: 255.
	violet := Color r: 238 g: 130 b: 238 range: 255.
	^ MRChart new
		addPlotter: ((MRFillBetweenPlot xValues: #( 0 0.5 1 1.5 2 ) y1Values: #( 0 1 2 1 0 ))
			faceColor: darkViolet;
			yourself);
		addPlotter: ((MRFillBetweenPlot xValues: #( 3 3.5 4 4.5 5 ) y1Values: #( 0 1 2 1 0 ))
			faceColor: violet;
			yourself);
		addPlotter: ((MRLinePlot xValues: #( 0 0.5 1 1.5 2 ) yValues: #( 0 1 2 1 0 ))
			color: darkViolet;
			marker: MRMarker circle;
			label: 'Points + Fills';
			yourself);
		addPlotter: ((MRLinePlot xValues: #( 3 3.5 4 4.5 5 ) yValues: #( 0 1 2 1 0 ))
			color: violet;
			marker: MRMarker circle;
			label: 'Points only';
			yourself);
		title: 'hover on points or fill';
		xLimits: #( 0 5.2 );
		yLimits: #( 0 3 );
		legend;
		yourself
]

{ #category : 'examples' }
MRFillBetweenPlotPlotlyExamples class >> exampleBasicOverlaid [

	<example>
	^ self figureOf: self basePlotlyBasicOverlaid
]

{ #category : 'examples' }
MRFillBetweenPlotPlotlyExamples class >> exampleGradientFill [

	<example>
	^ self figureOf: self basePlotlyGradientFill
]

{ #category : 'examples' }
MRFillBetweenPlotPlotlyExamples class >> exampleInteriorFilling [

	<example>
	^ self figureOf: self basePlotlyInteriorFilling
]

{ #category : 'examples' }
MRFillBetweenPlotPlotlyExamples class >> exampleOverlaidWithoutBoundaryLines [

	<example>
	^ self figureOf: self basePlotlyOverlaidWithoutBoundaryLines
]

{ #category : 'examples' }
MRFillBetweenPlotPlotlyExamples class >> exampleSelectHoverPoints [

	<example>
	^ self figureOf: self basePlotlySelectHoverPoints
]

{ #category : 'private' }
MRFillBetweenPlotPlotlyExamples class >> figureOf: aChart [
	"Answer a figure showing aChart alone."

	| figure |
	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: aChart.
	^ figure
]
