Extension { #name : 'MRSequentialPalette' }

{ #category : '*Miroplo' }
MRSequentialPalette class >> exampleSequential [
	"Show all the sequential schemes with nine colors."

	<example>
	^ self demoOpen: (self schemes collect: [ :each | self perform: each with: 9 ]) title: 'Sequential palettes'
]
