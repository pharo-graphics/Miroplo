Extension { #name : 'MRInterpolatedPalette' }

{ #category : '*Miroplo' }
MRInterpolatedPalette class >> exampleFifteenColors [
	"Show fifteen colors of viridis, evenly spaced."

	<example>
	^ self
		  demoOpen: { (MREnumeratedPalette name: 'viridis' colors: (self instanceViridis sampleColors: 15)) }
		  title: 'Fifteen colors of viridis'
]
