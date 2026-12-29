"
I test `MRFigure`: its default size, its grid of charts and the palette it gives them.
"
Class {
	#name : 'MRFigureTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests - palette' }
MRFigureTest >> testANewFigureDoesNotShareAPalette [

	self deny: MRFigure new sharesPalette
]

{ #category : 'tests - palette' }
MRFigureTest >> testChartPersonalPaletteLeavesThePalettesOfTheCharts [

	| figure palette |
	palette := MRQualitativePalette set1.
	figure := MRFigure new.
	figure
		uniquePalette: palette;
		chartPersonalPalette.
	self assert: figure charts first palette identicalTo: palette
]

{ #category : 'tests - palette' }
MRFigureTest >> testChartWithAnEqualPaletteIsNotRecomputed [

	| figure chart patch |
	chart := MRChart new.
	chart palette: MRQualitativePalette set1.
	patch := (chart addPlotter: MRLinePlot instanceSine) patches first.
	figure := MRFigure new.
	figure uniquePalette: MRQualitativePalette set1.
	figure chartAtRow: 1 column: 1 put: chart.
	self assert: chart plotters first patches first identicalTo: patch
]

{ #category : 'tests' }
MRFigureTest >> testChartsAreCountedRowByRow [

	| figure |
	figure := MRFigure rows: 2 columns: 3.
	self assert: (figure chartAtRow: 2 column: 1) identicalTo: (figure charts at: 4)
]

{ #category : 'tests - placing charts' }
MRFigureTest >> testChartsAreNotTheCollectionOfTheChildren [

	| figure chart |
	figure := MRFigure rows: 1 columns: 2.
	chart := figure chartAtRow: 1 column: 1.
	figure charts at: 1 put: MRChart new.
	self assert: figure children first identicalTo: chart
]

{ #category : 'tests' }
MRFigureTest >> testDefaultExtentIs640By480 [

	| figure |
	figure := MRFigure new.
	figure inNewHeadlessSpaceDo: [ :space |
		space settle.
		self assert: figure extent equals: 640 @ 480 ]
]

{ #category : 'tests' }
MRFigureTest >> testFigureExtentIsTheDefaultSizeBeforeLayout [

	self assert: MRFigure new figureExtent equals: 640 @ 480
]

{ #category : 'tests' }
MRFigureTest >> testFigureExtentIsTheSizeAskedWithExtent [

	self
		assert: (MRFigure new
			 extent: 900 @ 520;
			 yourself) figureExtent
		equals: 900 @ 520
]

{ #category : 'tests' }
MRFigureTest >> testFigureExtentOfAFigureFillingItsParentIsItsExtent [

	| figure |
	figure := MRFigure new.
	figure inNewHeadlessSpaceDo: [ :space |
		figure constraintsDo: [ :c |
			c horizontal matchParent.
			c vertical matchParent ].
		space extent: 300 @ 200.
		space settle.
		self assert: figure figureExtent equals: figure extent ]
]

{ #category : 'tests - palette' }
MRFigureTest >> testNewChartsTakeTheFigurePalette [

	| figure palette |
	palette := MRQualitativePalette set1.
	figure := MRFigure new.
	figure uniquePalette: palette.
	figure rows: 2 columns: 1.
	self assert: (figure charts allSatisfy: [ :each | each palette == palette ])
]

{ #category : 'tests' }
MRFigureTest >> testNewFigureHasOneChart [

	self assert: MRFigure new charts size equals: 1
]

{ #category : 'tests - palette' }
MRFigureTest >> testPaletteIsGivenToAllCharts [

	| figure palette |
	palette := MRQualitativePalette set1.
	figure := MRFigure rows: 1 columns: 2.
	figure uniquePalette: palette.
	self assert: (figure charts allSatisfy: [ :each | each palette == palette ])
]

{ #category : 'tests - palette' }
MRFigureTest >> testPaletteIsTheUniqueOne [

	| figure palette |
	palette := MRQualitativePalette set1.
	figure := MRFigure new.
	figure uniquePalette: palette.
	self assert: figure palette identicalTo: palette
]

{ #category : 'tests - palette errors' }
MRFigureTest >> testPaletteRaisesAnErrorWhenEachChartHasItsOwn [

	self should: [ MRFigure new palette ] raise: Error
]

{ #category : 'tests - placing charts' }
MRFigureTest >> testPlacedChartIsAChildOfTheFigure [

	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	figure chartAtRow: 1 column: 1 put: chart.
	self assert: chart parent identicalTo: figure.
	self assert: (figure chartAtRow: 1 column: 1) identicalTo: chart
]

{ #category : 'tests - palette' }
MRFigureTest >> testPlacedChartKeepsItsPaletteAfterChartPersonalPalette [

	| figure palette chart |
	palette := MRQualitativePalette set1.
	figure := MRFigure new.
	figure
		uniquePalette: MRQualitativePalette tab10;
		chartPersonalPalette.
	chart := MRChart new.
	chart palette: palette.
	figure chartAtRow: 1 column: 1 put: chart.
	self assert: chart palette identicalTo: palette
]

{ #category : 'tests - palette' }
MRFigureTest >> testPlacedChartKeepsItsPaletteByDefault [

	| figure palette chart |
	palette := MRQualitativePalette set1.
	figure := MRFigure new.
	chart := MRChart new.
	chart palette: palette.
	figure chartAtRow: 1 column: 1 put: chart.
	self assert: chart palette identicalTo: palette
]

{ #category : 'tests - placing charts' }
MRFigureTest >> testPlacedChartKeepsTheOrderOfTheCharts [

	| figure chart first |
	figure := MRFigure rows: 1 columns: 2.
	first := figure chartAtRow: 1 column: 1.
	chart := MRChart new.
	figure chartAtRow: 1 column: 2 put: chart.
	self assert: figure children asArray equals: {
		first.
		chart }.
	self assert: figure charts asArray equals: {
		first.
		chart }
]

{ #category : 'tests - palette' }
MRFigureTest >> testPlacedChartTakesTheUniquePalette [

	| figure palette chart |
	palette := MRQualitativePalette set1.
	figure := MRFigure new.
	figure uniquePalette: palette.
	chart := MRChart new.
	figure chartAtRow: 1 column: 1 put: chart.
	self assert: chart palette identicalTo: palette
]

{ #category : 'tests - placing charts' }
MRFigureTest >> testPlacedFirstChartKeepsTheOrderOfTheCharts [

	| figure chart second |
	figure := MRFigure rows: 1 columns: 2.
	second := figure chartAtRow: 1 column: 2.
	chart := MRChart new.
	figure chartAtRow: 1 column: 1 put: chart.
	self assert: figure children asArray equals: {
		chart.
		second }.
	self assert: figure charts asArray equals: {
		chart.
		second }
]

{ #category : 'tests - palette' }
MRFigureTest >> testPlottersOfAChartAlreadyWithTheUniquePaletteAreNotRecomputed [

	| figure palette chart bars patch |
	palette := MRQualitativePalette set1.
	figure := MRFigure new.
	figure uniquePalette: palette.
	chart := MRChart new.
	chart palette: palette.
	bars := chart barXValues: #( 1 2 ) heightValues: #( 3 4 ).
	patch := bars patches first.
	figure chartAtRow: 1 column: 1 put: chart.
	self assert: bars patches first identicalTo: patch
]

{ #category : 'tests - placing charts' }
MRFigureTest >> testReplacedChartHasNoParent [

	| figure replaced |
	figure := MRFigure new.
	replaced := figure chartAtRow: 1 column: 1.
	figure chartAtRow: 1 column: 1 put: MRChart new.
	self deny: replaced hasParent
]

{ #category : 'tests' }
MRFigureTest >> testRowsColumnsChartClassCreatesChartsOfThatClass [

	| figure |
	figure := MRFigure rows: 1 columns: 2 chartClass: MRPolarChart.
	self assert: figure charts size equals: 2.
	self assert: (figure charts allSatisfy: [ :each | each class = MRPolarChart ])
]

{ #category : 'tests - palette' }
MRFigureTest >> testRowsColumnsChartClassGivesThePalette [

	| figure palette |
	palette := MRQualitativePalette set1.
	figure := MRFigure new.
	figure uniquePalette: palette.
	figure rows: 1 columns: 2 chartClass: MRPolarChart.
	self assert: (figure charts allSatisfy: [ :each | each palette == palette ])
]

{ #category : 'tests' }
MRFigureTest >> testRowsColumnsCreatesAGridOfCharts [

	self assert: (MRFigure rows: 2 columns: 3) charts size equals: 6
]

{ #category : 'tests - saving' }
MRFigureTest >> testSaveAsPDFWritesAPdf [

	self withFileNamed: 'figure.pdf' do: [ :file |
		MRFigure instanceTwoByTwo saveAsPDF: file.
		self assert: (file binaryReadStreamDo: [ :stream | (stream next: 5) asString ]) equals: '%PDF-' ]
]

{ #category : 'tests' }
MRFigureTest >> testSaveAsPNGAtLowDpiDrawsTheWholeFigure [

	| figure |
	figure := MRFigure rows: 1 columns: 1.
	figure extent: 400 @ 400.
	figure chartAtRow: 1 column: 1 put: (MRChart new
		 addPlotter: ((MRScatterPlot xValues: #( 1 4 ) yValues: #( 1 4 ))
			  color: Color blue;
			  markerSize: 20;
			  yourself);
		 yourself).
	self withFileNamed: 'figure.png' do: [ :file |
		| image blue |
		figure saveAsPNG: file dpi: 50.
		image := file binaryReadStreamDo: [ :stream | (PNGReadWriter on: stream) nextImage ].
		"The marker of 4 @ 4 stands in the upper right quarter: some of its pixels are blue."
		blue := (image width // 2 to: image width - 1) anySatisfy: [ :x |
			        (0 to: image height // 2) anySatisfy: [ :y |
				        | color |
				        color := image colorAt: x @ y.
				        color blue - color red > 0.5 ] ].
		self assert: blue ]
]

{ #category : 'tests - saving' }
MRFigureTest >> testSaveAsPNGDpiScalesTheImage [

	self withFileNamed: 'figure.png' do: [ :file |
		MRFigure instanceTwoByTwo saveAsPNG: file dpi: 200.
		self assert: (file binaryReadStreamDo: [ :stream | (PNGReadWriter on: stream) nextImage ]) extent equals: 1280 @ 960 ]
]

{ #category : 'tests - saving' }
MRFigureTest >> testSaveAsPNGHasTheFigureExtent [

	self withFileNamed: 'figure.png' do: [ :file |
		MRFigure instanceTwoByTwo saveAsPNG: file.
		self assert: (file binaryReadStreamDo: [ :stream | (PNGReadWriter on: stream) nextImage ]) extent equals: 640 @ 480 ]
]

{ #category : 'tests - saving' }
MRFigureTest >> testSaveAsSVGAnswersTheFile [

	self withFileNamed: 'figure.svg' do: [ :file | self assert: (MRFigure instanceTwoByTwo saveAsSVG: file) equals: file ]
]

{ #category : 'tests - saving' }
MRFigureTest >> testSaveAsSVGDoesNotDependOnTheExtension [

	self withFileNamed: 'figure.txt' do: [ :file |
		MRFigure instanceTwoByTwo saveAsSVG: file.
		self assert: (file contents includesSubstring: '<svg') ]
]

{ #category : 'tests - saving' }
MRFigureTest >> testSaveAsSVGWritesVectorGraphics [

	self withFileNamed: 'figure.svg' do: [ :file |
		| contents |
		MRFigure instanceTwoByTwo saveAsSVG: file.
		contents := file contents.
		self assert: (contents includesSubstring: '<svg').
		self assert: (contents includesSubstring: 'width="640" height="480"').
		self assert: (contents includesSubstring: '<path').
		self deny: (contents includesSubstring: '<image') ]
]

{ #category : 'tests - palette' }
MRFigureTest >> testUniquePaletteRecolorsThePlacedChart [

	| figure palette chart bars |
	palette := MRQualitativePalette set1.
	chart := MRChart new.
	bars := chart barXValues: #( 1 2 ) heightValues: #( 3 4 ).
	figure := MRFigure new.
	figure uniquePalette: palette.
	figure chartAtRow: 1 column: 1 put: chart.
	self assert: bars patches first background paint color equals: (palette colorAt: 1)
]

{ #category : 'tests - palette' }
MRFigureTest >> testUniquePaletteSharesItAndChartPersonalPaletteStops [

	| figure |
	figure := MRFigure new.
	figure uniquePalette: MRQualitativePalette set1.
	self assert: figure sharesPalette.
	figure chartPersonalPalette.
	self deny: figure sharesPalette
]

{ #category : 'tests - saving' }
MRFigureTest >> withFileNamed: aBasename do: aBlock [
	"Evaluate aBlock with a file of the image directory, deleted afterwards."

	| file |
	file := FileLocator imageDirectory asFileReference / ('MRFigureTest-' , aBasename).
	[ aBlock value: file ] ensure: [ file ensureDelete ]
]
