"
I am the default ticks of an `MRChart` axis (see `MRAxisTicks`): the ticks a plotter places, such as the categories of an `MRBarPlot`, or else ticks chosen by `MRTickLocator` for the limits and scale of the chart.

## Examples

```
MRAutomaticTicks instanceAutomatic
```

## Usage

I hold nothing: the chart answers `managedTicksOn:ifNone:` and `automaticTickLocationsOn:`, which `MRPolarChart` overrides to put its angles every 45 degrees.
"
Class {
	#name : 'MRAutomaticTicks',
	#superclass : 'MRAxisTicks',
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'instances' }
MRAutomaticTicks class >> instanceAutomatic [

	<sampleInstance>
	^ self new
]

{ #category : 'testing' }
MRAutomaticTicks >> mayDropLabels [
	"Answer true: my ticks are chosen by the chart or placed by a plotter, one per category, and may be too many to label."

	^ true
]

{ #category : 'ticks' }
MRAutomaticTicks >> ticksOn: anAxis of: aChart [
	"Answer the ticks a plotter of aChart places (a box plot, a bar plot), or else ticks chosen for the limits and scale of aChart."

	^ aChart managedTicksOn: anAxis ifNone: [
		  | locations |
		  locations := (aChart automaticTickLocationsOn: anAxis) asArray.
		  locations with: (aChart defaultLabelsFor: locations on: anAxis) asArray collect: [ :location :label | location -> label ] ]
]
