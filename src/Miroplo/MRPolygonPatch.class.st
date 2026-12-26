"
I am a polyline through my `dataVertices` when open, a filled polygon when closed: the outline of a step histogram (`MRHistogramPlot>>histType:` #step or #stepfilled), the line of a `MRLinePlot`, a box, whisker, cap, median or mean line of a `MRBoxPlot`, a stem or the baseline of a `MRStemPlot`, a region of a `MRFillBetweenPlot`, a layer of a `MRStackPlot`, the outline of a `MRStairsPlot`, a body or line of a `MRViolinPlot`, an error bar of a `MRErrorBarPlot`, or the polygon of a `MRKiviatRowPlot`. See `MRPatch` for the life cycle.

## Examples

```
MRPolygonPatch instanceStep
```

## Implementation Notes

- My geometry gets its vertices in pixels, relative to my bounds, each time I am measured (`pixelBoundsWith:`).
- My geometry starts with one vertex because a `BlPolylineGeometry` without vertices fails to answer its bounds.
"
Class {
	#name : 'MRPolygonPatch',
	#superclass : 'MRPatch',
	#instVars : [
		'dataVertices',
		'closed'
	],
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'instances' }
MRPolygonPatch class >> instanceStep [
	"Answer the outline of a step histogram."

	<sampleInstance>
	^ (MRHistogramPlot new
		   xValues: #( 1 2 2 3 );
		   binNumber: 3;
		   displayedAsOutlines;
		   yourself) patches first
]

{ #category : 'accessing' }
MRPolygonPatch >> closed: aBoolean [
	"A new BlPolylineGeometry without vertices fails to answer its bounds (see the Bloc backlog), so both geometries start with one vertex."

	closed := aBoolean.
	self geometry: (aBoolean
		 ifTrue: [ BlPolygonGeometry vertices: { (0 @ 0) } ]
		 ifFalse: [ BlPolylineGeometry vertices: { (0 @ 0) } ])
]

{ #category : 'accessing' }
MRPolygonPatch >> dataBounds [

	^ Rectangle encompassing: dataVertices
]

{ #category : 'accessing' }
MRPolygonPatch >> dataVertices [
	"Answer my points in data coordinates."

	^ dataVertices
]

{ #category : 'accessing' }
MRPolygonPatch >> dataVertices: aCollectionOfPoints [

	dataVertices := aCollectionOfPoints asArray
]

{ #category : 'initialization' }
MRPolygonPatch >> initialize [

	super initialize.
	dataVertices := #(  ).
	self closed: true
]

{ #category : 'accessing' }
MRPolygonPatch >> isClosed [

	^ closed
]

{ #category : 'layout' }
MRPolygonPatch >> pixelBoundsWith: aTransform [
	"Answer the bounds of my points in the plot area, and give my geometry these points relative to my bounds."

	| points box |
	points := dataVertices collect: [ :each | aTransform pointFor: each ].
	box := Rectangle encompassing: points.
	self geometry vertices: (points collect: [ :each | each - box origin ]).
	^ box
]
