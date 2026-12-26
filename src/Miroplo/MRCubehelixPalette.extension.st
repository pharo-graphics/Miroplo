Extension { #name : 'MRCubehelixPalette' }

{ #category : '*Miroplo' }
MRCubehelixPalette class >> exampleChart [
	"Show lines that can be told apart once printed in grey."

	<example>
	| figure chart |
	figure := MRFigure rows: 1 columns: 1.
	figure uniquePalette: self instanceFiveColors.
	chart := figure charts first.
	1 to: 5 do: [ :each | (chart addPlotter: (MRLinePlot xValues: (0 to: 10) yValues: ((0 to: 10) collect: [ :x | x * each ]))) label: ('times {1}' format: { each }) ].
	chart legend.
	^ figure show: 'Cubehelix colors'
]

{ #category : '*Miroplo' }
MRCubehelixPalette class >> exampleCubehelix [
	"Show the cubehelix schemes of sixteen colors, and one of chosen settings."

	<example>
	^ self
		  demoOpen: {
			  self classic.
			  self perceptualRainbow.
			  self purple.
			  self jimSpecial.
			  self red.
			  self cubehelix1.
			  self cubehelix2.
			  self cubehelix3.
			  self instanceCustom }
		  title: 'Cubehelix palettes'
]

{ #category : '*Miroplo' }
MRCubehelixPalette class >> exampleGreyPrinting [
	"Show palettes above their version in grey: cubehelix colors stay apart."

	<example>
	^ self
		  demoOpen: ({
			   self instanceClassic.
			   self instanceFiveColors.
			   MRQualitativePalette instanceTab10 } flatCollect: [ :each |
				   {
					   each.
					   (self greyVersionOf: each) } ])
		  title: 'Palettes printed in grey'
]

{ #category : '*Miroplo' }
MRCubehelixPalette class >> greyVersionOf: aPalette [
	"Answer the palette of the colors of aPalette as they are printed in grey."

	^ MREnumeratedPalette
		  name: aPalette name , ' (grey)'
		  colors: (aPalette colors collect: [ :each | Color gray: 0.3 * each red + (0.59 * each green) + (0.11 * each blue) ])
]
