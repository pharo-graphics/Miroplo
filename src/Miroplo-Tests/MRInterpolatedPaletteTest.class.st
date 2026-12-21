"
I test `MRInterpolatedPalette`: the ends of viridis, the interpolation between anchors and the clipping of the fractions.
"
Class {
	#name : 'MRInterpolatedPaletteTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRInterpolatedPaletteTest >> testColorAtInterpolatesBetweenAnchors [

	| middle |
	middle := MRInterpolatedPalette viridis colorAt: 0.05.
	self assert: middle red closeTo: 68 + 72 / 2 / 255 precision: 0.01
]

{ #category : 'tests' }
MRInterpolatedPaletteTest >> testFractionsAreClippedBetweenZeroAndOne [

	| palette |
	palette := MRInterpolatedPalette viridis.
	self assert: (palette colorAt: -1) equals: (palette colorAt: 0).
	self assert: (palette colorAt: 2) equals: (palette colorAt: 1)
]

{ #category : 'tests' }
MRInterpolatedPaletteTest >> testInfernoEnds [

	self assert: (MRInterpolatedPalette inferno colorAt: 0) equals: (MRPalette colorFromTriplet: #( 0 0 4 )).
	self assert: (MRInterpolatedPalette inferno colorAt: 1) equals: (MRPalette colorFromTriplet: #( 252 255 164 ))
]

{ #category : 'tests - comparing' }
MRInterpolatedPaletteTest >> testPalettesWithOtherAnchorsAreNotEqual [

	self
		deny: (MRInterpolatedPalette name: 'ramp' anchors: {
			 Color white.
			 Color black })
		equals: (MRInterpolatedPalette name: 'ramp' anchors: {
			 Color white.
			 Color red })
]

{ #category : 'tests - comparing' }
MRInterpolatedPaletteTest >> testPalettesWithTheSameNameAndAnchorsAreEqual [

	self assert: MRInterpolatedPalette viridis equals: MRInterpolatedPalette viridis.
	self assert: MRInterpolatedPalette viridis hash equals: MRInterpolatedPalette viridis hash
]

{ #category : 'tests' }
MRInterpolatedPaletteTest >> testSampleColorsAreEvenlySpacedFromEndToEnd [

	| palette samples |
	palette := MRInterpolatedPalette viridis.
	samples := palette sampleColors: 15.
	self assert: samples size equals: 15.
	self assert: samples first equals: (palette colorAt: 0).
	self assert: (samples at: 8) equals: (palette colorAt: 0.5).
	self assert: samples last equals: (palette colorAt: 1)
]

{ #category : 'tests' }
MRInterpolatedPaletteTest >> testViridisEnds [

	self assert: (MRInterpolatedPalette viridis colorAt: 0) equals: (Color
		 r: 68
		 g: 1
		 b: 84
		 range: 255).
	self assert: (MRInterpolatedPalette viridis colorAt: 1) equals: (Color
		 r: 253
		 g: 231
		 b: 37
		 range: 255)
]
