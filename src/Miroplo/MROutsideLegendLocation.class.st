"
I put the legend beside the plot area, on its right, at its top, as matplotlib's legend outside the axes; the chart narrows its plot area to leave room for it.

## Examples

```
MRChart exampleLegendLocations
```

## Design Rationale

- The legend is then a child of the chart, not of the plot area, which clips its children; the chart places it (`MRChart>>layoutLegendContext:`).
"
Class {
	#name : 'MROutsideLegendLocation',
	#superclass : 'MRLegendLocation',
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'comparing' }
MROutsideLegendLocation >> = anObject [

	^ self class = anObject class
]

{ #category : 'comparing' }
MROutsideLegendLocation >> hash [

	^ self class hash
]

{ #category : 'testing' }
MROutsideLegendLocation >> isOutside [

	^ true
]

{ #category : 'accessing' }
MROutsideLegendLocation >> name [

	^ #outsideRight
]

{ #category : 'placing' }
MROutsideLegendLocation >> originOf: aLegend in: aPlotArea margin: aNumber [
	"Answer an origin beyond the right side of aPlotArea, at its top: its chart has left room for aLegend there."

	^ aPlotArea measuredExtent x + (2 * aNumber) @ 0
]
