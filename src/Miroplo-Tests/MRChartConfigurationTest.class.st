"
I test `MRChartConfiguration` on the base examples of `MRBarPlot` and `MRChart`: the changes sent to a fresh chart, and the code, also evaluated to check that it builds the same chart.
"
Class {
	#name : 'MRChartConfigurationTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests-Description',
	#package : 'Miroplo-Tests',
	#tag : 'Description'
}

{ #category : 'helpers' }
MRChartConfigurationTest >> configuration [

	^ MRChartConfiguration on: MRBarPlot class >> #basePenguinMasses
]

{ #category : 'helpers' }
MRChartConfigurationTest >> fruitTable [

	^ #( #( 'Fruit' 'Supply' 'Demand' ) #( 'apple' 40 30 ) #( 'cherry' 30 35 ) )
]

{ #category : 'helpers' }
MRChartConfigurationTest >> parameterNamed: aSymbol of: aClass [

	^ aClass parameters detect: [ :each | each name = aSymbol ]
]

{ #category : 'helpers' }
MRChartConfigurationTest >> shadedDumbbell [

	^ MRChartConfiguration on: MRDumbbellPlot class >> #baseShadedEducationLevels
]

{ #category : 'tests' }
MRChartConfigurationTest >> testALaterChangeReplacesAnEarlierOne [

	| configuration width |
	configuration := self configuration.
	width := self parameterNamed: #width: of: MRBarPlot.
	configuration
		at: #plot set: width to: 0.5;
		at: #plot set: width to: 0.3.
	self assert: configuration changes size equals: 1.
	self assert: configuration changes first settingValue equals: 0.3
]

{ #category : 'tests - table' }
MRChartConfigurationTest >> testATableConfigurationAppliesItsChanges [

	| configuration |
	configuration := MRChartConfiguration table: self fruitTable.
	configuration at: #plot set: (self parameterNamed: #arrangement of: MRBarPlot) to: #stacked.
	self assert: configuration newChart plotters first isStacked
]

{ #category : 'tests - table' }
MRChartConfigurationTest >> testATableConfigurationBuildsAChartOfItsTable [

	| plot |
	plot := (MRChartConfiguration table: self fruitTable) newChart plotters first.
	self assert: plot categories equals: #( 'apple' 'cherry' ).
	self assert: (plot series collect: [ :each | each label ] as: Array) equals: #( 'Supply' 'Demand' )
]

{ #category : 'tests - table' }
MRChartConfigurationTest >> testATableConfigurationIsTableBased [

	self assert: (MRChartConfiguration table: self fruitTable) isTableBased.
	self deny: self configuration isTableBased
]

{ #category : 'tests - table' }
MRChartConfigurationTest >> testBackToTheBaseExampleKeepsTheChanges [

	| configuration example plot |
	configuration := self configuration.
	example := configuration baseExample.
	configuration table: self fruitTable.
	configuration at: #plot set: (self parameterNamed: #arrangement of: MRBarPlot) to: #stacked.
	configuration baseExample: example.
	plot := configuration newChart plotters first.
	self deny: configuration isTableBased.
	self assert: plot isStacked.
	self assert: plot categories equals: configuration newBase categories
]

{ #category : 'tests' }
MRChartConfigurationTest >> testBackToTheDefaultDropsTheChange [

	| configuration arrangement |
	configuration := self configuration.
	arrangement := self parameterNamed: #arrangement of: MRBarPlot.
	configuration
		at: #plot set: arrangement to: #stacked;
		at: #plot set: arrangement to: #grouped.
	self assertEmpty: configuration changes
]

{ #category : 'tests - base values' }
MRChartConfigurationTest >> testBackToTheValueOfTheBaseExampleDropsTheChange [

	| configuration bands |
	configuration := self shadedDumbbell.
	bands := self parameterNamed: #bandsShown of: MRDumbbellPlot.
	configuration
		at: #plot set: bands to: false;
		at: #plot set: bands to: true.
	self assertEmpty: configuration changes
]

{ #category : 'tests - base' }
MRChartConfigurationTest >> testBaseIsBuiltOnceForTheParameters [

	| configuration |
	configuration := self configuration.
	self assert: (configuration baseTargetAt: #plot) identicalTo: (configuration baseTargetAt: #plot)
]

{ #category : 'tests - base' }
MRChartConfigurationTest >> testBaseValuesIgnoreTheChanges [

	| configuration parameter |
	configuration := self configuration.
	parameter := self parameterNamed: #arrangement of: MRBarPlot.
	configuration at: #plot set: parameter to: #stacked.
	configuration newChart.
	self deny: (configuration baseTargetAt: #plot) isStacked
]

{ #category : 'tests - table' }
MRChartConfigurationTest >> testChangingTheTableKeepsTheChanges [

	| configuration plot |
	configuration := self configuration.
	configuration at: #plot set: (self parameterNamed: #arrangement of: MRBarPlot) to: #stacked.
	configuration table: self fruitTable.
	plot := configuration newChart plotters first.
	self assert: plot isStacked.
	self assert: plot categories equals: #( 'apple' 'cherry' )
]

{ #category : 'tests' }
MRChartConfigurationTest >> testChartChangeIsSentToTheChart [

	| configuration |
	configuration := self configuration.
	configuration at: #chart set: (self parameterNamed: #yScale: of: MRChart) to: #log.
	self assert: (configuration newChart scaleOf: #y) equals: #log
]

{ #category : 'tests - code' }
MRChartConfigurationTest >> testCodeBuildsTheSameChart [

	| configuration expected built |
	configuration := self configuration.
	configuration
		at: #plot set: (self parameterNamed: #arrangement of: MRBarPlot) to: #stacked;
		at: #plot set: (self parameterNamed: #orientation of: MRBarPlot) to: #horizontal;
		at: 1 set: (self parameterNamed: #lineWidth: of: MRBarSeries) to: 3.
	expected := configuration newChart plotters first patches collect: [ :each | each dataBounds ].
	built := (self class compiler evaluate: configuration code) plotters first patches collect: [ :each | each dataBounds ].
	self assert: built equals: expected
]

{ #category : 'tests - code' }
MRChartConfigurationTest >> testCodeEndsWithTheChangesOfEachLevel [

	| configuration code |
	configuration := self configuration.
	configuration
		at: #plot set: (self parameterNamed: #arrangement of: MRBarPlot) to: #stacked;
		at: #plot set: (self parameterNamed: #width: of: MRBarPlot) to: 0.5;
		at: 2 set: (self parameterNamed: #color: of: MRBarSeries) to: Color orange;
		at: #chart set: (self parameterNamed: #grid: of: MRChart) to: true.
	code := configuration code lines.
	self
		assert: (code copyFrom: 6 to: code size) asArray
		equals: #( 'plot := bars.' 'plot' '	beStacked;' '	width: 0.5.' '(plot series at: 2) color: Color orange.'
			   'chart := MRChart new.' 'chart addPlotter: plot.' 'chart grid: true.' 'chart' )
]

{ #category : 'tests' }
MRChartConfigurationTest >> testCodeKeepsTheCommentsOfTheBaseExampleOnTheirOwnLines [

	| lines |
	lines := (MRChartConfiguration on: MRHistogramPlotPlotlyExamples class >> #basePlotlyStyled) code lines collect: [ :each |
		         each trimBoth ].
	self assert: (lines includes: '"histnorm=''percent'': each dataset sums to 100."').
	self assert: (lines includes: 'normalizedAsPercents;')
]

{ #category : 'tests - code' }
MRChartConfigurationTest >> testCodeOfAChartBaseExampleChangesTheChart [

	| configuration |
	configuration := MRChartConfiguration on: MRChart class >> #basePenguinMasses.
	configuration at: #chart set: (self parameterNamed: #grid: of: MRChart) to: true.
	self
		assert: configuration code lines asArray
		equals: #( '| chart |' 'chart := MRChart new.' 'chart addPlotter: MRBarPlot basePenguinMasses.'
			   'chart grid: true.' 'chart' )
]

{ #category : 'tests - table' }
MRChartConfigurationTest >> testCodeOfATableConfigurationBuildsTheSameChart [

	| configuration chart |
	configuration := MRChartConfiguration table: self fruitTable.
	configuration at: #plot set: (self parameterNamed: #arrangement of: MRBarPlot) to: #stacked.
	chart := self class compiler evaluate: configuration code.
	self assert: chart plotters first isStacked.
	self assert: chart plotters first categories equals: #( 'apple' 'cherry' )
]

{ #category : 'tests - table' }
MRChartConfigurationTest >> testCodeOfATableConfigurationStartsWithTheTable [

	| configuration |
	configuration := MRChartConfiguration table: self fruitTable.
	self assert: configuration code lines asArray equals: {
		'| plot chart |'.
		('plot := MRBarPlot table: {1}.' format: { self fruitTable storeString }).
		'chart := MRChart new.'.
		'chart addPlotter: plot.'.
		'chart' }
]

{ #category : 'tests' }
MRChartConfigurationTest >> testCodeOfEveryBaseExampleRuns [
	"Regression: a base example sending another one to self gave code whose self is nil in the studio. Running every base example takes longer than the default limit."

	self timeLimit: 2 minutes.
	MRPlotter withAllSubclasses , { MRChart } do: [ :each |
		each baseExamples do: [ :method |
			self assert: ((Smalltalk compiler evaluate: (MRChartConfiguration on: method) code) isKindOf: MRChart) ] ]
]

{ #category : 'tests - code' }
MRChartConfigurationTest >> testCodeWithoutChangesIsTheBaseExample [

	self
		assert: self configuration code lines asArray
		equals: #( '| bars plot chart |' 'bars := MRBarPlot categories: #( ''Adelie'' ''Chinstrap'' ''Gentoo'' ).'
			   'bars' '	addSeries: ''Below'' heightValues: #( 70 31 58 );' '	addSeries: ''Above'' heightValues: #( 82 37 66 ).'
			   'plot := bars.' 'chart := MRChart new.' 'chart addPlotter: plot.' 'chart' )
]

{ #category : 'tests' }
MRChartConfigurationTest >> testEveryBaseExampleRuns [

	MRPlotter withAllSubclasses , { MRChart } do: [ :each |
		each baseExamples do: [ :method | self assert: ((MRChartConfiguration on: method) newChart isKindOf: MRChart) ] ]
]

{ #category : 'tests - histogram' }
MRChartConfigurationTest >> testHistogramCodeDrawsTheChosenArrangementAndShape [

	| configuration plot |
	configuration := MRChartConfiguration on: MRHistogramPlot class >> #baseShiftedDistributions.
	configuration at: #plot set: (self parameterNamed: #shape of: MRHistogramPlot) to: #outlines.
	configuration at: #plot set: (self parameterNamed: #arrangement of: MRHistogramPlot) to: #stacked.
	plot := (self class compiler evaluate: configuration code) plotters first.
	self assert: plot shape equals: #outlines.
	self assert: plot arrangement equals: #stacked
]

{ #category : 'tests' }
MRChartConfigurationTest >> testPlotChangeIsSentToAFreshPlot [

	| configuration |
	configuration := self configuration.
	configuration at: #plot set: (self parameterNamed: #arrangement of: MRBarPlot) to: #stacked.
	self assert: configuration newChart plotters first isStacked.
	self deny: configuration newChart plotters first identicalTo: configuration newChart plotters first
]

{ #category : 'tests' }
MRChartConfigurationTest >> testResetDropsAllChanges [

	| configuration |
	configuration := self configuration.
	configuration at: #plot set: (self parameterNamed: #width: of: MRBarPlot) to: 0.5.
	configuration reset.
	self assertEmpty: configuration changes
]

{ #category : 'tests' }
MRChartConfigurationTest >> testSeriesChangeIsSentToItsSeries [

	| configuration plot |
	configuration := self configuration.
	configuration at: 2 set: (self parameterNamed: #color: of: MRBarSeries) to: Color orange.
	plot := configuration newChart plotters first.
	self assert: (plot patches detect: [ :each | each dataset = 2 ]) background paint color equals: Color orange.
	self deny: (plot patches detect: [ :each | each dataset = 1 ]) background paint color equals: Color orange
]

{ #category : 'tests - base' }
MRChartConfigurationTest >> testTableReplacesTheBaseOfTheParameters [

	| configuration |
	configuration := self configuration.
	configuration baseTargetAt: #plot.
	configuration table: self fruitTable.
	self assert: (configuration baseTargetAt: #plot) categories equals: configuration newBase categories
]

{ #category : 'tests - base values' }
MRChartConfigurationTest >> testUnsettingWhatTheBaseExampleSetsIsAChange [

	| configuration |
	configuration := self shadedDumbbell.
	configuration at: #plot set: (self parameterNamed: #bandsShown of: MRDumbbellPlot) to: false.
	self assert: configuration changes size equals: 1.
	self deny: configuration newChart plotters first bandsShown.
	self assert: (configuration code includesSubstring: 'hideBands')
]

{ #category : 'tests - base values' }
MRChartConfigurationTest >> testValueIsTheDefaultWhenThePlotDoesNotAnswerIt [

	self assert: (self shadedDumbbell valueAt: #plot of: (self parameterNamed: #segmentWidth: of: MRDumbbellPlot)) equals: 6
]

{ #category : 'tests - base values' }
MRChartConfigurationTest >> testValueIsTheOneOfTheBaseExampleWhenThePlotAnswersIt [

	self assert: (self shadedDumbbell valueAt: #plot of: (self parameterNamed: #bandsShown of: MRDumbbellPlot))
]

{ #category : 'tests' }
MRChartConfigurationTest >> testWithoutChangesTheChartShowsTheBasePlot [

	| chart |
	chart := self configuration newChart.
	self assert: chart plotters size equals: 1.
	self deny: chart plotters first isStacked
]
