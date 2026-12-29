"
I test `MRParameter` and `MRParameterBuilder` through the descriptions of `MRBarPlot`, `MRBarSeries` and `MRChart`.
"
Class {
	#name : 'MRParameterTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests-Description',
	#package : 'Miroplo-Tests',
	#tag : 'Description'
}

{ #category : 'helpers' }
MRParameterTest >> parameterNamed: aSymbol of: aClass [

	^ aClass parameters detect: [ :each | each name = aSymbol ]
]

{ #category : 'tests' }
MRParameterTest >> testAlphaChangesByATenth [

	self assert: (self parameterNamed: #alpha: of: MRBarPlot) step equals: 0.1
]

{ #category : 'tests' }
MRParameterTest >> testBarPlotDescribesItsParametersInOrder [

	self
		assert: (MRBarPlot parameters collect: [ :each | each name ] as: Array)
		equals: #( #arrangement #heights #groupWidths #orientation #width: #barGap: #valuesShown #align: #log: #alpha: )
]

{ #category : 'tests' }
MRParameterTest >> testBarSeriesDescribesItsAlpha [

	| parameter |
	parameter := self parameterNamed: #alpha: of: MRBarSeries.
	self assert: parameter minimum equals: 0.
	self assert: parameter maximum equals: 1
]

{ #category : 'tests - base examples' }
MRParameterTest >> testBaseExamplesDeclaredForAnotherClassAreNotMine [

	self deny: (MRChart baseExamples includes: MRBarPlotPlotlyExamples class >> #basePlotlyGrouped)
]

{ #category : 'tests - base examples' }
MRParameterTest >> testBaseExamplesIncludeTheOnesDeclaredForMeElsewhere [

	self assert: (MRBarPlot baseExamples includes: MRBarPlotPlotlyExamples class >> #basePlotlyGrouped).
	self assert: (MRBarPlot baseExamples includes: MRBarPlot class >> #baseFruitSupply)
]

{ #category : 'tests' }
MRParameterTest >> testBooleanShowsBothValues [

	self assert: (self parameterNamed: #log: of: MRBarPlot) shownValues equals: #( false true )
]

{ #category : 'tests' }
MRParameterTest >> testChartDescribesItsAxisTitlesTickLabelsAndLegendLocation [

	self
		assertCollection: (MRChart parameters collect: [ :each | each name ])
		includesAll: #( #xLabel: #yLabel: #xTickLabelAngle: #tickLabelFontSize: #tickLabelColor: #legendLocation: )
]

{ #category : 'tests' }
MRParameterTest >> testChartDescribesItsZeroLine [

	| parameter chart |
	parameter := MRChart parameters detect: [ :each | each name = #yZeroLineShown ].
	chart := MRChart new.
	chart addPlotter: (MRLinePlot xValues: #( 1 2 ) yValues: #( -1 1 )).
	parameter applyValue: true to: chart.
	self assert: chart plotArea zeroLines size equals: 1
]

{ #category : 'tests' }
MRParameterTest >> testChartParametersStartWithTheDefaultsOfANewChart [

	| chart |
	chart := MRChart new.
	#( #xLabel: #yLabel: #xTickLabelAngle: #tickLabelFontSize: #tickLabelColor: #legendLocation: ) do: [ :each |
		self assert: ((self parameterNamed: each of: MRChart) isDefault: (chart perform: each allButLast asSymbol)) ]
]

{ #category : 'tests' }
MRParameterTest >> testChoiceShowsAllItsValues [

	self assert: (self parameterNamed: #arrangement of: MRBarPlot) shownValues equals: #( #grouped #stacked )
]

{ #category : 'tests' }
MRParameterTest >> testCodeOfAKeywordParameter [

	self assert: ((self parameterNamed: #width: of: MRBarPlot) codeFor: 0.5) equals: 'width: 0.5'
]

{ #category : 'tests' }
MRParameterTest >> testCodeOfANamedColor [

	self assert: ((self parameterNamed: #color: of: MRBarSeries) codeFor: Color orange) equals: 'color: Color orange'
]

{ #category : 'tests' }
MRParameterTest >> testCodeOfASymbol [

	self assert: ((self parameterNamed: #yScale: of: MRChart) codeFor: #log) equals: 'yScale: #log'
]

{ #category : 'tests' }
MRParameterTest >> testCodeOfAnOptionIsItsMessage [

	self assert: ((self parameterNamed: #arrangement of: MRBarPlot) codeFor: #stacked) equals: 'beStacked'
]

{ #category : 'tests' }
MRParameterTest >> testDefaultBaseExampleIsOneOfTheClassItself [

	self assert: MRLinePlot defaultBaseExample selector equals: #baseSine.
	self assert: MRLinePlot defaultBaseExample methodClass equals: MRLinePlot class
]

{ #category : 'tests' }
MRParameterTest >> testDefaultValue [

	| width |
	width := self parameterNamed: #width: of: MRBarPlot.
	self assert: (width isDefault: 0.8).
	self deny: (width isDefault: 0.5)
]

{ #category : 'tests' }
MRParameterTest >> testFileNameOfANamedMarkerIsItsName [

	self assert: ((self parameterNamed: #marker of: MRLinePlot) fileNameOf: MRMarker triangleUp) equals: 'triangleUp'
]

{ #category : 'tests' }
MRParameterTest >> testFileNameOfAValueWithoutLettersNamesItsCharacters [

	| parameter |
	parameter := self parameterNamed: #marker of: MRLinePlot.
	self assert: (parameter fileNameOf: '^') equals: 'char94'.
	self assert: (parameter fileNameOf: 'o') equals: 'o'
]

{ #category : 'tests' }
MRParameterTest >> testHelpIsTheCommentOfTheSetterByDefault [

	self
		assert: (self parameterNamed: #lineWidth: of: MRBarSeries) help
		equals: 'Set the width of the outline of my bars in points (1 by default).'
]

{ #category : 'tests' }
MRParameterTest >> testKeywordParameterSendsItsValue [

	| chart |
	chart := MRChart new.
	(self parameterNamed: #yScale: of: MRChart) applyValue: #log to: chart.
	self assert: (chart scaleOf: #y) equals: #log
]

{ #category : 'tests' }
MRParameterTest >> testLabelIsMadeFromTheName [

	self assert: (self parameterNamed: #edgeColor: of: MRBarSeries) label equals: 'Edge color'
]

{ #category : 'tests' }
MRParameterTest >> testLegendLocationParameterMovesTheLegend [

	| chart |
	chart := MRChart new.
	(self parameterNamed: #legendLocation: of: MRChart) applyValue: #lowerLeft to: chart.
	self assert: chart legendLocation equals: #lowerLeft
]

{ #category : 'tests' }
MRParameterTest >> testLineDescribesItsStyleAndMarkers [

	self
		assertCollection: (MRLinePlot parameters collect: [ :each | each name ])
		includesAll: #( #lineStyle #lineWidth: #color: #marker #markerSize: #markerFaceColor: #markerEdgeWidth: #alpha: )
]

{ #category : 'tests' }
MRParameterTest >> testLineHasBaseExamples [

	self
		assertCollection: (MRLinePlot baseExamples collect: [ :each | each selector ])
		includesAll: #( #baseSine #baseSineWithMarkers #baseThreeCurves )
]

{ #category : 'tests' }
MRParameterTest >> testMarkerParameterGivesTheMarker [

	| line |
	line := MRLinePlot xValues: #( 1 2 3 ) yValues: #( 4 5 6 ).
	(self parameterNamed: #marker of: MRLinePlot) applyValue: MRMarker square to: line.
	line compute.
	self assert: line markerPatches first marker identicalTo: MRMarker square
]

{ #category : 'tests' }
MRParameterTest >> testMarkerParameterNoneHidesTheMarkers [

	| line |
	line := (MRLinePlot xValues: #( 1 2 3 ) yValues: #( 4 5 6 ))
		        marker: MRMarker circle;
		        yourself.
	(self parameterNamed: #marker of: MRLinePlot) applyValue: #none to: line.
	line compute.
	self assertEmpty: line markerPatches
]

{ #category : 'tests' }
MRParameterTest >> testNumberShowsItsListedValues [

	self assert: (self parameterNamed: #width: of: MRBarPlot) shownValues equals: #( 0.4 0.8 1 )
]

{ #category : 'tests' }
MRParameterTest >> testOptionSendsItsMessage [

	| bars |
	bars := MRBarPlot basePenguinMasses.
	(self parameterNamed: #arrangement of: MRBarPlot) applyValue: #stacked to: bars.
	self assert: bars isStacked
]

{ #category : 'tests - base examples' }
MRParameterTest >> testPlotlyBaseExampleBuildsItsPlot [

	| configuration |
	configuration := MRChartConfiguration on: MRBarPlotPlotlyExamples class >> #basePlotlyGrouped.
	self assert: configuration newPlot series size equals: 2.
	self assert: (configuration code includesSubstring: 'SF Zoo')
]

{ #category : 'tests' }
MRParameterTest >> testStepIsOneByDefault [

	self assert: (self parameterNamed: #lineWidth: of: MRBarSeries) step equals: 1
]

{ #category : 'tests' }
MRParameterTest >> testTickLabelAngleParameterTurnsTheXTickLabels [

	| chart |
	chart := MRChart new.
	(self parameterNamed: #xTickLabelAngle: of: MRChart) applyValue: 45 to: chart.
	self assert: chart xTickLabelAngle equals: 45
]

{ #category : 'tests - errors' }
MRParameterTest >> testUnknownOptionRaisesError [

	self
		should: [ (self parameterNamed: #arrangement of: MRBarPlot) applyValue: #spiral to: MRBarPlot basePenguinMasses ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'arrangement has no option #spiral' ]
]
