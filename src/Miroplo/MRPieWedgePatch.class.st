"
I am a wedge of a `MRPiePlot`: a closed polygon through the center (moved along my bisector when I am exploded) and points one degree apart on my arc, in the data coordinates of a polar chart (angle in radians @ radius).

## Examples

```
MRPieWedgePatch instanceHogs
```

## Design Rationale

- I am a polygon, not an annulus sector element, so that I am placed by the polar transform like every patch: my chart turns me with its start angle and direction, and scales me with its radius limits.
- My angles (`theta1`, `theta2`, `midAngle`) are in degrees, counterclockwise from the angle 0 of my chart, as matplotlib gives them to the wedges of a pie.
- I know my value (`amount`), my `fraction` of the pie, my `index` and my `label`, for the blocks of `MRPiePlot>>wedgeStyle:` and the label sets (`MRPieLabelSet`).

## Usage

1. `MRPiePlot>>newPatches` creates me, one per value, and gives me my color and outline.
2. My plot area places me through its data transform; `MRPiePlot>>whenPatch:do:` adds handlers to me.
"
Class {
	#name : 'MRPieWedgePatch',
	#superclass : 'MRPolygonPatch',
	#instVars : [
		'index',
		'amount',
		'fraction',
		'theta1',
		'theta2',
		'explode',
		'label'
	],
	#category : 'Miroplo-Pie',
	#package : 'Miroplo',
	#tag : 'Pie'
}

{ #category : 'instances' }
MRPieWedgePatch class >> instanceHogs [
	"Answer the wedge of the hogs, the second of the pie of frogs, hogs, dogs and logs."

	<sampleInstance>
	^ MRPiePlot frogs wedges second
]

{ #category : 'accessing' }
MRPieWedgePatch >> amount [

	^ amount
]

{ #category : 'accessing' }
MRPieWedgePatch >> explode [

	^ explode
]

{ #category : 'accessing' }
MRPieWedgePatch >> fraction [

	^ fraction
]

{ #category : 'accessing' }
MRPieWedgePatch >> index [

	^ index
]

{ #category : 'accessing' }
MRPieWedgePatch >> label [

	^ label
]

{ #category : 'accessing' }
MRPieWedgePatch >> midAngle [
	"Answer the angle of my bisector, in degrees."

	^ theta1 + theta2 / 2
]

{ #category : 'initialization' }
MRPieWedgePatch >> setFrom: aStartAngle to: anEndAngle explode: anExplode label: aLabel [

	theta1 := aStartAngle.
	theta2 := anEndAngle.
	explode := anExplode.
	label := aLabel
]

{ #category : 'initialization' }
MRPieWedgePatch >> setIndex: anIndex amount: aNumber fraction: aFraction [

	index := anIndex.
	amount := aNumber.
	fraction := aFraction
]

{ #category : 'accessing' }
MRPieWedgePatch >> theta1 [

	^ theta1
]

{ #category : 'accessing' }
MRPieWedgePatch >> theta2 [

	^ theta2
]
