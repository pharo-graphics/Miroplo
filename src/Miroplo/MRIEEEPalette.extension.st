Extension { #name : 'MRIEEEPalette' }

{ #category : '*Miroplo' }
MRIEEEPalette class >> exampleColors [
	"Show the 100%, 75%, 50% and 25% tints of each color."

	<example>
	^ self demoOpen: self colorPalettes title: 'IEEE colors and their tints'
]

{ #category : '*Miroplo' }
MRIEEEPalette class >> exampleTints [
	"Show the palettes of all the colors: in one tint, then in two, three and four tints."

	<example>
	^ self demoOpen: self tintPalettes title: 'IEEE palettes'
]
