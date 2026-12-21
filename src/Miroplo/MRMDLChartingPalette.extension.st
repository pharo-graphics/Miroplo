Extension { #name : 'MRMDLChartingPalette' }

{ #category : '*Miroplo' }
MRMDLChartingPalette class >> exampleMDLCharting [
	"Show the four rows of Material Design colors, from the lightest to the darkest, then their mixed versions."

	<example>
	^ self
		  demoOpen: {
			  self instanceMdl200.
			  self instanceMdl300.
			  self instanceMdl400.
			  self instanceMdl500.
			  self instanceMdl200Mixed.
			  self instanceMdl300Mixed.
			  self instanceMdl400Mixed.
			  self instanceMdl500Mixed }
		  title: 'MDL charting palettes'
]
