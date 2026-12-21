Extension { #name : 'MRPalette' }

{ #category : '*Miroplo' }
MRPalette class >> demoOpen: aCollectionOfPalettes title: aString [
	"Open a space showing each palette on a row, large enough for the palette with the most sample colors."

	| space swatchCount |
	swatchCount := (aCollectionOfPalettes collect: [ :each | each sampleColors size ]) max.
	space := BlSpace new.
	space
		title: aString;
		extent: (swatchCount * 12 + 186 max: 480) @ (aCollectionOfPalettes size * 18 + 20).
	space root
		layout: (BlLinearLayout vertical cellSpacing: 3);
		padding: (BlInsets all: 8);
		addChildren: (aCollectionOfPalettes collect: [ :each | self demoRowOf: each ]).
	space show.
	^ space
]

{ #category : '*Miroplo' }
MRPalette class >> demoRowOf: aPalette [
	"Answer a row with the name of aPalette and a swatch per sample color."

	| label swatches |
	label := BlTextElement new
		         text: (aPalette name asRopedText fontSize: 11);
		         width: 170;
		         yourself.
	swatches := aPalette sampleColors collect: [ :each |
		            BlElement new
			            background: each;
			            extent: 12 @ 14;
			            yourself ].
	^ BlElement new
		  layout: BlLinearLayout horizontal;
		  constraintsDo: [ :c |
			  c horizontal fitContent.
			  c vertical fitContent ];
		  addChild: label;
		  addChildren: swatches;
		  yourself
]

{ #category : '*Miroplo' }
MRPalette class >> examplePalettes [
	"Show a palette of each kind: qualitative, sequential, diverging and interpolated."

	<example>
	^ self
		  demoOpen: {
			  MRQualitativePalette instanceTab10.
			  MRSequentialPalette instanceBlues.
			  MRDivergingPalette instanceRdbu.
			  MRInterpolatedPalette instanceViridis }
		  title: 'Palettes'
]
