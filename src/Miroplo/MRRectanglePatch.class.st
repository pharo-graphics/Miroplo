"
I am a bar: the rectangle of one bin of one dataset of a `MRHistogramPlot`, or of one bar of a `MRBarPlot`. I know the index of my `bin` (the index of the bar in a bar plot) and my `amount`, the count or density of the bin, or the height of the bar. In a `MRPolarChart` I am a sector. The cells of a `MRHeatmapPlot` are instances of my subclass `MRHeatmapCell`. See `MRPatch` for the life cycle.

## Examples

```
MRRectanglePatch instanceBar
```
"
Class {
	#name : 'MRRectanglePatch',
	#superclass : 'MRPatch',
	#instVars : [
		'dataBounds',
		'bin',
		'amount'
	],
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'instances' }
MRRectanglePatch class >> instanceBar [
	"Answer the bar of the second bin of a histogram, which holds two values."

	<sampleInstance>
	^ (MRHistogramPlot new
		   xValues: #( 1 2 2 3 );
		   binNumber: 3;
		   yourself) patches second
]

{ #category : 'accessing' }
MRRectanglePatch >> amount [
	"Answer the value I show: my height, the count (or density) of my bin for my dataset."

	^ amount
]

{ #category : 'accessing' }
MRRectanglePatch >> amount: aNumber [

	amount := aNumber
]

{ #category : 'layout' }
MRRectanglePatch >> bePolar [
	"Become a sector; the polar transform gives it its angles and radii when I am measured."

	self geometry: BlAnnulusSectorGeometry new
]

{ #category : 'accessing' }
MRRectanglePatch >> bin [
	"Answer the index of the bin I show."

	^ bin
]

{ #category : 'accessing' }
MRRectanglePatch >> bin: anInteger [

	bin := anInteger
]

{ #category : 'accessing' }
MRRectanglePatch >> dataBounds [

	^ dataBounds
]

{ #category : 'accessing' }
MRRectanglePatch >> dataBounds: aRectangle [

	dataBounds := aRectangle
]

{ #category : 'layout' }
MRRectanglePatch >> pixelBoundsWith: aTransform [

	^ aTransform pixelBoundsOf: self
]
