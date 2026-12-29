"
I am where a chart shows its legend: a corner or the middle of a side of the plot area (`MRPlacedLegendLocation`), where the legend covers the fewest patches (`MRBestLegendLocation`), beside the plot area (`MROutsideLegendLocation`), or the default, upper right unless a plotter fills the plot area (`MRAutomaticLegendLocation`).

## Examples

```
MRChart exampleLegendLocations
```

## Design Rationale

- A chart keeps one of my instances, not a Symbol, so that the place is computed by an object of its own kind; the API still takes and answers Symbols (`MRChart>>legendLocation:`, `MRChart>>legendLocation`), turned into my instances by `named:`, which also rejects an unknown one.
- A legend inside the plot area is placed by the plot area layout once its patches are placed (`originOf:in:margin:`), so that `MRBestLegendLocation` can look at them; a legend beside it is a child of the chart, which narrows the plot area for it (`isOutsideIn:`, `MRChart>>legendWidthOutside`).

## Usage

1. `MRChart>>legendLocation:` creates me through `named:`; `MRChart>>newLegend` gives me to its `MRLegend`.
2. `MRChart>>showLegend:` asks me `isOutsideIn:` to put the legend in the plot area or beside it.
3. `MRPlotAreaLayout>>layout:in:context:` places a legend inside through `MRLegend>>originIn:margin:`, which asks me `originOf:in:margin:`.
4. My instances hold no state that changes: they can be shared.
"
Class {
	#name : 'MRLegendLocation',
	#superclass : 'Object',
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'instances' }
MRLegendLocation class >> instanceUpperRight [

	<sampleInstance>
	^ self named: #upperRight
]

{ #category : 'instance creation' }
MRLegendLocation class >> named: aSymbol [
	"Answer the location aSymbol names: one of placedNames, #best, #outsideRight or #automatic."

	aSymbol = #automatic ifTrue: [ ^ MRAutomaticLegendLocation new ].
	aSymbol = #best ifTrue: [ ^ MRBestLegendLocation new ].
	aSymbol = #outsideRight ifTrue: [ ^ MROutsideLegendLocation new ].
	^ MRPlacedLegendLocation named: aSymbol
]

{ #category : 'accessing' }
MRLegendLocation class >> names [
	"Answer the Symbols naming the locations, as legendLocation: takes them, the default first."

	^ #( #automatic ) , MRPlacedLegendLocation placedNames , #( #best #outsideRight )
]

{ #category : 'testing' }
MRLegendLocation >> isOutside [
	"Answer whether the legend always stands out of the plot area."

	^ false
]

{ #category : 'testing' }
MRLegendLocation >> isOutsideIn: aChart [
	"Answer whether the legend of aChart stands out of its plot area, aChart making room for it on its right."

	^ self isOutside
]

{ #category : 'accessing' }
MRLegendLocation >> name [
	"Answer the Symbol naming me, as legendLocation: takes it."

	^ self subclassResponsibility
]

{ #category : 'placing' }
MRLegendLocation >> originOf: aLegend in: aPlotArea margin: aNumber [
	"Answer the top left corner of aLegend, measured, in aPlotArea whose patches are laid out, aNumber away from the sides it is placed against."

	^ self subclassResponsibility
]
