"
I am the default legend location of a chart: the upper right corner of the plot area, or beside it when one of the plotters fills it (`MRPlotter>>fillsPlotArea`, as normalized stacked bars), where any place inside would cover the data.

## Examples

```
MRChart exampleLegendLocations
```

## Design Rationale

- Deciding when the legend is shown, from the plotters, keeps the default good for Marimekko and 100% stacked bars without asking every example to choose a place.
"
Class {
	#name : 'MRAutomaticLegendLocation',
	#superclass : 'MRLegendLocation',
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'comparing' }
MRAutomaticLegendLocation >> = anObject [

	^ self class = anObject class
]

{ #category : 'comparing' }
MRAutomaticLegendLocation >> hash [

	^ self class hash
]

{ #category : 'testing' }
MRAutomaticLegendLocation >> isOutsideIn: aChart [
	"Answer true when a plotter of aChart fills its plot area, as normalized stacked bars: no corner is left for the legend."

	^ aChart plotters anySatisfy: [ :each | each fillsPlotArea ]
]

{ #category : 'accessing' }
MRAutomaticLegendLocation >> name [

	^ #automatic
]

{ #category : 'placing' }
MRAutomaticLegendLocation >> originOf: aLegend in: aPlotArea margin: aNumber [
	"Answer the origin in the upper right corner: when the legend is beside the plot area, its chart places it."

	^ (MRPlacedLegendLocation named: #upperRight) originOf: aLegend in: aPlotArea margin: aNumber
]
