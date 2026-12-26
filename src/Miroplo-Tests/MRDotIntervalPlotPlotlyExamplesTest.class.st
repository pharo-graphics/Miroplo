"
I test the dot plots of `MRDotIntervalPlotPlotlyExamples`: each test checks what makes its Plotly section, on the chart the example draws.
"
Class {
	#name : 'MRDotIntervalPlotPlotlyExamplesTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRDotIntervalPlotPlotlyExamplesTest >> testBasicDotPlotGivesEachMedalItsColorAndMarker [

	| plot |
	plot := MRDotIntervalPlotPlotlyExamples basePlotlyBasicDotPlot plotters first.
	self assert: plot categories asArray equals: #( 'South Korea' 'China' 'Canada' ).
	self assert: (plot series collect: [ :each | each label ] as: Array) equals: #( 'gold' 'silver' 'bronze' ).
	self assert: (plot series collect: [ :each | each values ] as: Array) equals: #( #( 24 10 9 ) #( 13 15 12 ) #( 11 8 12 ) ).
	self assert: (plot series collect: [ :each | each marker ] as: Array) equals: {
		MRMarker circle.
		MRMarker diamond.
		MRMarker square }.
	plot series do: [ :each | self deny: each hasIntervals ]
]

{ #category : 'tests' }
MRDotIntervalPlotPlotlyExamplesTest >> testGenderEarningsPutsBothSalariesOnTheLineOfTheirSchool [

	| chart plot |
	chart := MRDotIntervalPlotPlotlyExamples basePlotlyGenderEarnings.
	plot := chart plotters first.
	self assert: plot categories size equals: 16.
	self assert: plot categories last equals: 'Harvard'.
	self assert: (plot series collect: [ :each | each label ] as: Array) equals: #( 'Men' 'Women' ).
	self assert: (plot series first valueAt: 16) equals: 165.
	self assert: (plot series last valueAt: 16) equals: 112.
	self assert: plot width equals: 0.
	self assert: chart title equals: 'Gender Earnings Disparity'.
	self assert: chart xLabel equals: 'Annual Salary (in thousands)'
]

{ #category : 'tests' }
MRDotIntervalPlotPlotlyExamplesTest >> testGenderEarningsWithGraphObjectsColorsWomenCrimsonAndMenGold [

	| chart plot |
	chart := MRDotIntervalPlotPlotlyExamples basePlotlyGenderEarningsGraphObjects.
	plot := chart plotters first.
	self assert: (plot series collect: [ :each | each label ] as: Array) equals: #( 'Women' 'Men' ).
	self assert: (plot series collect: [ :each | each color ] as: Array) equals: {
		(Color
			 r: 220
			 g: 20
			 b: 60
			 range: 255).
		(Color
			 r: 255
			 g: 215
			 b: 0
			 range: 255) }.
	self assert: chart yLabel equals: 'School'
]

{ #category : 'tests' }
MRDotIntervalPlotPlotlyExamplesTest >> testStyledCategoricalDotPlotOutlinesItsDots [

	| chart plot |
	chart := MRDotIntervalPlotPlotlyExamples basePlotlyStyledCategoricalDotPlot.
	plot := chart plotters first.
	self assert: plot categories size equals: 10.
	self assert: (plot series last valueAt: 9) equals: 91.1.
	self assert: (plot series collect: [ :each | each markerEdgeColor ] as: Array) equals: {
		(Color
			 r: 156
			 g: 165
			 b: 196
			 range: 255).
		(Color
			 r: 217
			 g: 217
			 b: 217
			 range: 255) }.
	self assertCollection: (plot series collect: [ :each | each markerEdgeWidth ]) hasSameElements: #( 1 ).
	self
		assert: ((chart ticks select: [ :each | each axis = #x ]) collect: [ :each | each location ] as: Array)
		equals: #( 40 50 60 70 80 90 )
]
