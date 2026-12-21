"
I test `MREnumeratedPalette` and the factories of its subclasses: the sizes and names of the schemes, the order of their colors, the wrap around of `colorAt:` and the errors for unknown sizes.
"
Class {
	#name : 'MREnumeratedPaletteTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MREnumeratedPaletteTest >> testColorAtWrapsAround [

	| palette |
	palette := MRQualitativePalette set1.
	self assert: (palette colorAt: palette size + 2) equals: (palette colorAt: 2)
]

{ #category : 'tests' }
MREnumeratedPaletteTest >> testColorsAreColors [

	self assert: (MRQualitativePalette set1 colors allSatisfy: [ :each | each isColor ])
]

{ #category : 'tests' }
MREnumeratedPaletteTest >> testDefaultIsTab10 [

	self assert: MRPalette default colors equals: MRQualitativePalette tab10 colors
]

{ #category : 'tests' }
MREnumeratedPaletteTest >> testDivergingPaletteHasTheAskedSize [

	self assert: ((3 to: 11) allSatisfy: [ :each | (MRDivergingPalette rdbu: each) size = each ])
]

{ #category : 'tests - errors' }
MREnumeratedPaletteTest >> testDivergingPaletteOfAnUnknownSizeRaisesError [

	self should: [ MRDivergingPalette rdbu: 2 ] raise: Error
]

{ #category : 'tests' }
MREnumeratedPaletteTest >> testEverySchemeHasItsSizes [

	self assert: (MRSequentialPalette schemes allSatisfy: [ :each |
		 (3 to: 9) allSatisfy: [ :size | (MRSequentialPalette perform: each with: size) size = size ] ]).
	self assert: (MRDivergingPalette schemes allSatisfy: [ :each |
		 (3 to: 11) allSatisfy: [ :size | (MRDivergingPalette perform: each with: size) size = size ] ])
]

{ #category : 'tests' }
MREnumeratedPaletteTest >> testMdl200GoesFromRedToBlueGrey [

	self assert: MRMDLChartingPalette mdl200 name equals: 'mdl200'.
	self assert: (MRMDLChartingPalette mdl200 colorAt: 1) equals: (MRPalette colorFromTriplet: #( 16rEF 16r9A 16r9A )).
	self assert: (MRMDLChartingPalette mdl200 colorAt: 18) equals: (MRPalette colorFromTriplet: #( 16rEE 16rEE 16rEE )).
	self assert: (MRMDLChartingPalette mdl200 colorAt: 19) equals: (MRPalette colorFromTriplet: #( 16rB0 16rBE 16rC5 ))
]

{ #category : 'tests' }
MREnumeratedPaletteTest >> testMdlMixedSchemesAreNamedAfterTheirRow [

	self assert: MRMDLChartingPalette mdl200Mixed name equals: 'mdl200Mixed'.
	self assert: MRMDLChartingPalette mdl300Mixed name equals: 'mdl300Mixed'.
	self assert: MRMDLChartingPalette mdl400Mixed name equals: 'mdl400Mixed'.
	self assert: MRMDLChartingPalette mdl500Mixed name equals: 'mdl500Mixed'
]

{ #category : 'tests' }
MREnumeratedPaletteTest >> testMdlMixedSchemesHoldTheColorsOfTheirRow [

	self assert: MRMDLChartingPalette mdl200Mixed colors asSet equals: MRMDLChartingPalette mdl200 colors asSet.
	self assert: MRMDLChartingPalette mdl300Mixed colors asSet equals: MRMDLChartingPalette mdl300 colors asSet.
	self assert: MRMDLChartingPalette mdl400Mixed colors asSet equals: MRMDLChartingPalette mdl400 colors asSet.
	self assert: MRMDLChartingPalette mdl500Mixed colors asSet equals: MRMDLChartingPalette mdl500 colors asSet
]

{ #category : 'tests' }
MREnumeratedPaletteTest >> testMdlMixedSchemesListTheirHuesInTheSameOrder [

	| orders |
	orders := {
		          (MRMDLChartingPalette mdl200 -> MRMDLChartingPalette mdl200Mixed).
		          (MRMDLChartingPalette mdl300 -> MRMDLChartingPalette mdl300Mixed).
		          (MRMDLChartingPalette mdl400 -> MRMDLChartingPalette mdl400Mixed).
		          (MRMDLChartingPalette mdl500 -> MRMDLChartingPalette mdl500Mixed) } collect: [ :each |
		          each value colors collect: [ :color | each key colors indexOf: color ] ].
	self assert: orders asSet size equals: 1
]

{ #category : 'tests' }
MREnumeratedPaletteTest >> testMdlMixedSchemesSeparateTheNeighborsOfTheirRow [
	"Two colors following each other, the last and the first included, do not follow each other in the row."

	| row mixed |
	row := MRMDLChartingPalette mdl500 colors.
	mixed := MRMDLChartingPalette mdl500Mixed.
	self assert:
		((1 to: 19) allSatisfy: [ :each | ((row indexOf: (mixed colorAt: each)) - (row indexOf: (mixed colorAt: each + 1))) abs > 1 ])
]

{ #category : 'tests' }
MREnumeratedPaletteTest >> testMdlMixedSchemesStartWithBlueAmberPurpleGreenBrown [

	self
		assert: (MRMDLChartingPalette mdl500Mixed colors first: 5) asArray
		equals:
			(#( #( 16r21 16r96 16rF3 ) #( 16rFF 16rC1 16r07 ) #( 16r9C 16r27 16rB0 ) #( 16r4C 16rAF 16r50 ) #( 16r79 16r55 16r48 ) )
				 collect: [ :each | MRPalette colorFromTriplet: each ])
]

{ #category : 'tests' }
MREnumeratedPaletteTest >> testMdlSchemesAreNamedAfterTheirRow [

	self assert: MRMDLChartingPalette mdl300 name equals: 'mdl300'.
	self assert: MRMDLChartingPalette mdl400 name equals: 'mdl400'.
	self assert: MRMDLChartingPalette mdl500 name equals: 'mdl500'
]

{ #category : 'tests' }
MREnumeratedPaletteTest >> testMdlSchemesEndWithTheirBlueGrey [

	self assert: (MRMDLChartingPalette mdl300 colorAt: 19) equals: (MRPalette colorFromTriplet: #( 16r90 16rA4 16rAE )).
	self assert: (MRMDLChartingPalette mdl400 colorAt: 19) equals: (MRPalette colorFromTriplet: #( 16r78 16r90 16r9C )).
	self assert: (MRMDLChartingPalette mdl500 colorAt: 19) equals: (MRPalette colorFromTriplet: #( 16r60 16r7D 16r8B ))
]

{ #category : 'tests' }
MREnumeratedPaletteTest >> testMdlSchemesHaveNineteenDistinctColors [

	| palettes |
	palettes := MRMDLChartingPalette schemes collect: [ :each | MRMDLChartingPalette perform: each ].
	self assert: palettes size equals: 8.
	self assert: (palettes allSatisfy: [ :each | each size = 19 and: [ each colors asSet size = 19 ] ])
]

{ #category : 'tests' }
MREnumeratedPaletteTest >> testMdlSchemesListTheirHuesInTheSameOrder [
	"Grey, the only color without saturation, is the 18th of every scheme."

	self assert: ({
		 MRMDLChartingPalette mdl300.
		 MRMDLChartingPalette mdl400.
		 MRMDLChartingPalette mdl500 } allSatisfy: [ :each |
			 (each colors detect: [ :color | color saturation isZero ]) == (each colors at: 18) ])
]

{ #category : 'tests' }
MREnumeratedPaletteTest >> testMdlSchemesStartWithTheirRed [

	self assert: (MRMDLChartingPalette mdl300 colorAt: 1) equals: (MRPalette colorFromTriplet: #( 16rE5 16r73 16r73 )).
	self assert: (MRMDLChartingPalette mdl400 colorAt: 1) equals: (MRPalette colorFromTriplet: #( 16rEF 16r53 16r50 )).
	self assert: (MRMDLChartingPalette mdl500 colorAt: 1) equals: (MRPalette colorFromTriplet: #( 16rF4 16r43 16r36 ))
]

{ #category : 'tests' }
MREnumeratedPaletteTest >> testNameIsTheOneOfTheScheme [

	self assert: MRQualitativePalette set1 name equals: 'set1'.
	self assert: (MRSequentialPalette blues: 5) name equals: 'blues'
]

{ #category : 'tests - comparing' }
MREnumeratedPaletteTest >> testPalettesWithOtherColorsAreNotEqual [

	self deny: (MRSequentialPalette blues: 5) equals: (MRSequentialPalette blues: 9)
]

{ #category : 'tests - comparing' }
MREnumeratedPaletteTest >> testPalettesWithTheSameNameAndColorsAreEqual [

	self assert: MRQualitativePalette set1 equals: MRQualitativePalette set1.
	self assert: MRQualitativePalette set1 hash equals: MRQualitativePalette set1 hash
]

{ #category : 'tests' }
MREnumeratedPaletteTest >> testSequentialPaletteGoesFromLightToDark [

	| palette |
	palette := MRSequentialPalette greys: 9.
	self assert: (palette colorAt: 1) equals: Color white.
	self assert: (palette colorAt: 9) equals: Color black
]

{ #category : 'tests' }
MREnumeratedPaletteTest >> testSequentialPaletteHasTheAskedSize [

	self assert: ((3 to: 9) allSatisfy: [ :each | (MRSequentialPalette blues: each) size = each ])
]

{ #category : 'tests - errors' }
MREnumeratedPaletteTest >> testSequentialPaletteOfAnUnknownSizeRaisesError [

	self should: [ MRSequentialPalette blues: 10 ] raise: Error
]

{ #category : 'tests' }
MREnumeratedPaletteTest >> testSmallSequentialPaletteIsNotTheStartOfTheLargeOne [

	self deny: (MRSequentialPalette blues: 3) colors equals: ((MRSequentialPalette blues: 9) colors first: 3)
]

{ #category : 'tests' }
MREnumeratedPaletteTest >> testTab10StartsWithBlueAndOrange [

	self assert: (MRQualitativePalette tab10 colorAt: 1) equals: (Color
		 r: 31
		 g: 119
		 b: 180
		 range: 255).
	self assert: (MRQualitativePalette tab10 colorAt: 2) equals: (Color
		 r: 255
		 g: 127
		 b: 14
		 range: 255)
]
