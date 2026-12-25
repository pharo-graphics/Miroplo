"
I am a shaded band of a plot: I cover a range on one axis (`axis`, `from`, `to`) and span the whole other axis, whatever its limits. `MRDotIntervalPlot` shades every other category with me.

## Examples

```
MRDotIntervalPlot exampleBenchmarks
```

## Design Rationale

- My extent across the other axis is not data: it is the limits of the chart, known only when the chart places me. So I answer my rectangle from the transform that places me (`dataBoundsWith:`, used by `pixelBoundsWith:`), not from `dataBounds`.
- I give autoscaling only my range on my axis (`dataValuesOn:`), so that I never widen the other axis: the plot keeps the limits it has without me.

## Usage

1. `MRDotIntervalPlot>>newBands` creates me with `MRBandPatch class>>axis:from:to:` and gives me my color; its chart shows me with the other patches of the plot, which puts me first, behind them.
2. `MRChart>>dataValuesOn:` reads my range when computing the limits, and `MRPatch>>measureWith:` asks me my pixel bounds.

- I am rebuilt at each change of my plot, like every patch.

## Invariants and Assumptions

- I am shown by a chart with x and y axes (`MRDataTransform`): the polar transform has no limits to span.
"
Class {
	#name : 'MRBandPatch',
	#superclass : 'MRPatch',
	#instVars : [
		'axis',
		'from',
		'to'
	],
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'instance creation' }
MRBandPatch class >> axis: aSymbol from: aNumber to: anotherNumber [
	"Answer a band covering aNumber to anotherNumber on the axis aSymbol (#x or #y), across the whole other axis."

	^ self new
		  axis: aSymbol from: aNumber to: anotherNumber;
		  yourself
]

{ #category : 'instances' }
MRBandPatch class >> instanceFirstCategory [
	"Answer the band of the first category of `MRDotIntervalPlot class>>instanceBanded`."

	<sampleInstance>
	^ MRDotIntervalPlot instanceBanded patches first
]

{ #category : 'accessing' }
MRBandPatch >> axis [
	"Answer the axis (#x or #y) along which I cover my range; I span the other axis."

	^ axis
]

{ #category : 'initialization' }
MRBandPatch >> axis: aSymbol from: aNumber to: anotherNumber [

	axis := aSymbol.
	from := aNumber.
	to := anotherNumber
]

{ #category : 'accessing' }
MRBandPatch >> dataBoundsWith: aTransform [
	"Answer the rectangle I cover in data coordinates: my range on my axis, the limits of aTransform on the other one."

	| limits |
	axis = #y ifTrue: [
		limits := aTransform xLimits.
		^ limits first @ from corner: limits last @ to ].
	limits := aTransform yLimits.
	^ from @ limits first corner: to @ limits last
]

{ #category : 'accessing' }
MRBandPatch >> dataValuesOn: anAxis [
	"Answer my range on my axis, and nothing on the other one: I span whatever limits it gets."

	anAxis = axis ifFalse: [ ^ #(  ) ].
	^ {
		  from.
		  to }
]

{ #category : 'accessing' }
MRBandPatch >> from [

	^ from
]

{ #category : 'layout' }
MRBandPatch >> pixelBoundsWith: aTransform [

	^ aTransform rectangleFor: (self dataBoundsWith: aTransform)
]

{ #category : 'accessing' }
MRBandPatch >> to [

	^ to
]
