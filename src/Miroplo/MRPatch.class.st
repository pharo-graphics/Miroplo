"
I am a patch of a plotter: an element drawn in a `MRPlotArea` from data coordinates. I know my `plotter`, the index of the `dataset` I show, my `dataBounds` and, once measured, my `pixelBounds`. My subclasses are the bars (`MRRectanglePatch`) and outlines (`MRPolygonPatch`) of a `MRHistogramPlot`, the bars of a `MRBarPlot`, the markers (`MRMarkerPatch`) of a `MRScatterPlot`, the line (`MRPolygonPatch`) and markers of a `MRLinePlot`, the lines and markers of a `MRBoxPlot`, the stems, baseline and markers of a `MRStemPlot`, and the polygons (`MRPolygonPatch`) of a `MRFillBetweenPlot`, a `MRStackPlot` or a `MRStairsPlot`, the bodies and lines of a `MRViolinPlot`, the bars, caps and arrows of a `MRErrorBarPlot`, the cells (`MRHeatmapCell`) of a `MRHeatmapPlot`, and the areas and curves (`MRPolygonPatch`) of a `MRDensityPlot`.

## Examples

```
MRPatch exampleBarsAndSteps
```

## Usage

1. `MRHistogramPlot>>newBarAt:dataset:amount:bounds:`, `MRHistogramPlot>>newStepFor:top:base:shift:`, `MRBarPlot>>newBarAt:`, `MRScatterPlot>>newPatches`, `MRLinePlot>>newLinePatch`, `MRLinePlot>>newMarkerPatchAt:index:`, `MRBoxPlot>>newPolygon:closed:dataset:`, `MRBoxPlot>>newMarkerAt:properties:dataset:`, `MRStemPlot>>newLineThrough:color:style:`, `MRStemPlot>>newMarkerAt:index:marker:color:`, `MRFillBetweenPlot>>newPolygonThrough:`, `MRStackPlot>>newPolygonFor:tops:bottoms:`, `MRStairsPlot>>newPatches`, `MRViolinPlot>>newPatch:through:dataset:style:`, `MRErrorBarPlot>>newBarFrom:to:index:`, `MRErrorBarPlot>>newCap:at:index:`, `MRHeatmapPlot>>newCellAtRow:column:formatter:` and `MRDensityPlot>>newPolygonThrough:closed:dataset:` create patches, style them and add the handlers given to `MRPlotter>>whenPatch:do:`.
2. `MRChart>>rebuild` shows them in its plot area, and `MRChart>>autoScale:` reads their `dataBounds`.
3. `MRPlotAreaLayout` sends `measureWith:` with the data transform of the chart, then places them at their `pixelBounds`.

- A patch shows one computation of its plotter: it is not updated when the plotter changes, it is replaced.
"
Class {
	#name : 'MRPatch',
	#superclass : 'BlElement',
	#traits : 'TMRLiveInspection',
	#classTraits : 'TMRLiveInspection classTrait',
	#instVars : [
		'dataset',
		'pixelBounds',
		'plotter'
	],
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'examples' }
MRPatch class >> exampleBarsAndSteps [
	"Show the two kinds of patches: bars (MRRectanglePatch) for the bar histogram types, outlines (MRPolygonPatch) for the step ones (see `MRHistogramPlot>>histType:`)."

	<example>
	^ MRFigure instanceHistTypes show: 'Bars and steps'
]

{ #category : 'layout' }
MRPatch >> bePolar [
	"Take the shape I need in a polar chart. Nothing to do when my shape is made of points: the transform moves them."

	
]

{ #category : 'accessing' }
MRPatch >> dataBounds [
	"Answer the rectangle I cover in data coordinates."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
MRPatch >> dataValuesOn: anAxis [
	"Answer my lowest and highest coordinates on anAxis (#x or #y), which autoscaling covers."

	| box |
	box := self dataBounds.
	^ anAxis = #x
		  ifTrue: [
			  {
				  box left.
				  box right } ]
		  ifFalse: [
			  {
				  box top.
				  box bottom } ]
]

{ #category : 'accessing' }
MRPatch >> dataset [
	"Answer the index of the dataset I show."

	^ dataset
]

{ #category : 'accessing' }
MRPatch >> dataset: anInteger [

	dataset := anInteger
]

{ #category : 'layout' }
MRPatch >> measureWith: aTransform [
	"Compute my bounds in the plot area from my data coordinates, and take their size."

	pixelBounds := self pixelBoundsWith: aTransform.
	self measure: (BlExtentMeasurementSpec exact: pixelBounds extent)
]

{ #category : 'accessing' }
MRPatch >> pixelBounds [
	"Answer my bounds in the plot area, as computed by the last layout."

	^ pixelBounds
]

{ #category : 'layout' }
MRPatch >> pixelBoundsWith: aTransform [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
MRPatch >> plotter [

	^ plotter
]

{ #category : 'accessing' }
MRPatch >> plotter: aPlotter [

	plotter := aPlotter
]
