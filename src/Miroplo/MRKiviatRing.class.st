"
I am a ring of a polygonal `MRKiviat`: a polygon with a corner on each axis, all at the same fraction of the radius. See `MRGridLine` for the life cycle.

## Examples

```
MRKiviatRing instanceSquare
```

## Usage

`MRKiviat>>newRingAt:` creates me; a circular kiviat uses `MRPolarGridLine`.

## Implementation Notes

- My geometry gets its corners, relative to my bounds, each time these are asked (`boundsWith:in:`). It starts with one corner because a polygon without vertices fails to answer its bounds.
"
Class {
	#name : 'MRKiviatRing',
	#superclass : 'MRPolarGridLine',
	#instVars : [
		'angles'
	],
	#category : 'Miroplo-Kiviat',
	#package : 'Miroplo',
	#tag : 'Kiviat'
}

{ #category : 'instances' }
MRKiviatRing class >> instanceSquare [
	"Answer the ring of four axes at half of the radius: a square."

	<sampleInstance>
	^ self location: 0.5 angles: ((0 to: 3) collect: [ :each | each * Float halfPi ])
]

{ #category : 'instance creation' }
MRKiviatRing class >> location: aFraction angles: aCollectionOfAngles [

	^ self new
		  location: aFraction angles: aCollectionOfAngles;
		  yourself
]

{ #category : 'accessing' }
MRKiviatRing >> boundsWith: aTransform in: anExtent [
	"Answer my bounds in a plot area of anExtent, and give my geometry a corner on each axis."

	| points box |
	points := angles collect: [ :each | aTransform pointFor: each @ location ].
	box := Rectangle encompassing: points.
	self geometry vertices: (points collect: [ :each | each - box origin ]).
	^ box
]

{ #category : 'initialization' }
MRKiviatRing >> location: aFraction angles: aCollectionOfAngles [

	angles := aCollectionOfAngles.
	self setAxis: #y location: aFraction.
	self geometry: (BlPolygonGeometry vertices: { (0 @ 0) })
]
