"
I am a cell of a `MRHeatmapPlot`: the rectangle showing the number of a `row` and a `column`, which may be written in me (`TMRLabeled`). See `MRPatch` for the life cycle.

## Examples

```
MRHeatmapCell instanceOfHarvest
```

## Usage

`MRHeatmapPlot>>newCellAtRow:column:formatter:` creates me. Each layout hides my label when it does not fit in me.

## Implementation Notes

- My border is centered on my sides: it covers the seam an antialiased side would leave with the next cell.
"
Class {
	#name : 'MRHeatmapCell',
	#superclass : 'MRRectanglePatch',
	#traits : 'TMRLabeled',
	#classTraits : 'TMRLabeled classTrait',
	#instVars : [
		'row',
		'column'
	],
	#category : 'Miroplo-Heatmap',
	#package : 'Miroplo',
	#tag : 'Heatmap'
}

{ #category : 'instances' }
MRHeatmapCell class >> instanceBar [
	"Answer a bar of my kind: the first cell of a heatmap."

	<sampleInstance>
	^ self instanceOfHarvest
]

{ #category : 'instances' }
MRHeatmapCell class >> instanceOfHarvest [
	"Answer the first cell of a heatmap."

	<sampleInstance>
	^ (MRHeatmapPlot instanceHarvest
		   showAmounts: true;
		   yourself) patches first
]

{ #category : 'accessing' }
MRHeatmapCell >> column [
	"Answer my column, counted from 1 on the left."

	^ column
]

{ #category : 'accessing' }
MRHeatmapCell >> column: anInteger [

	column := anInteger
]

{ #category : 'initialization' }
MRHeatmapCell >> initialize [

	super initialize.
	self outskirts: BlOutskirts centered
]

{ #category : 'layout' }
MRHeatmapCell >> measureWith: aTransform [
	"Compute my bounds, and hide my label when it does not fit in them."

	super measureWith: aTransform.
	label ifNotNil: [ self labelVisible: self labelExtent <= pixelBounds extent ]
]

{ #category : 'accessing' }
MRHeatmapCell >> row [
	"Answer my row, counted from 1 at the top."

	^ row
]

{ #category : 'accessing' }
MRHeatmapCell >> row: anInteger [

	row := anInteger
]
