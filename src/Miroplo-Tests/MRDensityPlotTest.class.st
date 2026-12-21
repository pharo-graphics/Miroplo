"
I test `MRDensityPlot`: its curves and areas, their styles, the legend and the interaction.
"
Class {
	#name : 'MRDensityPlotTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRDensityPlotTest >> areasOf: aPlot [

	^ aPlot patches select: [ :each | each isClosed ]
]

{ #category : 'tests' }
MRDensityPlotTest >> curvesOf: aPlot [

	^ aPlot patches reject: [ :each | each isClosed ]
]

{ #category : 'tests' }
MRDensityPlotTest >> newChart [

	^ MRChart new
		  extent: 400 @ 300;
		  yourself
]

{ #category : 'tests' }
MRDensityPlotTest >> newPlot [

	^ self newChart addPlotter: (MRDensityPlot of: #( 0 1 2 3 10 ))
]

{ #category : 'tests' }
MRDensityPlotTest >> testAddPlotterAddsADensityPlotToTheChart [

	| chart plot |
	chart := self newChart.
	plot := chart addPlotter: (MRDensityPlot of: #( 1 2 3 )).
	self assert: plot class equals: MRDensityPlot.
	self assert: chart plotters asArray equals: { plot }
]

{ #category : 'tests' }
MRDensityPlotTest >> testAlphaIsTheOneOfTheArea [

	| plot |
	plot := self newPlot.
	plot alpha: 0.7.
	self assert: (self areasOf: plot) first background paint color alpha closeTo: 0.7 precision: 0.01
]

{ #category : 'tests' }
MRDensityPlotTest >> testAnAreaAndACurvePerDataset [

	| plot |
	plot := self twoPlots.
	self assert: (self areasOf: plot) size equals: 2.
	self assert: (self curvesOf: plot) size equals: 2.
	self assert: ((self curvesOf: plot) collect: [ :each | each dataset ] as: Array) equals: #( 1 2 )
]

{ #category : 'tests' }
MRDensityPlotTest >> testAreaGoesDownToZero [

	| plot area |
	plot := self newPlot.
	area := (self areasOf: plot) first.
	self assert: area dataVertices first y equals: 0.
	self assert: area dataVertices last y equals: 0.
	self assert: area dataVertices size equals: 202
]

{ #category : 'tests' }
MRDensityPlotTest >> testAreaIsTransparentAndTheCurveOpaque [

	| plot |
	plot := self newPlot.
	self assert: (self areasOf: plot) first background paint color alpha closeTo: 0.3 precision: 0.01.
	self assert: (self curvesOf: plot) first border paint color alpha equals: 1
]

{ #category : 'tests' }
MRDensityPlotTest >> testBandwidthChangesTheEstimate [

	| plot |
	plot := self newPlot.
	plot bandwidth: 0.5.
	self assert: plot estimates first factor equals: 0.5
]

{ #category : 'tests - instances' }
MRDensityPlotTest >> testBandwidthInstancesAreLabeledWithTheirBandwidth [

	self
		assert: ({
			 MRDensityPlot instanceNarrowBandwidth.
			 MRDensityPlot instanceScottBandwidth.
			 MRDensityPlot instanceWideBandwidth } collect: [ :each | each legendEntries first key ])
		equals: #( '0.1' '#scott' '1' )
]

{ #category : 'tests' }
MRDensityPlotTest >> testColorPerDataset [

	| plot colors |
	colors := {
		          (MRQualitativePalette set1 colorAt: 3).
		          (MRQualitativePalette set1 colorAt: 4) }.
	plot := self twoPlots.
	plot color: colors.
	self assert: ((self curvesOf: plot) collect: [ :each | each border paint color ] as: Array) equals: colors
]

{ #category : 'tests' }
MRDensityPlotTest >> testCurveGoesThreeBandwidthsBeyondTheValues [

	| plot bandwidth vertices |
	plot := self newPlot.
	bandwidth := plot estimates first bandwidth.
	vertices := (self curvesOf: plot) first dataVertices.
	self assert: vertices first x closeTo: 0 - (3 * bandwidth) precision: 1.0e-9.
	self assert: vertices last x closeTo: 10 + (3 * bandwidth) precision: 1.0e-9
]

{ #category : 'tests' }
MRDensityPlotTest >> testCurveHasTwoHundredPointsByDefault [

	self assert: (self curvesOf: self newPlot) first dataVertices size equals: 200
]

{ #category : 'tests' }
MRDensityPlotTest >> testCurveIsTheKernelDensity [

	| plot density |
	plot := self newPlot.
	density := MRKernelDensity of: #( 0 1 2 3 10 ) bandwidth: #scott.
	(self curvesOf: plot) first dataVertices do: [ :each |
		self assert: each y closeTo: (density densityAt: each x) precision: 1.0e-9 ]
]

{ #category : 'tests' }
MRDensityPlotTest >> testCurvesAreDrawnAboveTheAreas [

	self assert: (self twoPlots patches collect: [ :each | each isClosed ] as: Array) equals: #( true true false false )
]

{ #category : 'tests' }
MRDensityPlotTest >> testCutZeroStopsAtTheValues [

	| plot vertices |
	plot := self newPlot.
	plot cut: 0.
	vertices := (self curvesOf: plot) first dataVertices.
	self assert: vertices first x equals: 0.
	self assert: vertices last x equals: 10
]

{ #category : 'tests' }
MRDensityPlotTest >> testDatasetsTakeTheColorsOfThePalette [

	| plot |
	plot := self twoPlots.
	self assert: ((self curvesOf: plot) collect: [ :each | each border paint color ] as: Array) equals: {
		(MRPalette default colorAt: 1).
		(MRPalette default colorAt: 2) }
]

{ #category : 'tests - errors' }
MRDensityPlotTest >> testEqualValuesRaiseError [

	self
		should: [ self newChart addPlotter: (MRDensityPlot of: #( 2 2 )) ]
		raise: Error
		whoseDescriptionIncludes: 'two different values'
		description: 'equal values have no deviation'
]

{ #category : 'tests' }
MRDensityPlotTest >> testFillFalseDrawsTheCurvesOnly [

	| plot |
	plot := self twoPlots.
	plot fill: false.
	self assert: (self areasOf: plot) isEmpty.
	self assert: (self curvesOf: plot) size equals: 2
]

{ #category : 'tests' }
MRDensityPlotTest >> testHorizontalSwapsTheAxes [

	| plot vertical |
	plot := self newPlot.
	vertical := (self curvesOf: plot) first dataVertices.
	plot orientation: #horizontal.
	self assert: (self curvesOf: plot) first dataVertices equals: (vertical collect: [ :each | each y @ each x ])
]

{ #category : 'tests - instances' }
MRDensityPlotTest >> testInstanceThreeSamplesHasThreeLabeledCurves [

	| plot |
	plot := MRDensityPlot instanceThreeSamples.
	self assert: plot estimates size equals: 3.
	self assert: (plot legendEntries collect: [ :each | each key ] as: Array) equals: #( 'first' 'second' 'third' )
]

{ #category : 'tests - instances' }
MRDensityPlotTest >> testInstanceWideBandwidthIsWiderThanTheNarrowOne [

	self assert:
		MRDensityPlot instanceWideBandwidth estimates first bandwidth > MRDensityPlot instanceNarrowBandwidth estimates first bandwidth
]

{ #category : 'tests' }
MRDensityPlotTest >> testLegendHasTheLabelOfEachDataset [

	| plot |
	plot := self twoPlots.
	plot label: #( 'a' 'b' ).
	self assert: (plot legendEntries collect: [ :each | each key ] as: Array) equals: #( 'a' 'b' )
]

{ #category : 'tests' }
MRDensityPlotTest >> testLimitsStickToZero [

	self assert: self newPlot chart yLimits first equals: 0
]

{ #category : 'tests' }
MRDensityPlotTest >> testLineWidthAndStyle [

	| plot border |
	plot := self newPlot.
	plot
		lineWidth: 3;
		lineStyle: '--'.
	border := (self curvesOf: plot) first border.
	self assert: border width equals: 3 * MRPlotter pixelsPerPoint.
	self deny: border style dashArray isEmpty
]

{ #category : 'tests' }
MRDensityPlotTest >> testMoreDatasetsThanColors [

	| plot |
	plot := self newChart addPlotter: (MRDensityPlot of: ((1 to: 12) collect: [ :each |
	  {
		  each.
		  (each + 1) } ])).
	self assert: (self curvesOf: plot) last border paint color equals: (MRPalette default colorAt: 12)
]

{ #category : 'tests' }
MRDensityPlotTest >> testNoLegendWithoutLabel [

	self assert: self twoPlots legendEntries isEmpty
]

{ #category : 'tests' }
MRDensityPlotTest >> testOneLabelIsTheOneOfTheFirstDataset [

	| plot |
	plot := self twoPlots.
	plot label: 'a'.
	self assert: (plot legendEntries collect: [ :each | each key ] as: Array) equals: #( 'a' )
]

{ #category : 'tests' }
MRDensityPlotTest >> testPoints [

	| plot |
	plot := self newPlot.
	plot points: 50.
	self assert: (self curvesOf: plot) first dataVertices size equals: 50
]

{ #category : 'tests - errors' }
MRDensityPlotTest >> testUnknownLineStyleRaisesError [

	| plot |
	plot := self newPlot.
	self
		should: [ plot lineStyle: 'wavy' ]
		raise: Error
		whoseDescriptionIncludes: 'Unknown line style'
		description: 'the line style is unknown'
]

{ #category : 'tests - errors' }
MRDensityPlotTest >> testUnknownOrientationRaisesError [

	| plot |
	plot := self newPlot.
	self
		should: [ plot orientation: #diagonal ]
		raise: Error
		whoseDescriptionIncludes: 'Unknown orientation'
		description: 'the orientation is unknown'
]

{ #category : 'tests' }
MRDensityPlotTest >> testWhenPatchDoReceivesTheClickedArea [

	| plot chart clicked |
	clicked := nil.
	plot := self newPlot.
	plot whenPatch: BlClickEvent do: [ :event :patch | clicked := patch ].
	chart := plot chart.
	chart inNewHeadlessSpaceDo: [ :space |
		space settle.
		chart eventSimulator clickAt: chart plotBounds origin + (chart dataTransform pointFor: 2 @ 0.02) ].
	self assert: clicked identicalTo: (self areasOf: plot) first
]

{ #category : 'tests' }
MRDensityPlotTest >> twoPlots [

	^ self newChart addPlotter: (MRDensityPlot of: #( #( 0 1 2 ) #( 5 6 9 ) ))
]
