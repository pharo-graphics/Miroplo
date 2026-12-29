"
I put the legend where it covers the fewest visible patches of the plot area, trying the places of `MRPlacedLegendLocation` in order, as matplotlib's best location.

## Examples

```
MRChart exampleLegendLocations
```

## Design Rationale

- I count the patches whose bounds meet the legend, not the pixels covered: a line patch counts by its bounding box, so a diagonal line may keep a corner it does not cross.
"
Class {
	#name : 'MRBestLegendLocation',
	#superclass : 'MRLegendLocation',
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'comparing' }
MRBestLegendLocation >> = anObject [

	^ self class = anObject class
]

{ #category : 'private' }
MRBestLegendLocation >> countOfPatchesOf: aPlotArea under: aRectangle [
	"Answer the number of the visible patches of aPlotArea that aRectangle would cover."

	^ aPlotArea patches count: [ :each | each isVisible and: [ each pixelBounds intersects: aRectangle ] ]
]

{ #category : 'comparing' }
MRBestLegendLocation >> hash [

	^ self class hash
]

{ #category : 'accessing' }
MRBestLegendLocation >> name [

	^ #best
]

{ #category : 'placing' }
MRBestLegendLocation >> originOf: aLegend in: aPlotArea margin: aNumber [
	"Answer the origin of the placed location where aLegend covers the fewest patches of aPlotArea, the first one tried on a tie (matplotlib's best)."

	| extent best bestCount |
	extent := aLegend measuredExtent.
	bestCount := SmallInteger maxVal.
	MRPlacedLegendLocation all do: [ :each |
		| origin count |
		origin := each originOfExtent: extent in: aPlotArea measuredExtent margin: aNumber.
		count := self countOfPatchesOf: aPlotArea under: (origin extent: extent).
		count < bestCount ifTrue: [
			bestCount := count.
			best := origin ] ].
	^ best
]
