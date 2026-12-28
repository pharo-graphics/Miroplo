"
I am the fitted curve or the confidence band of a `MRRegressionPlot` drawn over the whole x axis (`MRRegressionPlot>>extendToLimits`): a `MRPolygonPatch` that samples its vertices over the x limits of the plot area when it is measured.

## Examples

```
MRRegressionPlotSeabornExamples exampleAnscombe
```

## Design Rationale

- The x limits come from autoscaling, which reads my data vertices: if they spanned the limits, the limits would grow with each drawing by their margins. So my data vertices stay over the range of the data, and `pixelBoundsWith:` draws the vertices my block answers between the x limits of the transform.

## Usage

1. `MRRegressionPlot>>newPolygonBy:closed:` creates me with the block sampling the curve or the band.
2. The plot area measures and draws me.
"
Class {
	#name : 'MRFittedCurvePatch',
	#superclass : 'MRPolygonPatch',
	#instVars : [
		'verticesBlock'
	],
	#category : 'Miroplo-Regression',
	#package : 'Miroplo',
	#tag : 'Regression'
}

{ #category : 'layout' }
MRFittedCurvePatch >> pixelBoundsWith: aTransform [
	"Answer the bounds of my vertices sampled over the x limits of the plot area. My data vertices, over the range of the data, stay what autoscaling sees, so that the limits do not grow from my own extent."

	| points box |
	points := (verticesBlock value: aTransform xLimits first value: aTransform xLimits last) collect: [ :each |
		          aTransform pointFor: each ].
	box := Rectangle encompassing: points.
	self geometry vertices: (points collect: [ :each | each - box origin ]).
	^ box
]

{ #category : 'accessing' }
MRFittedCurvePatch >> verticesBlock: aBlock [
	"Set the block answering my vertices between the two x values it takes, the x limits of the plot area."

	verticesBlock := aBlock
]
