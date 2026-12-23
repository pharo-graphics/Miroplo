"
I test the placement of `MRBarLabel` around the pixel bounds of its bar, without a chart: the bar rectangle and the label extent are given.
"
Class {
	#name : 'MRBarLabelTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests-Bar',
	#package : 'Miroplo-Tests',
	#tag : 'Bar'
}

{ #category : 'helpers' }
MRBarLabelTest >> labelPlaced: aPlacement side: aSide [

	^ MRBarLabel
		  patch: MRRectanglePatch new
		  text: '12'
		  placement: aPlacement
		  side: aSide
]

{ #category : 'tests' }
MRBarLabelTest >> testInsideDoesNotFitInAShortSegment [

	self deny: ((self labelPlaced: #inside side: #up) fits: 12 @ 8 in: (10 @ 50 corner: 30 @ 55))
]

{ #category : 'tests' }
MRBarLabelTest >> testInsideFitsWhenTheBarIsLargeEnough [

	self assert: ((self labelPlaced: #inside side: #up) fits: 12 @ 8 in: (10 @ 50 corner: 30 @ 100))
]

{ #category : 'tests' }
MRBarLabelTest >> testInsideIsCenteredInTheBar [

	| label |
	label := self labelPlaced: #inside side: #up.
	self assert: (label boundsAround: (10 @ 50 corner: 30 @ 100) extent: 12 @ 8) equals: (14 @ 71 extent: 12 @ 8)
]

{ #category : 'tests' }
MRBarLabelTest >> testIsMeasuredFromItsText [
	"Regression: a label once answered the side of its bar to direction, which BlElement uses for the layout direction, and was measured empty."

	| label |
	label := self labelPlaced: #outside side: #up.
	label measure: BlExtentMeasurementSpec unspecified.
	self assert: label measuredExtent x > 0
]

{ #category : 'tests' }
MRBarLabelTest >> testOutsideAlwaysFits [

	self assert: ((self labelPlaced: #outside side: #up) fits: 12 @ 8 in: (10 @ 50 corner: 30 @ 50))
]

{ #category : 'tests' }
MRBarLabelTest >> testOutsideDownIsCenteredBelowTheBar [

	| label |
	label := self labelPlaced: #outside side: #down.
	self assert: (label boundsAround: (10 @ 50 corner: 30 @ 100) extent: 12 @ 8) equals: (14 @ (100 + label spacing) extent: 12 @ 8)
]

{ #category : 'tests' }
MRBarLabelTest >> testOutsideLeftIsCenteredLeftOfTheBar [

	| label |
	label := self labelPlaced: #outside side: #left.
	self assert: (label boundsAround: (10 @ 50 corner: 30 @ 70) extent: 12 @ 8) equals: (10 - label spacing - 12 @ 56 extent: 12 @ 8)
]

{ #category : 'tests' }
MRBarLabelTest >> testOutsideRightIsCenteredRightOfTheBar [

	| label |
	label := self labelPlaced: #outside side: #right.
	self assert: (label boundsAround: (10 @ 50 corner: 30 @ 70) extent: 12 @ 8) equals: (30 + label spacing @ 56 extent: 12 @ 8)
]

{ #category : 'tests' }
MRBarLabelTest >> testOutsideUpIsCenteredAboveTheBar [

	| label |
	label := self labelPlaced: #outside side: #up.
	self assert: (label boundsAround: (10 @ 50 corner: 30 @ 100) extent: 12 @ 8) equals: (14 @ (42 - label spacing) extent: 12 @ 8)
]

{ #category : 'tests' }
MRBarLabelTest >> testTextIsItsString [

	self assert: (self labelPlaced: #outside side: #up) text asString equals: '12'
]
