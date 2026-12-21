"
I test `MRDataTransform`: the conversion of data coordinates to pixels on linear and log scales.
"
Class {
	#name : 'MRDataTransformTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRDataTransformTest >> dataTransform [

	^ MRDataTransform new
		  xLimits: #( 0 10 );
		  yLimits: #( 0 100 );
		  extent: 200 @ 100;
		  yourself
]

{ #category : 'tests' }
MRDataTransformTest >> testDataCornerIsAtTheTopRight [

	self assert: (self dataTransform pointFor: 10 @ 100) equals: 200 @ 0
]

{ #category : 'tests' }
MRDataTransformTest >> testDataOriginIsAtTheBottomLeft [

	self assert: (self dataTransform pointFor: 0 @ 0) equals: 0 @ 100
]

{ #category : 'tests' }
MRDataTransformTest >> testLogScaleClipsNonPositiveValuesBelowTheAxis [

	| transform |
	transform := self dataTransform
		             yLimits: #( 1 100 );
		             yScale: #log;
		             yourself.
	self assert: (transform pointFor: 0 @ 0) y > 100
]

{ #category : 'tests' }
MRDataTransformTest >> testLogScaleMapsDecadesEvenly [

	| transform |
	transform := self dataTransform
		             yLimits: #( 1 100 );
		             yScale: #log;
		             yourself.
	self assert: (transform pointFor: 0 @ 10) y closeTo: 50
]

{ #category : 'tests' }
MRDataTransformTest >> testMiddle [

	self assert: (self dataTransform pointFor: 5 @ 50) equals: 100 @ 50
]

{ #category : 'tests' }
MRDataTransformTest >> testRectangleFor [

	self assert: (self dataTransform rectangleFor: (2 @ 0 corner: 4 @ 50)) equals: (40 @ 50 corner: 80 @ 100)
]
