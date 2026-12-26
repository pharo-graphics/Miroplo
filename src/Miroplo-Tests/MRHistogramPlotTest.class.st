"
I test `MRHistogramPlot`: the values of the bins (density, stacking, cumulative sums), the geometry of bars and steps, and the style of the patches.
"
Class {
	#name : 'MRHistogramPlotTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'private' }
MRHistogramPlotTest >> stackedBarsWithBottom: aNumberOrCollection [
	"Answer the bounds of the bars of two stacked datasets: three values, then one, in a single bin."

	| histogram |
	histogram := MRHistogramPlot new
		             xValues: #( #( 0.5 0.5 0.5 ) #( 0.5 ) );
		             binEdges: #( 0 1 );
		             beStacked;
		             bottom: aNumberOrCollection;
		             yourself.
	^ histogram patches collect: [ :each | each first dataBounds ] as: Array
]

{ #category : 'tests - arrangement and shape' }
MRHistogramPlotTest >> testANewHistogramDrawsGroupedBars [

	| histogram |
	histogram := MRHistogramPlot new.
	self assert: histogram arrangement equals: #grouped.
	self assert: histogram shape equals: #bars
]

{ #category : 'tests - bars' }
MRHistogramPlotTest >> testANewHistogramFillsItsBins [

	self assert: MRHistogramPlot new width equals: 1
]

{ #category : 'tests - bars' }
MRHistogramPlotTest >> testANewHistogramHasNoBarGap [

	self assert: MRHistogramPlot new barGap equals: 0
]

{ #category : 'tests - weights' }
MRHistogramPlotTest >> testANewHistogramHasNoWeights [

	self deny: MRHistogramPlot new weights isWeighted
]

{ #category : 'tests - bins' }
MRHistogramPlotTest >> testANewHistogramHasTenEqualBins [

	self assert: (MRHistogramPlot xValues: #( 0 10 )) binEdges size - 1 equals: 10
]

{ #category : 'tests - normalization' }
MRHistogramPlotTest >> testANewHistogramShowsCounts [

	| histogram |
	histogram := MRHistogramPlot new
		             xValues: #( 1 2 2 3 );
		             binEdges: #( 0 2 4 );
		             yourself.
	self assert: histogram normalization equals: #counts.
	self assert: histogram counts equals: #( 1 3 )
]

{ #category : 'tests - bars' }
MRHistogramPlotTest >> testAlignLeftCentersBarsOnLeftEdges [

	| bar |
	bar := (MRHistogramPlot new
		        xValues: #( 1 );
		        binEdges: #( 0 2 );
		        align: #left;
		        yourself) patches first.
	self assert: bar dataBounds equals: (-1 @ 0 corner: 1 @ 1)
]

{ #category : 'tests - styles' }
MRHistogramPlotTest >> testAlphaIsTheOpacity [

	self assert: ((MRHistogramPlot new
		  xValues: #( 1 );
		  alpha: 0.75;
		  yourself) patches first opacity closeTo: 0.75)
]

{ #category : 'tests - arrangement and shape' }
MRHistogramPlotTest >> testAreasAreOneClosedShapePerDataset [

	| patches |
	patches := (MRHistogramPlot new
		            xValues: #( #( 1 3 ) #( 1 ) );
		            binEdges: #( 0 2 4 );
		            displayedAsAreas;
		            yourself) patches.
	self assert: patches size equals: 2.
	patches do: [ :each | self assert: each first isClosed ]
]

{ #category : 'tests - bars' }
MRHistogramPlotTest >> testBarFillsItsBin [

	| bar |
	bar := (MRHistogramPlot new
		        xValues: #( 1 3 3 );
		        binEdges: #( 0 2 4 );
		        yourself) patches second.
	self assert: bar dataBounds equals: (2 @ 0 corner: 4 @ 2).
	self assert: bar bin equals: 2.
	self assert: bar amount equals: 2
]

{ #category : 'tests - bars' }
MRHistogramPlotTest >> testBarGapNarrowsEachBarInItsSlot [

	| bar |
	bar := (MRHistogramPlot new
		        xValues: #( 1 );
		        binEdges: #( 0 10 );
		        barGap: 0.2;
		        yourself) patches first.
	self assert: bar dataBounds left closeTo: 1.
	self assert: bar dataBounds right closeTo: 9
]

{ #category : 'tests - errors' }
MRHistogramPlotTest >> testBarGapOfOneRaisesError [

	self
		should: [ MRHistogramPlot new barGap: 1 ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'The bar gap is a fraction of a slot, from 0 to less than 1' ]
]

{ #category : 'tests - bars' }
MRHistogramPlotTest >> testBarGapSeparatesStackedBars [

	| patches |
	patches := (MRHistogramPlot new
		            xValues: #( #( 1 ) #( 1 ) );
		            binEdges: #( 0 10 );
		            beStacked;
		            barGap: 0.2;
		            yourself) patches.
	self assert: patches second first dataBounds left closeTo: 1.
	self assert: patches second first dataBounds right closeTo: 9
]

{ #category : 'tests - bars' }
MRHistogramPlotTest >> testBarGapSeparatesTheBarsOfAGroup [
	"Two datasets side by side in 0.8 of the bin: a slot of 4 each, from 1. A gap of 0.5 leaves 1 on each side of the bar in its slot."

	| bar |
	bar := (MRHistogramPlot new
		        xValues: #( #( 1 ) #( 1 ) );
		        binEdges: #( 0 10 );
		        width: 0.8;
		        barGap: 0.5;
		        yourself) patches first first.
	self assert: bar dataBounds left closeTo: 2.
	self assert: bar dataBounds right closeTo: 4
]

{ #category : 'tests - styles' }
MRHistogramPlotTest >> testBarsHaveNoBorderByDefault [

	self assert: (MRHistogramPlot new
		 xValues: #( 1 );
		 yourself) patches first border isTransparent
]

{ #category : 'tests - styles' }
MRHistogramPlotTest >> testBarsUseTheFirstCycleColor [

	self
		assert: (MRHistogramPlot new
			 xValues: #( 1 );
			 yourself) patches first background paint color
		equals: (MRPalette default colorAt: 1)
]

{ #category : 'tests - arrangement and shape' }
MRHistogramPlotTest >> testBeGroupedAfterBeStackedPutsTheBarsSideBySide [

	| histogram |
	histogram := MRHistogramPlot new
		             xValues: #( #( 1 ) #( 1 ) );
		             binEdges: #( 0 5 10 );
		             beStacked;
		             beGrouped;
		             yourself.
	self assert: histogram patches second first dataBounds left closeTo: 2.5
]

{ #category : 'tests - bars' }
MRHistogramPlotTest >> testBeHorizontalSwapsTheAxes [

	| bar |
	bar := (MRHistogramPlot new
		        xValues: #( 1 3 3 );
		        binEdges: #( 0 2 4 );
		        beHorizontal;
		        yourself) patches second.
	self assert: bar dataBounds equals: (0 @ 2 corner: 2 @ 4)
]

{ #category : 'tests - arrangement and shape' }
MRHistogramPlotTest >> testBeStackedPutsTheBarsOnThePreviousOnes [

	self
		assert: (MRHistogramPlot new
			 xValues: #( #( 0 1 ) #( 9 10 ) );
			 binNumber: 2;
			 beStacked;
			 yourself) counts
		equals: #( #( 2 0 ) #( 2 2 ) )
]

{ #category : 'tests - bars' }
MRHistogramPlotTest >> testBeVerticalAfterBeHorizontalStandsTheBarsUp [

	| bar |
	bar := (MRHistogramPlot new
		        xValues: #( 1 3 3 );
		        binEdges: #( 0 2 4 );
		        beHorizontal;
		        beVertical;
		        yourself) patches second.
	self assert: bar dataBounds equals: (2 @ 0 corner: 4 @ 2)
]

{ #category : 'tests - bins' }
MRHistogramPlotTest >> testBinEdgesAreTheEdges [

	| histogram |
	histogram := MRHistogramPlot xValues: #( 0 1 2 3 4 ).
	histogram binEdges: #( 0 1 4 ).
	self assert: histogram binEdges equals: #( 0 1 4 )
]

{ #category : 'tests - bins' }
MRHistogramPlotTest >> testBinNumberGivesEqualBins [

	| histogram |
	histogram := MRHistogramPlot xValues: #( 0 1 2 3 4 ).
	histogram binNumber: 2.
	self assert: histogram binEdges equals: #( 0 2 4 )
]

{ #category : 'tests - errors' }
MRHistogramPlotTest >> testBinNumberZeroRaisesError [

	self
		should: [ MRHistogramPlot new binNumber: 0 ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'A number of bins is a positive integer' ]
]

{ #category : 'tests - bins' }
MRHistogramPlotTest >> testBinStrategyComputesTheEdges [

	| histogram |
	histogram := MRHistogramPlot xValues: (1 to: 16).
	histogram binStrategy: #sturges.
	self assert: histogram binEdges size - 1 equals: 5
]

{ #category : 'tests - bars' }
MRHistogramPlotTest >> testBottomDoesNotChangeTheAmountsOfTheStackedBars [

	| histogram |
	histogram := MRHistogramPlot new
		             xValues: #( #( 1 1 1 3 ) #( 1 3 3 ) );
		             binEdges: #( 0 2 4 );
		             beStacked;
		             bottom: #( 5 2 );
		             yourself.
	self
		assert: (histogram patches collect: [ :bars | bars collect: [ :each | each amount ] as: Array ] as: Array)
		equals: #( #( 3 1 ) #( 1 2 ) )
]

{ #category : 'tests - bars' }
MRHistogramPlotTest >> testBottomShiftsTheBars [

	| bar |
	bar := (MRHistogramPlot new
		        xValues: #( 1 );
		        binEdges: #( 0 2 );
		        bottom: 5;
		        yourself) patches first.
	self assert: bar dataBounds equals: (0 @ 5 corner: 2 @ 6)
]

{ #category : 'tests - bars' }
MRHistogramPlotTest >> testBottomShiftsTheStackedBars [

	self assert: (self stackedBarsWithBottom: 1) equals: {
		(0 @ 1 corner: 1 @ 4).
		(0 @ 4 corner: 1 @ 5) }
]

{ #category : 'tests - styles' }
MRHistogramPlotTest >> testColorGivesOneColorPerDataset [

	self
		assert: (MRHistogramPlot new
			 xValues: #( #( 1 ) #( 2 ) );
			 color: {
				 Color red.
				 Color blue };
			 yourself) patches second first background paint color
		equals: Color blue
]

{ #category : 'tests - counts' }
MRHistogramPlotTest >> testCountsOfOneDataset [

	| histogram |
	histogram := MRHistogramPlot new
		             xValues: #( 1 2 2 3 3 3 );
		             binNumber: 3;
		             yourself.
	self assert: histogram counts equals: #( 1 2 3 ).
	self assert: histogram binEdges equals: {
		1.
		(5 / 3).
		(7 / 3).
		3 }
]

{ #category : 'tests - counts' }
MRHistogramPlotTest >> testCumulative [

	self
		assert: (MRHistogramPlot new
			 xValues: #( 1 2 2 3 3 3 );
			 binNumber: 3;
			 cumulative: true;
			 yourself) counts
		equals: #( 1 3 6 )
]

{ #category : 'tests - counts' }
MRHistogramPlotTest >> testCumulativeDensityEndsAtOne [

	self
		assert: (MRHistogramPlot new
			 xValues: #( 1 2 2 3 3 3 );
			 binNumber: 3;
			 normalizedAsDensity;
			 cumulative: true;
			 yourself) counts last
		closeTo: 1
]

{ #category : 'tests - normalization' }
MRHistogramPlotTest >> testCumulativeProbabilitiesEndAtOne [

	self
		assert: (MRHistogramPlot new
			 xValues: #( 1 2 2 3 );
			 binEdges: #( 0 2 4 );
			 normalizedAsProbabilities;
			 cumulative: true;
			 yourself) counts last
		equals: 1
]

{ #category : 'tests - bars' }
MRHistogramPlotTest >> testDatasetsArePutSideBySide [
	"Two datasets with width: 0.8: the bars take 0.8 of the bin, 0.4 each."

	| histogram |
	histogram := MRHistogramPlot new
		             xValues: #( #( 1 ) #( 1 ) );
		             binEdges: #( 0 5 10 );
		             width: 0.8;
		             yourself.
	self assert: histogram patches first first dataBounds left closeTo: 0.5.
	self assert: histogram patches first first dataBounds right closeTo: 2.5.
	self assert: histogram patches second first dataBounds left closeTo: 2.5.
	self assert: histogram patches second first dataBounds right closeTo: 4.5
]

{ #category : 'tests - counts' }
MRHistogramPlotTest >> testDatasetsShareTheirEdges [

	| histogram |
	histogram := MRHistogramPlot new
		             xValues: #( #( 0 1 ) #( 9 10 ) );
		             binNumber: 2;
		             yourself.
	self assert: histogram binEdges equals: #( 0 5 10 ).
	self assert: histogram counts equals: #( #( 2 0 ) #( 0 2 ) )
]

{ #category : 'tests - styles' }
MRHistogramPlotTest >> testDatasetsUseTheNextCycleColors [

	self
		assert: (MRHistogramPlot new
			 xValues: #( #( 1 ) #( 2 ) );
			 yourself) patches second first background paint color
		equals: (MRPalette default colorAt: 2)
]

{ #category : 'tests - errors' }
MRHistogramPlotTest >> testDecreasingBinEdgesRaiseError [

	self
		should: [ MRHistogramPlot new binEdges: #( 3 2 1 ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'Bin edges must increase monotonically' ]
]

{ #category : 'tests - counts' }
MRHistogramPlotTest >> testDefaultBinsAreTen [

	self
		assert: (MRHistogramPlot new
			 xValues: (1 to: 100);
			 yourself) counts size
		equals: 10
]

{ #category : 'tests - counts' }
MRHistogramPlotTest >> testDensity [

	self
		assert: (MRHistogramPlot new
			 xValues: #( 1 2 2 3 );
			 binEdges: #( 0 2 4 );
			 normalizedAsDensity;
			 yourself) counts
		equals: #( 0.125 0.375 )
]

{ #category : 'tests - styles' }
MRHistogramPlotTest >> testEdgeColorAndLineWidthGiveABorder [

	| bar |
	bar := (MRHistogramPlot new
		        xValues: #( 1 );
		        edgeColor: Color black;
		        lineWidth: 2;
		        yourself) patches first.
	self assert: bar border paint color equals: Color black.
	self assert: bar border width closeTo: 2 * MRHistogramPlot pixelsPerPoint
]

{ #category : 'tests - styles' }
MRHistogramPlotTest >> testFaceColorOverridesColorOfBars [

	self
		assert: (MRHistogramPlot new
			 xValues: #( 1 );
			 color: Color red;
			 faceColor: Color blue;
			 yourself) patches first background paint color
		equals: Color blue
]

{ #category : 'tests - errors' }
MRHistogramPlotTest >> testFewerWeightsThanValuesRaiseError [

	self
		should: [
			MRHistogramPlot new
				xValues: #( 1 3 2 );
				weights: #( 2 0.5 ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'Dataset 1 has 3 values and 2 weights' ]
]

{ #category : 'tests - errors' }
MRHistogramPlotTest >> testFlatWeightsOfSeveralDatasetsRaiseError [

	self
		should: [
			MRHistogramPlot new
				xValues: #( #( 1 3 ) #( 1 ) );
				weights: #( 2 0.5 ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'The values have 2 datasets, the weights 1' ]
]

{ #category : 'tests - bars' }
MRHistogramPlotTest >> testGroupedDatasetsFillTheirBinByDefault [

	| bars |
	bars := (MRHistogramPlot new
		         xValues: #( #( 1 ) #( 1 ) );
		         binEdges: #( 0 10 );
		         yourself) patches.
	self assert: bars first first dataBounds left closeTo: 0.
	self assert: bars second first dataBounds right closeTo: 10
]

{ #category : 'tests - arrangement and shape' }
MRHistogramPlotTest >> testGroupedOutlinesAreOverlaid [
	"Outlines cannot be put side by side in a bin: grouped, they are overlaid, each starting at 0."

	| patches |
	patches := (MRHistogramPlot new
		            xValues: #( #( 1 ) #( 1 3 ) );
		            binEdges: #( 0 2 4 );
		            displayedAsOutlines;
		            yourself) patches.
	self assert: patches second first dataVertices asArray first equals: 0 @ 0
]

{ #category : 'tests - instances' }
MRHistogramPlotTest >> testInstanceBarStackedNarrowDrawsOtherSamples [

	self deny: MRHistogramPlot instanceBarStackedNarrow binEdges equals: MRHistogramPlot instanceBarStacked binEdges
]

{ #category : 'tests - instances' }
MRHistogramPlotTest >> testInstanceDifferentSampleSizesHasThreeDatasetsOfTheirSize [

	self assert: (MRHistogramPlot instanceDifferentSampleSizes counts collect: [ :each | each sum ]) equals: #( 10000 5000 2000 )
]

{ #category : 'tests - instances' }
MRHistogramPlotTest >> testInstanceNormalSamplesHasTwentyBinsOfAHundredSamples [

	| histogram |
	histogram := MRHistogramPlot instanceNormalSamples.
	self assert: histogram counts size equals: 20.
	self assert: histogram counts sum equals: 100
]

{ #category : 'tests - instances' }
MRHistogramPlotTest >> testInstanceShiftedNormalIsCenteredOnFive [

	| edges |
	edges := MRHistogramPlot instanceShiftedNormal binEdges.
	self assert: (edges first < 5 and: [ edges last > 5 ])
]

{ #category : 'tests - instances' }
MRHistogramPlotTest >> testInstanceWeightedWeighsHalfEachSample [

	| inRange |
	inRange := MRHistogramPlot thousandNormalSamples count: [ :each | each between: 0 and: 3 ].
	self assert: (MRHistogramPlot instanceWeighted counts flattened sum closeTo: inRange / 2)
]

{ #category : 'tests - instances' }
MRHistogramPlotTest >> testInstancesOfTheMultiHistDemosShareTheirDatasets [

	self assert: MRHistogramPlot instanceStackedBars binEdges equals: MRHistogramPlot instanceLabeledDatasets binEdges
]

{ #category : 'tests - styles' }
MRHistogramPlotTest >> testLineStyleDashesTheBorder [

	self denyEmpty: (MRHistogramPlot new
		 xValues: #( 1 );
		 edgeColor: Color red;
		 lineStyleDashed;
		 yourself) patches first border style dashArray
]

{ #category : 'tests - styles' }
MRHistogramPlotTest >> testLineStylesGiveOneStylePerDataset [

	| histogram |
	histogram := (MRHistogramPlot xValues: #( #( 1 2 ) #( 1 2 ) ))
		             edgeColor: Color red;
		             displayedAsOutlines;
		             lineStyles: #( #solid #dashed );
		             yourself.
	self assertEmpty: histogram patches first first border style dashArray.
	self denyEmpty: histogram patches last first border style dashArray
]

{ #category : 'tests - normalization' }
MRHistogramPlotTest >> testNormalizedAsCountsUndoesAnotherNormalization [

	self
		assert: (MRHistogramPlot new
			 xValues: #( 1 2 2 3 );
			 binEdges: #( 0 2 4 );
			 normalizedAsPercents;
			 normalizedAsCounts;
			 yourself) counts
		equals: #( 1 3 )
]

{ #category : 'tests - bars' }
MRHistogramPlotTest >> testOneBarPerBin [

	| histogram |
	histogram := MRHistogramPlot new
		             xValues: #( 1 2 2 3 3 3 );
		             binNumber: 3;
		             yourself.
	self assert: histogram patches size equals: 3.
	self assert: (histogram patches allSatisfy: [ :each | each class = MRRectanglePatch ])
]

{ #category : 'tests - arrangement and shape' }
MRHistogramPlotTest >> testOutlinesAreDrawnWithTheirColorAndNotFilled [

	| outline |
	outline := (MRHistogramPlot new
		            xValues: #( 1 );
		            displayedAsOutlines;
		            faceColor: Color green;
		            yourself) patches first.
	self assert: outline border paint color equals: (MRPalette default colorAt: 1).
	self assert: outline background paint color equals: Color transparent
]

{ #category : 'tests - arrangement and shape' }
MRHistogramPlotTest >> testOutlinesAreOneOpenLinePerDataset [

	| patches |
	patches := (MRHistogramPlot new
		            xValues: #( 1 3 3 );
		            binEdges: #( 0 2 4 );
		            displayedAsOutlines;
		            yourself) patches.
	self assert: patches size equals: 1.
	self deny: patches first isClosed.
	self assert: patches first dataVertices asArray equals: {
		(0 @ 0).
		(0 @ 1).
		(2 @ 1).
		(2 @ 2).
		(4 @ 2).
		(4 @ 0) }
]

{ #category : 'tests - arrangement and shape' }
MRHistogramPlotTest >> testOverlaidBarsCoverTheirWholeBins [
	"Two datasets overlaid: the bars of each take the whole bin and start at 0."

	| bar |
	bar := (MRHistogramPlot new
		        xValues: #( #( 1 ) #( 1 ) );
		        binEdges: #( 0 5 10 );
		        beOverlaid;
		        yourself) patches second first.
	self assert: bar dataBounds left closeTo: 0.
	self assert: bar dataBounds right closeTo: 5.
	self assert: bar dataBounds origin y closeTo: 0
]

{ #category : 'tests - normalization' }
MRHistogramPlotTest >> testPercentsSumToAHundred [

	self
		assert: (MRHistogramPlot new
			 xValues: #( 1 2 2 3 );
			 binEdges: #( 0 2 4 );
			 normalizedAsPercents;
			 yourself) counts
		equals: #( 25 75 )
]

{ #category : 'tests - normalization' }
MRHistogramPlotTest >> testProbabilitiesSumToOne [

	self
		assert: (MRHistogramPlot new
			 xValues: #( 1 2 2 3 );
			 binEdges: #( 0 2 4 );
			 normalizedAsProbabilities;
			 yourself) counts
		equals: {
			(1 / 4).
			(3 / 4) }
]

{ #category : 'tests - counts' }
MRHistogramPlotTest >> testRange [

	self
		assert: (MRHistogramPlot new
			 xValues: #( 1 3 12 );
			 range: #( 0 4 );
			 binNumber: 2;
			 yourself) counts
		equals: #( 1 1 )
]

{ #category : 'tests - counts' }
MRHistogramPlotTest >> testReverseCumulative [

	self
		assert: (MRHistogramPlot new
			 xValues: #( 1 2 2 3 3 3 );
			 binNumber: 3;
			 cumulative: -1;
			 yourself) counts
		equals: #( 6 5 3 )
]

{ #category : 'tests - normalization' }
MRHistogramPlotTest >> testSideBySidePercentsNormalizeEachDataset [

	self
		assert: (MRHistogramPlot new
			 xValues: #( #( 1 3 ) #( 3 3 3 3 ) );
			 binEdges: #( 0 2 4 );
			 normalizedAsPercents;
			 yourself) counts
		equals: #( #( 50 50 ) #( 0 100 ) )
]

{ #category : 'tests - bars' }
MRHistogramPlotTest >> testStackedBarsStartAtZeroBottom [

	self assert: (self stackedBarsWithBottom: 0) equals: {
		(0 @ 0 corner: 1 @ 3).
		(0 @ 3 corner: 1 @ 4) }
]

{ #category : 'tests - bars' }
MRHistogramPlotTest >> testStackedBarsStartOnThePreviousTop [

	| histogram |
	histogram := MRHistogramPlot new
		             xValues: #( #( 1 1 ) #( 1 ) );
		             binEdges: #( 0 2 );
		             beStacked;
		             yourself.
	self assert: histogram patches second first dataBounds equals: (0 @ 2 corner: 2 @ 3)
]

{ #category : 'tests - counts' }
MRHistogramPlotTest >> testStackedCountsAreSummed [

	self
		assert: (MRHistogramPlot new
			 xValues: #( #( 0 1 ) #( 9 10 ) );
			 binNumber: 2;
			 beStacked;
			 yourself) counts
		equals: #( #( 2 0 ) #( 2 2 ) )
]

{ #category : 'tests - counts' }
MRHistogramPlotTest >> testStackedDensityNormalizesTheSum [

	self
		assert: (MRHistogramPlot new
			 xValues: #( #( 1 ) #( 3 ) );
			 binEdges: #( 0 2 4 );
			 beStacked;
			 normalizedAsDensity;
			 yourself) counts
		equals: #( #( 0.25 0 ) #( 0.25 0.25 ) )
]

{ #category : 'tests - arrangement and shape' }
MRHistogramPlotTest >> testStackedOutlinesStartOnThePreviousTop [

	| patches |
	patches := (MRHistogramPlot new
		            xValues: #( #( 1 ) #( 1 3 ) );
		            binEdges: #( 0 2 4 );
		            displayedAsOutlines;
		            beStacked;
		            yourself) patches.
	self assert: patches second first dataVertices asArray equals: {
		(0 @ 1).
		(0 @ 2).
		(2 @ 2).
		(2 @ 1).
		(4 @ 1).
		(4 @ 0) }
]

{ #category : 'tests - normalization' }
MRHistogramPlotTest >> testStackedPercentsNormalizeTheSum [
	"Stacked, the datasets are normalized together, by the 4 values of the top row: 1 and 1 below, 1 and 3 on top."

	self
		assert: (MRHistogramPlot new
			 xValues: #( #( 1 3 ) #( 3 3 ) );
			 binEdges: #( 0 2 4 );
			 beStacked;
			 normalizedAsPercents;
			 yourself) counts
		equals: #( #( 25 25 ) #( 25 75 ) )
]

{ #category : 'tests - steps' }
MRHistogramPlotTest >> testStepCanBeDrawnBeforeLayout [

	self assert: (MRHistogramPlot new
		 xValues: #( 1 3 3 );
		 displayedAsOutlines;
		 yourself) patches first asForm isNotNil
]

{ #category : 'tests - steps' }
MRHistogramPlotTest >> testStepFilledFillsDownToThePreviousTop [

	| patches |
	patches := (MRHistogramPlot new
		            xValues: #( #( 1 ) #( 1 3 ) );
		            binEdges: #( 0 2 4 );
		            displayedAsAreas;
		            beStacked;
		            yourself) patches.
	self assert: (patches second first dataVertices last: 4) asArray equals: {
		(4 @ 0).
		(2 @ 0).
		(2 @ 1).
		(0 @ 1) }
]

{ #category : 'tests - steps' }
MRHistogramPlotTest >> testStepFilledIsClosed [

	self assert: (MRHistogramPlot new
		 xValues: #( 1 3 3 );
		 binEdges: #( 0 2 4 );
		 displayedAsAreas;
		 yourself) patches first isClosed
]

{ #category : 'tests - weights' }
MRHistogramPlotTest >> testStrategyRefusesTheWeightsOfAHistogram [

	self
		should: [
			MRHistogramPlot new
				weights: #( 1 1 );
				binStrategy: #sturges;
				xValues: #( 1 2 ) ]
		raise: Error
		withExceptionDo: [ :error |
		self assert: error messageText equals: 'Automated estimation of the number of bins is not supported for weighted data' ]
]

{ #category : 'tests - normalization' }
MRHistogramPlotTest >> testStudioOffersTheNormalizationAsOneChoice [

	| names |
	names := MRHistogramPlot parameters collect: [ :each | each name ].
	self assert: (names includes: #normalization).
	self deny: (names includes: #density:)
]

{ #category : 'tests - bars' }
MRHistogramPlotTest >> testStudioOffersTheWidth [

	self assert: ((MRHistogramPlot parameters collect: [ :each | each name ]) includes: #width:)
]

{ #category : 'tests - bins' }
MRHistogramPlotTest >> testTheLastBinSetterWins [

	| histogram |
	histogram := MRHistogramPlot xValues: #( 0 1 2 3 4 ).
	histogram
		binEdges: #( 0 1 4 );
		binNumber: 4.
	self assert: histogram binEdges equals: #( 0 1 2 3 4 )
]

{ #category : 'tests - arrangement and shape' }
MRHistogramPlotTest >> testTheShapeDoesNotChangeTheArrangement [

	| histogram |
	histogram := MRHistogramPlot new
		             beStacked;
		             displayedAsAreas;
		             yourself.
	self assert: histogram arrangement equals: #stacked
]

{ #category : 'tests - errors' }
MRHistogramPlotTest >> testUnknownBinStrategyRaisesError [

	self
		should: [ MRHistogramPlot new binStrategy: #unknown ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'Unknown bin strategy: #unknown' ]
]

{ #category : 'tests - counts' }
MRHistogramPlotTest >> testWeights [

	self
		assert: (MRHistogramPlot new
			 xValues: #( 1 3 );
			 weights: #( 2 0.5 );
			 binEdges: #( 0 2 4 );
			 yourself) counts
		equals: #( 2 0.5 )
]

{ #category : 'tests - weights' }
MRHistogramPlotTest >> testWeightsOfSeveralDatasets [

	self
		assert: (MRHistogramPlot new
			 xValues: #( #( 1 3 ) #( 1 ) );
			 weights: #( #( 2 0.5 ) #( 4 ) );
			 binEdges: #( 0 2 4 );
			 yourself) counts
		equals: #( #( 2 0.5 ) #( 4 0 ) )
]

{ #category : 'tests - errors' }
MRHistogramPlotTest >> testWidthAboveOneRaisesError [

	self
		should: [ MRHistogramPlot new width: 1.5 ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'The width is a fraction of a bin, from more than 0 to 1' ]
]

{ #category : 'tests - bars' }
MRHistogramPlotTest >> testWidthNarrowsTheBars [

	| bar |
	bar := (MRHistogramPlot new
		        xValues: #( 1 );
		        binEdges: #( 0 10 );
		        width: 0.8;
		        yourself) patches first.
	self assert: bar dataBounds left closeTo: 1.
	self assert: bar dataBounds right closeTo: 9
]

{ #category : 'tests' }
MRHistogramPlotTest >> testXValuesAnswersTheData [

	self assert: (MRHistogramPlot xValues: #( 1 2 2 3 )) xValues equals: #( 1 2 2 3 )
]
