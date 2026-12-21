Extension { #name : 'MRQualitativePalette' }

{ #category : '*Miroplo' }
MRQualitativePalette class >> exampleQualitative [
	"Show all the qualitative schemes."

	<example>
	^ self demoOpen: (self schemes collect: [ :each | self perform: each ]) title: 'Qualitative palettes'
]
