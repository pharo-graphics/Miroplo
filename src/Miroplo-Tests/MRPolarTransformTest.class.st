"
I test `MRPolarTransform`: where angles and radii go in the plot area, the start angle, the direction, and the sectors of the bars.
"
Class {
	#name : 'MRPolarTransformTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRPolarTransformTest >> assert: aPoint isCloseTo: anotherPoint [

	self assert: aPoint x closeTo: anotherPoint x precision: 1.0e-6.
	self assert: aPoint y closeTo: anotherPoint y precision: 1.0e-6
]

{ #category : 'tests' }
MRPolarTransformTest >> polarTransform [
	"Answer a transform of a 200 by 200 plot area showing radii from 0 to 10."

	^ MRPolarTransform new
		  yLimits: #( 0 10 );
		  extent: 200 @ 200;
		  yourself
]

{ #category : 'tests' }
MRPolarTransformTest >> testAngleZeroIsOnTheRight [

	self assert: (self polarTransform pointFor: 0 @ 10) isCloseTo: 200 @ 100
]

{ #category : 'tests' }
MRPolarTransformTest >> testAnglesGoCounterclockwise [

	self assert: (self polarTransform pointFor: Float halfPi @ 10) isCloseTo: 100 @ 0
]

{ #category : 'tests' }
MRPolarTransformTest >> testBarIsASectorAroundTheCenter [
	"A bar from 0 to a quarter turn, between the radii 2 and 5: Bloc angles go clockwise."

	| bar bounds |
	bar := MRRectanglePatch new
		       dataBounds: (0 @ 2 corner: Float halfPi @ 5);
		       bePolar;
		       yourself.
	bounds := bar pixelBoundsWith: self polarTransform.
	self assert: bounds equals: (50 @ 50 corner: 150 @ 150).
	self assert: bar geometry innerRadius closeTo: 0.4.
	self assert: bar geometry startAngle closeTo: -90.
	self assert: bar geometry endAngle closeTo: 0
]

{ #category : 'tests' }
MRPolarTransformTest >> testBarWithoutHeightIsEmpty [

	| bar |
	bar := MRRectanglePatch new
		       dataBounds: (0 @ 0 corner: 1 @ 0);
		       bePolar;
		       yourself.
	self assert: (bar pixelBoundsWith: self polarTransform) extent equals: 0 @ 0
]

{ #category : 'tests' }
MRPolarTransformTest >> testCenterShowsTheLowestRadius [

	self assert: (self polarTransform pointFor: 1 @ 0) isCloseTo: 100 @ 100
]

{ #category : 'tests' }
MRPolarTransformTest >> testClockwiseAnglesGoDown [

	| transform |
	transform := self polarTransform
		             counterClock: false;
		             yourself.
	self assert: (transform pointFor: Float halfPi @ 10) isCloseTo: 100 @ 200
]

{ #category : 'tests' }
MRPolarTransformTest >> testClockwiseBarIsASectorGoingClockwise [

	| bar |
	bar := MRRectanglePatch new
		       dataBounds: (0 @ 0 corner: Float halfPi @ 5);
		       bePolar;
		       yourself.
	bar pixelBoundsWith: (self polarTransform
		 counterClock: false;
		 yourself).
	self assert: bar geometry startAngle closeTo: 0.
	self assert: bar geometry endAngle closeTo: 90
]

{ #category : 'tests' }
MRPolarTransformTest >> testLogScaleMapsDecadesEvenly [

	| transform |
	transform := self polarTransform
		             yLimits: #( 1 100 );
		             yScale: #log;
		             yourself.
	self assert: (transform pointFor: 0 @ 10) isCloseTo: 150 @ 100
]

{ #category : 'tests' }
MRPolarTransformTest >> testRadiiBelowTheLimitAreAtTheCenter [

	self assert: (self polarTransform pointFor: 0 @ -5) isCloseTo: 100 @ 100
]

{ #category : 'tests' }
MRPolarTransformTest >> testRadiusIsProportionalToTheValue [

	self assert: (self polarTransform pointFor: 0 @ 5) isCloseTo: 150 @ 100
]

{ #category : 'tests' }
MRPolarTransformTest >> testStartAnglePutsAngleZeroAtTheTop [

	| transform |
	transform := self polarTransform
		             startAngle: 90;
		             yourself.
	self assert: (transform pointFor: 0 @ 10) isCloseTo: 100 @ 0.
	self assert: (transform pointFor: Float halfPi @ 10) isCloseTo: 0 @ 100
]

{ #category : 'tests' }
MRPolarTransformTest >> testTheCircleFitsTheSmallestSide [

	| transform |
	transform := self polarTransform
		             extent: 300 @ 200;
		             yourself.
	self assert: (transform pointFor: 0 @ 10) isCloseTo: 250 @ 100
]
