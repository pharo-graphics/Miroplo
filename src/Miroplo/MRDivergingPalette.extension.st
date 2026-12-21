Extension { #name : 'MRDivergingPalette' }

{ #category : '*Miroplo' }
MRDivergingPalette class >> exampleDiverging [
	"Show all the diverging schemes with eleven colors."

	<example>
	^ self demoOpen: (self schemes collect: [ :each | self perform: each with: 11 ]) title: 'Diverging palettes'
]
