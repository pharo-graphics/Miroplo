"
I am the limits of an axis covering the data of several charts, so that they all show the same range: the facets of an `MRFacetGrid`. Unlike `MRSharedLimits`, which copies the limits of one chart, I gather the data of all the charts of my group, each of them answering the same limits.

## Examples

```
MRFacetGrid exampleTitanic
```

## Design Rationale

- Each chart of the group holds its own instance of me naming the whole group; the limits are computed from the patches of every chart, with the margins of the chart asking (`MRChart>>limitsFrom:to:on:`).
- I do not make the charts rebuild each other: the group is built once, then each chart is rebuilt (`MRChart>>shareLimitsAmong:`). A change of the data of one chart after that is not seen by the others until they rebuild.

## Usage

1. `MRChart>>shareLimitsAmong:` gives one of me to the x and y axes of a chart.
2. The chart asks me `limitsOn:of:` when it rebuilds.
"
Class {
	#name : 'MRCommonLimits',
	#superclass : 'MRAxisLimits',
	#instVars : [
		'charts'
	],
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'instance creation' }
MRCommonLimits class >> among: someCharts [
	"Answer limits covering the data of someCharts."

	^ self new
		  setCharts: someCharts;
		  yourself
]

{ #category : 'accessing' }
MRCommonLimits >> charts [
	"Answer the charts whose data my limits cover."

	^ charts
]

{ #category : 'limits' }
MRCommonLimits >> limitsOn: anAxis of: aChart [
	"Answer limits of anAxis covering the data of all my charts, with the margins aChart gives its own data."

	| values |
	values := charts flatCollect: [ :each | each dataValuesOn: anAxis ].
	values ifEmpty: [ ^ #( 0 1 ) ].
	values min = values max ifTrue: [
		^ {
			  (values min - 0.5).
			  (values max + 0.5) } ].
	^ aChart limitsFrom: values min to: values max on: anAxis
]

{ #category : 'initialization' }
MRCommonLimits >> setCharts: someCharts [

	charts := someCharts asArray
]
