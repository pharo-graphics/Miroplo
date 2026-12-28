"
I test `MRRegressionPlot`: its patches (points, band, curve), its options, the critical value of the band, and the curve extended to the x limits by `MRFittedCurvePatch`.
"
Class {
	#name : 'MRRegressionPlotTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRRegressionPlotTest >> plot [

	^ MRRegressionPlot xValues: #( 1 2 3 4 5 ) yValues: #( 2 4 5 4 5 )
]

{ #category : 'tests' }
MRRegressionPlotTest >> testBandHalfWidthIsTheCriticalValueTimesTheStandardError [

	| plot band |
	plot := self plot.
	band := plot patches at: 6.
	self assert: band dataVertices first y - 2.8 closeTo: plot criticalValue * (plot fit standardErrorAt: 1)
]

{ #category : 'tests' }
MRRegressionPlotTest >> testBandSurroundsTheCurve [

	| plot band middle |
	plot := self plot.
	band := plot patches at: 6.
	middle := band dataVertices size // 2.
	self assert: (band dataVertices first: middle) first y > 2.8.
	self assert: (band dataVertices last: middle) last y < 2.8
]

{ #category : 'tests' }
MRRegressionPlotTest >> testColorPaintsPointsAndCurve [

	| patches |
	patches := self plot
		           color: Color red;
		           patches.
	self assert: patches first background paint color equals: Color red.
	self assert: patches last border paint color equals: Color red
]

{ #category : 'tests' }
MRRegressionPlotTest >> testCriticalValueIsTheTQuantile [
	"The 0.975 quantile of the t distribution with 3 degrees of freedom is 3.18; the expansion gives it within 0.15."

	self assert: (self plot criticalValue - 3.182) abs < 0.15
]

{ #category : 'tests' }
MRRegressionPlotTest >> testCriticalValueTendsToTheNormalQuantile [

	| plot |
	plot := MRRegressionPlot xValues: (1 to: 1000) yValues: ((1 to: 1000) collect: [ :each | each \\ 7 ]).
	self assert: plot criticalValue closeTo: 1.96 precision: 0.01
]

{ #category : 'tests' }
MRRegressionPlotTest >> testCurveFollowsTheFit [

	| curve |
	curve := self plot patches last.
	self assert: curve dataVertices first x closeTo: 1.
	self assert: curve dataVertices first y closeTo: 2.8.
	self assert: curve dataVertices last x closeTo: 5.
	self assert: curve dataVertices last y closeTo: 5.2
]

{ #category : 'tests' }
MRRegressionPlotTest >> testExtendToLimitsDrawsOverTheXLimits [

	| plot chart curve |
	plot := self plot
		        extendToLimits;
		        hideBand;
		        yourself.
	chart := MRChart new.
	chart extent: 400 @ 300.
	chart addPlotter: plot.
	chart xLimits: #( 0 10 ).
	chart asForm.
	curve := plot patches last.
	self assert: (curve isKindOf: MRFittedCurvePatch).
	self assert: curve pixelBounds left closeTo: 0 precision: 1.
	self assert: curve pixelBounds right closeTo: chart plotArea width precision: 1
]

{ #category : 'tests' }
MRRegressionPlotTest >> testExtendToLimitsKeepsTheDataRangeForAutoscaling [

	| curve |
	curve := (self plot
		          extendToLimits;
		          patches) last.
	self assert: curve dataBounds left closeTo: 1.
	self assert: curve dataBounds right closeTo: 5
]

{ #category : 'tests' }
MRRegressionPlotTest >> testHideBand [

	self
		assert: (self plot
			 hideBand;
			 patches) size
		equals: 6
]

{ #category : 'tests' }
MRRegressionPlotTest >> testHidePoints [

	| patches |
	patches := self plot
		           hidePoints;
		           patches.
	self assert: patches size equals: 2.
	self deny: patches last isClosed
]

{ #category : 'tests' }
MRRegressionPlotTest >> testLabelMakesALegendEntry [

	self
		assert: (self plot
			 label: 'fit';
			 legendEntries) first key
		equals: 'fit'.
	self assertEmpty: self plot legendEntries
]

{ #category : 'tests' }
MRRegressionPlotTest >> testNormalQuantile [

	self assert: (MRRegressionPlot normalQuantile: 0.975) closeTo: 1.96 precision: 0.001.
	self assert: (MRRegressionPlot normalQuantile: 0.5) closeTo: 0 precision: 0.001.
	self assert: (MRRegressionPlot normalQuantile: 0.025) closeTo: -1.96 precision: 0.001
]

{ #category : 'tests' }
MRRegressionPlotTest >> testOrderTwoFitsAParabola [

	| plot |
	plot := (MRRegressionPlot xValues: #( 0 1 2 3 ) yValues: #( 1 2 5 10 ))
		        order: 2;
		        yourself.
	self assert: plot fit degree equals: 2.
	self assert: (plot fit valueAt: 4) closeTo: 17
]

{ #category : 'tests' }
MRRegressionPlotTest >> testPatchesArePointsThenBandThenCurve [

	| patches |
	patches := self plot patches.
	self assert: patches size equals: 7.
	(patches first: 5) do: [ :each | self assert: (each isKindOf: MRMarkerPatch) ].
	self assert: (patches at: 6) isClosed.
	self deny: (patches at: 7) isClosed
]

{ #category : 'tests' }
MRRegressionPlotTest >> testTooFewPointsDrawsOnlyThePoints [

	| plot |
	plot := MRRegressionPlot xValues: #( 1 2 ) yValues: #( 1 2 ).
	self deny: plot hasFit.
	self assert: plot patches size equals: 2
]
