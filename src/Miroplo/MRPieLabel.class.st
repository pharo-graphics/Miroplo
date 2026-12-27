"
I am a text of a `MRPiePlot`: a label or a percentage written around a point on the bisector of a wedge.

## Examples

```
MRPieLabel instanceOutside
```

## Design Rationale

- Inside the pie I am centered on my point. Outside it I start at my point on the right half and end there on the left half, so that I go away from the pie, as matplotlib aligns the labels of a pie.
- When I rotate, I follow the bisector of my wedge, kept between -90 and 90 degrees so that I am never upside down.
- I tell my chart the largest radius for which I stay inside it (`maxRadiusIn:with:`), as the angle labels of a polar chart do (`MRPolarTick`), so that a `MRPieChart` makes room for me.

## Usage

1. `MRPiePlot>>annotations` creates me from its label sets (`MRPieLabelSet`).
2. My plot area places me through its data transform (`placeIn:`).
"
Class {
	#name : 'MRPieLabel',
	#superclass : 'MRPointLabel',
	#instVars : [
		'isOutside',
		'isRotated'
	],
	#category : 'Miroplo-Pie',
	#package : 'Miroplo',
	#tag : 'Pie'
}

{ #category : 'instances' }
MRPieLabel class >> instanceOutside [
	"Answer a label outside a pie, going away from it."

	<sampleInstance>
	^ self
		  text: 'Frogs'
		  at: 0.5 @ 1.1
		  outside: true
		  rotated: false
]

{ #category : 'instance creation' }
MRPieLabel class >> text: aText at: aDataPoint outside: isOutsideBoolean rotated: isRotatedBoolean [
	"Answer a label showing aText, as styled by its label set, at aDataPoint (an angle in radians @ a radius): centered on it inside the pie, going away from the pie outside it, along its bisector when rotated."

	^ self new
		  setDataPoint: aDataPoint position: #middleCenter;
		  setOutside: isOutsideBoolean rotated: isRotatedBoolean;
		  text: aText asRopedText;
		  yourself
]

{ #category : 'layout' }
MRPieLabel >> alignmentWith: aPolarTransform [
	"Answer how I am placed relative to my point, from its direction on screen: #center inside the pie; outside it #left (I start there) on the right half, #right (I end there) on the left half."

	isOutside ifFalse: [ ^ #center ].
	^ (aPolarTransform directionFor: dataPoint x) x >= 0
		  ifTrue: [ #left ]
		  ifFalse: [ #right ]
]

{ #category : 'layout' }
MRPieLabel >> boundsAround: aPixelPoint extent: anExtent alignment: anAlignment [
	"Answer my bounds for my point drawn at aPixelPoint: centered on it, starting at it (#left) or ending at it (#right), and level with it."

	| left |
	left := anAlignment = #left
		        ifTrue: [ aPixelPoint x ]
		        ifFalse: [
			        anAlignment = #right
				        ifTrue: [ aPixelPoint x - anExtent x ]
				        ifFalse: [ aPixelPoint x - (anExtent x / 2) ] ].
	^ left @ (aPixelPoint y - (anExtent y / 2)) extent: anExtent
]

{ #category : 'accessing' }
MRPieLabel >> isOutside [
	"Answer whether I am outside the pie, going away from it, or centered on my point."

	^ isOutside
]

{ #category : 'accessing' }
MRPieLabel >> isRotated [
	"Answer whether I follow the bisector of my wedge."

	^ isRotated
]

{ #category : 'layout' }
MRPieLabel >> maxRadiusFor: aFactor within: aHalfSize range: aRange [
	"Answer the largest r such that r * aFactor plus any offset between aRange x and aRange y stays between aHalfSize negated and aHalfSize."

	aFactor > 0 ifTrue: [ ^ aHalfSize - aRange y / aFactor max: 0 ].
	aFactor < 0 ifTrue: [ ^ aHalfSize + aRange x / aFactor negated max: 0 ].
	^ Float infinity
]

{ #category : 'layout' }
MRPieLabel >> maxRadiusIn: anExtent with: aPolarTransform [
	"Answer the largest radius of a circle centered in anExtent for which I stay inside anExtent. I must be measured."

	| size fraction direction alignment xRange |
	size := self measuredExtent.
	isRotated ifTrue: [ size := (size x max: size y) asPoint ].
	fraction := aPolarTransform fractionOf: dataPoint y limits: aPolarTransform yLimits scale: #linear.
	direction := (aPolarTransform directionFor: dataPoint x) * fraction.
	alignment := self alignmentWith: aPolarTransform.
	xRange := alignment = #left
		          ifTrue: [ 0 @ size x ]
		          ifFalse: [
			          alignment = #right
				          ifTrue: [ size x negated @ 0 ]
				          ifFalse: [ size x / -2 @ (size x / 2) ] ].
	^ (self maxRadiusFor: direction x within: anExtent x / 2 range: xRange) min:
		  (self maxRadiusFor: direction y within: anExtent y / 2 range: size y / -2 @ (size y / 2))
]

{ #category : 'layout' }
MRPieLabel >> placeIn: aContext [
	"Place me around my point, at the pixel position the data transform of my plot area gives it, turned along my bisector when I rotate."

	| transform alignment |
	transform := self parent dataTransform.
	alignment := self alignmentWith: transform.
	self turnBy: (self rotationAngleWith: transform) around: alignment.
	self
		applyLayoutIn: (self boundsAround: (transform pointFor: dataPoint) extent: self measuredExtent alignment: alignment)
		context: aContext
]

{ #category : 'layout' }
MRPieLabel >> rotationAngleWith: aPolarTransform [
	"Answer my rotation in degrees counterclockwise on screen: along my bisector when I rotate, between -90 and 90 so that I am never upside down."

	| angle |
	isRotated ifFalse: [ ^ 0 ].
	angle := (aPolarTransform degreesFor: dataPoint x) \\ 360.
	angle > 270 ifTrue: [ ^ angle - 360 ].
	angle > 90 ifTrue: [ ^ angle - 180 ].
	^ angle
]

{ #category : 'initialization' }
MRPieLabel >> setOutside: isOutsideBoolean rotated: isRotatedBoolean [

	isOutside := isOutsideBoolean.
	isRotated := isRotatedBoolean
]

{ #category : 'layout' }
MRPieLabel >> turnBy: anAngle around: anAlignment [
	"Rotate me by anAngle degrees counterclockwise around my point. Bloc rotates clockwise, hence the negated angle."

	| origin |
	anAngle isZero ifTrue: [ ^ self ].
	origin := anAlignment = #left
		          ifTrue: [ BlAffineTransformationLeftCenterOrigin new ]
		          ifFalse: [
			          anAlignment = #right
				          ifTrue: [ BlAffineTransformationRightCenterOrigin new ]
				          ifFalse: [ BlAffineTransformationCenterOrigin new ] ].
	self transformDo: [ :t |
		t
			origin: origin;
			rotateBy: anAngle negated ]
]
