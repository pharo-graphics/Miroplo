"
I test `MRColorScale`: the numbers at its ends, the clipping, and the logarithmic scale.
"
Class {
	#name : 'MRColorScaleTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRColorScaleTest >> newScale [

	^ MRColorScale new
		  colorMap: [ :fraction | Color gray: fraction ];
		  yourself
]

{ #category : 'tests - defaults' }
MRColorScaleTest >> testAutomaticLimitsFitTheNumbersAgain [

	| scale |
	scale := MRColorScale new.
	scale
		vMin: -5;
		vMax: 50;
		automaticLimits;
		fitTo: #( 1 2 3 ).
	self assert: scale limits equals: #( 1 3 )
]

{ #category : 'tests' }
MRColorScaleTest >> testBeLinearAfterBeLogarithmicMapsLinearly [

	| scale |
	scale := self newScale.
	scale
		beLogarithmic;
		beLinear;
		fitTo: #( 0 10 ).
	self deny: scale isLogarithmic.
	self assert: (scale fractionOf: 5) equals: 1 / 2
]

{ #category : 'tests' }
MRColorScaleTest >> testCenterMakesTheEndsSymmetric [

	| scale |
	scale := self newScale.
	scale
		center: 0;
		fitTo: #( -1 4 ).
	self assert: scale limits equals: #( -4 4 ).
	self assert: (scale fractionOf: 0) equals: 1 / 2
]

{ #category : 'tests' }
MRColorScaleTest >> testColorForMapsTheFractionThroughTheColorMap [

	| scale |
	scale := self newScale.
	scale fitTo: #( 0 10 ).
	self assert: (scale colorFor: 10) equals: Color white.
	scale colorMap: MRInterpolatedPalette viridis.
	self assert: (scale colorFor: 10) equals: (MRInterpolatedPalette viridis colorAt: 1)
]

{ #category : 'tests' }
MRColorScaleTest >> testEqualNumbersAreAtTheStart [

	| scale |
	scale := self newScale.
	scale fitTo: #( 5 5 ).
	self assert: (scale fractionOf: 5) equals: 0
]

{ #category : 'tests' }
MRColorScaleTest >> testFitToSpansTheNumbers [

	| scale |
	scale := self newScale.
	scale fitTo: #( 2 6 4 ).
	self assert: (scale fractionOf: 2) equals: 0.
	self assert: (scale fractionOf: 4) equals: 1 / 2.
	self assert: (scale fractionOf: 6) equals: 1
]

{ #category : 'tests' }
MRColorScaleTest >> testFractionsAreClipped [

	| scale |
	scale := self newScale.
	scale
		vMin: 3;
		vMax: 4;
		fitTo: #(  ).
	self assert: (scale fractionOf: 0) equals: 0.
	self assert: (scale fractionOf: 10) equals: 1
]

{ #category : 'tests' }
MRColorScaleTest >> testGivenEndsWinOverTheNumbers [

	| scale |
	scale := self newScale.
	scale
		vMin: 0;
		vMax: 8;
		fitTo: #( 2 6 4 ).
	self assert: (scale fractionOf: 2) equals: 1 / 4
]

{ #category : 'tests' }
MRColorScaleTest >> testLimitsAreTheEnds [

	| scale |
	scale := MRColorScale new.
	scale
		vMax: 10;
		fitTo: #( 2 5 ).
	self assert: scale limits equals: #( 2 10 )
]

{ #category : 'tests' }
MRColorScaleTest >> testLogarithmicScaleFollowsTheOrdersOfMagnitude [

	| scale |
	scale := self newScale.
	scale
		beLogarithmic;
		fitTo: #( 1 10 100 ).
	self assert: (scale fractionOf: 10) closeTo: 0.5
]

{ #category : 'tests' }
MRColorScaleTest >> testLogarithmicScaleIgnoresZeroAndNegativeNumbers [

	| scale |
	scale := self newScale.
	scale
		beLogarithmic;
		fitTo: #( -1 0 1 10 100 ).
	self assert: (scale fractionOf: 1) equals: 0.
	self assert: (scale colorFor: 0) isTransparent.
	self assert: (scale colorFor: -1) isTransparent
]

{ #category : 'tests - defaults' }
MRColorScaleTest >> testNoCenterForgetsTheCenter [

	| scale |
	scale := MRColorScale new.
	scale
		center: 10;
		noCenter;
		fitTo: #( 1 2 3 ).
	self assert: scale limits equals: #( 1 3 )
]
