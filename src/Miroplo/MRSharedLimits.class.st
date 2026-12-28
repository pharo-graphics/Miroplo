"
I am the limits of an axis taken from an axis of another chart, so that two charts show the same values at the same places: the marginal charts of a `MRJointPlot` share the limits of its main chart.

## Examples

```
MRJointPlot exampleVariations
```

## Design Rationale

- I am an axis limits strategy, as `MRAutomaticLimits` and `MRFixedLimits`: the chart asks me its limits when it rebuilds, and I answer the ones my source computes (`MRChart>>computedLimitsOn:`), given, automatic or shared in turn.
- The source rebuilds the charts sharing its limits after itself (`MRChart>>sharingCharts`), so a change of its data or limits reaches them.

## Usage

1. `MRChart>>shareXOf:`, `shareYOf:`, `shareX:of:` and `shareY:of:` create me and register the chart with its source.
2. Setting fixed or automatic limits on the chart replaces me.
"
Class {
	#name : 'MRSharedLimits',
	#superclass : 'MRAxisLimits',
	#instVars : [
		'source',
		'sourceAxis'
	],
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'instance creation' }
MRSharedLimits class >> of: aChart axis: anAxis [
	"Answer the limits of the axis anAxis (#x or #y) of aChart, for an axis of another chart."

	^ self new
		  setSource: aChart axis: anAxis;
		  yourself
]

{ #category : 'limits' }
MRSharedLimits >> limitsOn: anAxis of: aChart [
	"Answer the limits of the axis of my source chart, whichever axis of aChart they go to."

	^ source computedLimitsOn: sourceAxis
]

{ #category : 'initialization' }
MRSharedLimits >> setSource: aChart axis: anAxis [

	source := aChart.
	sourceAxis := anAxis
]

{ #category : 'accessing' }
MRSharedLimits >> source [
	"Answer the chart whose limits I take."

	^ source
]
