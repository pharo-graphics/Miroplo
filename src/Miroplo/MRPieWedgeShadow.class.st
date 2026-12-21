"
I am the shadow of a `MRPieWedge`: a darker, half transparent copy of its shape, slightly moved to the bottom left.

## Examples

```
MRPieWedgeShadow instanceHogsShadow
```

## Design Rationale

- I do not receive mouse events, so I never hide a wedge.

## Usage

1. `MRPie>>rebuild` creates me with `on:` for each wedge when its `shadow` is true, and adds me before all the wedges so that no shadow covers a wedge.
2. `MRPieLayout` places me where my wedge is, moved by `MRPie>>shadowOffsetIn:`.
"
Class {
	#name : 'MRPieWedgeShadow',
	#superclass : 'BlElement',
	#traits : 'TMRLiveInspection',
	#classTraits : 'TMRLiveInspection classTrait',
	#instVars : [
		'wedge'
	],
	#category : 'Miroplo-Pie',
	#package : 'Miroplo',
	#tag : 'Pie'
}

{ #category : 'instances' }
MRPieWedgeShadow class >> instanceHogsShadow [
	"Answer the shadow of the exploded 'Hogs' wedge of `MRPie class>>#instanceExplodeShadowRotate`."

	<sampleInstance>
	^ MRPie instanceExplodeShadowRotate shadows second
]

{ #category : 'instance creation' }
MRPieWedgeShadow class >> on: aWedge [

	^ self new
		  wedge: aWedge;
		  yourself
]

{ #category : 'layout' }
MRPieWedgeShadow >> boundsInPie: aPie extent: anExtent [
	"Answer the bounds of my wedge, slightly moved to the bottom left."

	^ (wedge boundsInPie: aPie extent: anExtent) translateBy: (aPie shadowOffsetIn: anExtent)
]

{ #category : 'initialization' }
MRPieWedgeShadow >> initialize [

	super initialize.
	self preventMouseEvents
]

{ #category : 'layout' }
MRPieWedgeShadow >> measureInPie: aPie extent: anExtent [

	self measure: (BlExtentMeasurementSpec exact: (aPie wedgeDiameterIn: anExtent) asPoint)
]

{ #category : 'accessing' }
MRPieWedgeShadow >> wedge [

	^ wedge
]

{ #category : 'accessing' }
MRPieWedgeShadow >> wedge: aWedge [
	"Take the shape of aWedge and a darker (shade 0.7), half transparent version of its color."

	| color |
	wedge := aWedge.
	self geometry: aWedge geometry copy.
	color := aWedge background paint color.
	self background: (Color
		 r: color red * 0.3
		 g: color green * 0.3
		 b: color blue * 0.3
		 alpha: 0.5)
]
