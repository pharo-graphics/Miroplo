"
I test the factories of `MRIEEEPalette`: the tints of each color, the colors and the sizes of the palettes of one or more tints, the names of the schemes and the error for an unknown percentage.
"
Class {
	#name : 'MRIEEEPaletteTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRIEEEPaletteTest >> testAllTintsAreDistinct [

	self assert: MRIEEEPalette ieee100And75And50And25 colors asSet size equals: 72
]

{ #category : 'tests' }
MRIEEEPaletteTest >> testColorPalettesGoFromDarkToLight [

	self assert: (MRIEEEPalette colorPalettes allSatisfy: [ :each |
		 | luminances |
		 luminances := each colors collect: [ :color | color luminance ].
		 luminances = luminances sorted ])
]

{ #category : 'tests' }
MRIEEEPaletteTest >> testColorPalettesHaveFourColors [

	self assert: MRIEEEPalette colorPalettes size equals: 18.
	self assert: (MRIEEEPalette colorPalettes allSatisfy: [ :each | each size = 4 ])
]

{ #category : 'tests' }
MRIEEEPaletteTest >> testColorPalettesHoldTheirFourTints [

	self
		assert: (MRIEEEPalette ieeeBlue colors collect: [ :each | each asHexString ])
		equals: #( '00629B' '477CA7' '809DBD' 'BAC6D9' ).
	self assert: (MRIEEEPalette gray colors collect: [ :each | each asHexString ]) equals: #( '75787B' '95979A' 'B7B8BA' 'DADBDC' )
]

{ #category : 'tests' }
MRIEEEPaletteTest >> testOneTintPalettesFollowTheOrderOfTheColors [

	self assert: MRIEEEPalette ieee50 colors equals: (MRIEEEPalette colorPalettes collect: [ :each | each colorAt: 3 ])
]

{ #category : 'tests' }
MRIEEEPaletteTest >> testOneTintPalettesStartWithTheTintOfIeeeBlue [

	self assert: (MRIEEEPalette ieee100 colorAt: 1) asHexString equals: '00629B'.
	self assert: (MRIEEEPalette ieee75 colorAt: 1) asHexString equals: '477CA7'.
	self assert: (MRIEEEPalette ieee50 colorAt: 1) asHexString equals: '809DBD'.
	self assert: (MRIEEEPalette ieee25 colorAt: 1) asHexString equals: 'BAC6D9'
]

{ #category : 'tests' }
MRIEEEPaletteTest >> testSchemesAreNamedAfterTheirSelector [

	MRIEEEPalette schemes do: [ :each | self assert: (MRIEEEPalette perform: each) name equals: each asString ]
]

{ #category : 'tests' }
MRIEEEPaletteTest >> testSchemesListTheColorPalettesThenTheTintPalettes [

	self
		assert: MRIEEEPalette schemes
		equals: (MRIEEEPalette colorPalettes , MRIEEEPalette tintPalettes collect: [ :each | each name asSymbol ])
]

{ #category : 'tests' }
MRIEEEPaletteTest >> testTintSchemesAreAllDifferent [

	| colorSets |
	colorSets := MRIEEEPalette tintPalettes collect: [ :each | each colors asSet ] as: Set.
	self assert: colorSets size equals: 15
]

{ #category : 'tests' }
MRIEEEPaletteTest >> testTintSchemesHoldEighteenColorsPerPercentage [
	"There are four palettes of one tint, six of two, four of three and one of four."

	self
		assert: (MRIEEEPalette tintPalettes collect: [ :each | each size ])
		equals: #( 18 18 18 18 36 36 36 36 36 36 54 54 54 54 72 )
]

{ #category : 'tests' }
MRIEEEPaletteTest >> testTintsKeepTheOrderOfThePercentages [

	self assert: (MRIEEEPalette tints: #( 25 100 )) colors equals: MRIEEEPalette ieee25 colors , MRIEEEPalette ieee100 colors
]

{ #category : 'tests - errors' }
MRIEEEPaletteTest >> testTintsOfAnUnknownPercentageRaisesError [

	self should: [ MRIEEEPalette tints: #( 75 60 ) ] raise: Error
]

{ #category : 'tests' }
MRIEEEPaletteTest >> testTwoTintsPaletteHoldsOneTintThenTheOther [

	self assert: MRIEEEPalette ieee75And50 size equals: 36.
	self assert: (MRIEEEPalette ieee75And50 colors first: 18) equals: MRIEEEPalette ieee75 colors.
	self assert: (MRIEEEPalette ieee75And50 colors last: 18) equals: MRIEEEPalette ieee50 colors
]
