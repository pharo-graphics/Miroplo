"
I am a hexagon of a `MRHexbinPlot`. I know my `center`, my `count` of points and my `amount`, the number my color shows. See `MRPatch` for the life cycle.

## Examples

```
MRHexagonPatch instanceHexagon
```

## Implementation Notes

- My border is centered on my edge: drawn inside, it would let the plot area show between the antialiased edges of neighboring hexagons.
- I only count for the center of my hexagon in the limits of the chart (`dataBounds`).
"
Class {
	#name : 'MRHexagonPatch',
	#superclass : 'MRPolygonPatch',
	#instVars : [
		'center',
		'count',
		'amount'
	],
	#category : 'Miroplo-Hexbin',
	#package : 'Miroplo',
	#tag : 'Hexbin'
}

{ #category : 'instances' }
MRHexagonPatch class >> instanceHexagon [
	"Answer the hexagon holding two points out of three."

	<sampleInstance>
	^ (MRHexbinPlot xValues: #( 0 1 1 ) yValues: #( 0 1 1 )) patches detect: [ :each | each count = 2 ]
]

{ #category : 'accessing' }
MRHexagonPatch >> amount [
	"Answer the number shown by my color: my count, or the values of my points reduced to one."

	^ amount
]

{ #category : 'accessing' }
MRHexagonPatch >> amount: aNumber [

	amount := aNumber
]

{ #category : 'accessing' }
MRHexagonPatch >> center [
	"Answer my center in data coordinates."

	^ center
]

{ #category : 'accessing' }
MRHexagonPatch >> center: aPoint [

	center := aPoint
]

{ #category : 'accessing' }
MRHexagonPatch >> count [
	"Answer the number of points I hold."

	^ count
]

{ #category : 'accessing' }
MRHexagonPatch >> count: anInteger [

	count := anInteger
]

{ #category : 'accessing' }
MRHexagonPatch >> dataBounds [
	"Answer my center only: my corners may be out of the region of my hexbin, which the limits of the chart follow."

	^ center corner: center
]

{ #category : 'initialization' }
MRHexagonPatch >> initialize [

	super initialize.
	self outskirts: BlOutskirts centered
]
