"
I am the layout of a `MRPlotArea`: I place each patch where its data coordinates are, through the data transform of the plot area, each `MRGridLine` and `MRZeroLine` across the plot area at its location, each annotation around its patch (`MRBarLabel>>placeIn:`), and the legend in the upper right corner.

## Examples

```
MRPlotAreaLayout instanceOfHistogram
```

## Usage

`MRPlotArea>>initialize` installs me; Bloc then sends me `measure:with:` and `layout:in:context:`.

## Implementation Notes

- Measuring a patch (`MRPatch>>measureWith:`) computes its pixel bounds once; laying it out reuses them.
"
Class {
	#name : 'MRPlotAreaLayout',
	#superclass : 'BlLayout',
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'instances' }
MRPlotAreaLayout class >> instanceOfHistogram [

	<sampleInstance>
	^ MRChart instanceHistogram plotArea layout
]

{ #category : 'layout' }
MRPlotAreaLayout >> layout: aPlotArea in: aRectangle context: aBlElementBoundsUpdater [
	"Place each patch where its data coordinates are, each grid and zero line at its location, each annotation around its patch, and the legend where its location says, once the patches are placed."

	aPlotArea patches do: [ :each | each applyLayoutIn: each pixelBounds context: aBlElementBoundsUpdater ].
	aPlotArea lines do: [ :each |
		each applyLayoutIn: (each boundsWith: aPlotArea dataTransform in: aPlotArea measuredExtent) context: aBlElementBoundsUpdater ].
	aPlotArea annotations do: [ :each | each placeIn: aBlElementBoundsUpdater ].
	aPlotArea legend ifNotNil: [ :legend |
		legend applyLayoutIn: ((legend originIn: aPlotArea margin: 6) extent: legend measuredExtent) context: aBlElementBoundsUpdater ]
]

{ #category : 'measure' }
MRPlotAreaLayout >> measure: aPlotArea with: anExtentSpec [
	"Take the extent given by the chart, size each patch from its data coordinates, each grid and zero line across the plot area, and let the annotations and the legend fit their content."

	aPlotArea measuredExtent: (anExtentSpec extentForWidth: 0.0 height: 0.0).
	aPlotArea patches do: [ :each | each measureWith: aPlotArea dataTransform ].
	aPlotArea lines do: [ :each |
		each measure: (BlExtentMeasurementSpec exact: (each boundsWith: aPlotArea dataTransform in: aPlotArea measuredExtent) extent) ].
	aPlotArea annotations do: [ :each | self measureChild: each parentSpec: BlExtentMeasurementSpec unspecified ].
	aPlotArea legend ifNotNil: [ :legend | self measureChild: legend parentSpec: BlExtentMeasurementSpec unspecified ]
]
