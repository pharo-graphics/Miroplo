"
I test `MRHistogram`: the values of the bins (density, stacking, cumulative sums), the geometry of bars and steps, and the style of the patches.
"
Class {
	#name : 'MRHistogramTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'private' }
MRHistogramTest >> stackedBarsWithBottom: aNumberOrCollection [
	"Answer the bounds of the bars of two stacked datasets: three values, then one, in a single bin."

	| histogram |
	histogram := MRHistogram new
		             xValues: #( #( 0.5 0.5 0.5 ) #( 0.5 ) );
		             binEdges: #( 0 1 );
		             beStacked;
		             bottom: aNumberOrCollection;
		             yourself.
	^ histogram patches collect: [ :each | each first dataBounds ] as: Array
]

{ #category : 'tests - arrangement and shape' }
MRHistogramTest >> testANewHistogramDrawsGroupedBars [

	| histogram |
	histogram := MRHistogram new.
	self assert: histogram arrangement equals: #grouped.
	self assert: histogram shape equals: #bars
]

{ #category : 'tests - bars' }
MRHistogramTest >> testANewHistogramFillsItsBins [

	self assert: MRHistogram new width equals: 1
]

{ #category : 'tests - bars' }
MRHistogramTest >> testANewHistogramHasNoBarGap [

	self assert: MRHistogram new barGap equals: 0
]

{ #category : 'tests - weights' }
MRHistogramTest >> testANewHistogramHasNoWeights [

	self deny: MRHistogram new weights isWeighted
]

{ #category : 'tests - bins' }
MRHistogramTest >> testANewHistogramHasTenEqualBins [

	self assert: (MRHistogram xValues: #( 0 10 )) binEdges size - 1 equals: 10
]

{ #category : 'tests - normalization' }
MRHistogramTest >> testANewHistogramShowsCounts [

	| histogram |
	histogram := MRHistogram new
		             xValues: #( 1 2 2 3 );
		             binEdges: #( 0 2 4 );
		             yourself.
	self assert: histogram normalization equals: #counts.
	self assert: histogram counts equals: #( 1 3 )
]

{ #category : 'tests - bars' }
MRHistogramTest >> testAlignLeftCentersBarsOnLeftEdges [

	| bar |
	bar := (MRHistogram new
		        xValues: #( 1 );
		        binEdges: #( 0 2 );
		        align: #left;
		        yourself) patches first.
	self assert: bar dataBounds equals: (-1 @ 0 corner: 1 @ 1)
]

{ #category : 'tests - styles' }
MRHistogramTest >> testAlphaIsTheOpacity [

	self assert: ((MRHistogram new
		  xValues: #( 1 );
		  alpha: 0.75;
		  yourself) patches first opacity closeTo: 0.75)
]

{ #category : 'tests - arrangement and shape' }
MRHistogramTest >> testAreasAreOneClosedShapePerDataset [

	| patches |
	patches := (MRHistogram new
		            xValues: #( #( 1 3 ) #( 1 ) );
		            binEdges: #( 0 2 4 );
		            displayedAsAreas;
		            yourself) patches.
	self assert: patches size equals: 2.
	patches do: [ :each | self assert: each first isClosed ]
]

{ #category : 'tests - bars' }
MRHistogramTest >> testBarFillsItsBin [

	| bar |
	bar := (MRHistogram new
		        xValues: #( 1 3 3 );
		        binEdges: #( 0 2 4 );
		        yourself) patches second.
	self assert: bar dataBounds equals: (2 @ 0 corner: 4 @ 2).
	self assert: bar bin equals: 2.
	self assert: bar amount equals: 2
]

{ #category : 'tests - bars' }
MRHistogramTest >> testBarGapNarrowsEachBarInItsSlot [

	| bar |
	bar := (MRHistogram new
		        xValues: #( 1 );
		        binEdges: #( 0 10 );
		        barGap: 0.2;
		        yourself) patches first.
	self assert: bar dataBounds left closeTo: 1.
	self assert: bar dataBounds right closeTo: 9
]

{ #category : 'tests - errors' }
MRHistogramTest >> testBarGapOfOneRaisesError [

	self
		should: [ MRHistogram new barGap: 1 ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'The bar gap is a fraction of a slot, from 0 to less than 1' ]
]

{ #category : 'tests - bars' }
MRHistogramTest >> testBarGapSeparatesStackedBars [

	| patches |
	patches := (MRHistogram new
		            xValues: #( #( 1 ) #( 1 ) );
		            binEdges: #( 0 10 );
		            beStacked;
		            barGap: 0.2;
		            yourself) patches.
	self assert: patches second first dataBounds left closeTo: 1.
	self assert: patches second first dataBounds right closeTo: 9
]

{ #category : 'tests - bars' }
MRHistogramTest >> testBarGapSeparatesTheBarsOfAGroup [
	"Two datasets side by side in 0.8 of the bin: a slot of 4 each, from 1. A gap of 0.5 leaves 1 on each side of the bar in its slot."

	| bar |
	bar := (MRHistogram new
		        xValues: #( #( 1 ) #( 1 ) );
		        binEdges: #( 0 10 );
		        width: 0.8;
		        barGap: 0.5;
		        yourself) patches first first.
	self assert: bar dataBounds left closeTo: 2.
	self assert: bar dataBounds right closeTo: 4
]

{ #category : 'tests - styles' }
MRHistogramTest >> testBarsHaveNoBorderByDefault [

	self assert: (MRHistogram new
		 xValues: #( 1 );
		 yourself) patches first border isTransparent
]

{ #category : 'tests - styles' }
MRHistogramTest >> testBarsUseTheFirstCycleColor [

	self
		assert: (MRHistogram new
			 xValues: #( 1 );
			 yourself) patches first background paint color
		equals: (MRPalette default colorAt: 1)
]

{ #category : 'tests - arrangement and shape' }
MRHistogramTest >> testBeGroupedAfterBeStackedPutsTheBarsSideBySide [

	| histogram |
	histogram := MRHistogram new
		             xValues: #( #( 1 ) #( 1 ) );
		             binEdges: #( 0 5 10 );
		             beStacked;
		             beGrouped;
		             yourself.
	self assert: histogram patches second first dataBounds left closeTo: 2.5
]

{ #category : 'tests - bars' }
MRHistogramTest >> testBeHorizontalSwapsTheAxes [

	| bar |
	bar := (MRHistogram new
		        xValues: #( 1 3 3 );
		        binEdges: #( 0 2 4 );
		        beHorizontal;
		        yourself) patches second.
	self assert: bar dataBounds equals: (0 @ 2 corner: 2 @ 4)
]

{ #category : 'tests - arrangement and shape' }
MRHistogramTest >> testBeStackedPutsTheBarsOnThePreviousOnes [

	self
		assert: (MRHistogram new
			 xValues: #( #( 0 1 ) #( 9 10 ) );
			 binNumber: 2;
			 beStacked;
			 yourself) counts
		equals: #( #( 2 0 ) #( 2 2 ) )
]

{ #category : 'tests - bars' }
MRHistogramTest >> testBeVerticalAfterBeHorizontalStandsTheBarsUp [

	| bar |
	bar := (MRHistogram new
		        xValues: #( 1 3 3 );
		        binEdges: #( 0 2 4 );
		        beHorizontal;
		        beVertical;
		        yourself) patches second.
	self assert: bar dataBounds equals: (2 @ 0 corner: 4 @ 2)
]

{ #category : 'tests - bins' }
MRHistogramTest >> testBinEdgesAreTheEdges [

	| histogram |
	histogram := MRHistogram xValues: #( 0 1 2 3 4 ).
	histogram binEdges: #( 0 1 4 ).
	self assert: histogram binEdges equals: #( 0 1 4 )
]

{ #category : 'tests - bins' }
MRHistogramTest >> testBinNumberGivesEqualBins [

	| histogram |
	histogram := MRHistogram xValues: #( 0 1 2 3 4 ).
	histogram binNumber: 2.
	self assert: histogram binEdges equals: #( 0 2 4 )
]

{ #category : 'tests - errors' }
MRHistogramTest >> testBinNumberZeroRaisesError [

	self
		should: [ MRHistogram new binNumber: 0 ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'A number of bins is a positive integer' ]
]

{ #category : 'tests - bins' }
MRHistogramTest >> testBinStrategyComputesTheEdges [

	| histogram |
	histogram := MRHistogram xValues: (1 to: 16).
	histogram binStrategy: #sturges.
	self assert: histogram binEdges size - 1 equals: 5
]

{ #category : 'tests - bars' }
MRHistogramTest >> testBottomDoesNotChangeTheAmountsOfTheStackedBars [

	| histogram |
	histogram := MRHistogram new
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
MRHistogramTest >> testBottomShiftsTheBars [

	| bar |
	bar := (MRHistogram new
		        xValues: #( 1 );
		        binEdges: #( 0 2 );
		        bottom: 5;
		        yourself) patches first.
	self assert: bar dataBounds equals: (0 @ 5 corner: 2 @ 6)
]

{ #category : 'tests - bars' }
MRHistogramTest >> testBottomShiftsTheStackedBars [

	self assert: (self stackedBarsWithBottom: 1) equals: {
		(0 @ 1 corner: 1 @ 4).
		(0 @ 4 corner: 1 @ 5) }
]

{ #category : 'tests - styles' }
MRHistogramTest >> testColorGivesOneColorPerDataset [

	self
		assert: (MRHistogram new
			 xValues: #( #( 1 ) #( 2 ) );
			 color: {
				 Color red.
				 Color blue };
			 yourself) patches second first background paint color
		equals: Color blue
]

{ #category : 'tests - counts' }
MRHistogramTest >> testCountsOfOneDataset [

	| histogram |
	histogram := MRHistogram new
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
MRHistogramTest >> testCumulative [

	self
		assert: (MRHistogram new
			 xValues: #( 1 2 2 3 3 3 );
			 binNumber: 3;
			 cumulative: true;
			 yourself) counts
		equals: #( 1 3 6 )
]

{ #category : 'tests - counts' }
MRHistogramTest >> testCumulativeDensityEndsAtOne [

	self
		assert: (MRHistogram new
			 xValues: #( 1 2 2 3 3 3 );
			 binNumber: 3;
			 normalizedAsDensity;
			 cumulative: true;
			 yourself) counts last
		closeTo: 1
]

{ #category : 'tests - normalization' }
MRHistogramTest >> testCumulativeProbabilitiesEndAtOne [

	self
		assert: (MRHistogram new
			 xValues: #( 1 2 2 3 );
			 binEdges: #( 0 2 4 );
			 normalizedAsProbabilities;
			 cumulative: true;
			 yourself) counts last
		equals: 1
]

{ #category : 'tests - bars' }
MRHistogramTest >> testDatasetsArePutSideBySide [
	"Two datasets with width: 0.8: the bars take 0.8 of the bin, 0.4 each."

	| histogram |
	histogram := MRHistogram new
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
MRHistogramTest >> testDatasetsShareTheirEdges [

	| histogram |
	histogram := MRHistogram new
		             xValues: #( #( 0 1 ) #( 9 10 ) );
		             binNumber: 2;
		             yourself.
	self assert: histogram binEdges equals: #( 0 5 10 ).
	self assert: histogram counts equals: #( #( 2 0 ) #( 0 2 ) )
]

{ #category : 'tests - styles' }
MRHistogramTest >> testDatasetsUseTheNextCycleColors [

	self
		assert: (MRHistogram new
			 xValues: #( #( 1 ) #( 2 ) );
			 yourself) patches second first background paint color
		equals: (MRPalette default colorAt: 2)
]

{ #category : 'tests - errors' }
MRHistogramTest >> testDecreasingBinEdgesRaiseError [

	self
		should: [ MRHistogram new binEdges: #( 3 2 1 ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'Bin edges must increase monotonically' ]
]

{ #category : 'tests - counts' }
MRHistogramTest >> testDefaultBinsAreTen [

	self
		assert: (MRHistogram new
			 xValues: (1 to: 100);
			 yourself) counts size
		equals: 10
]

{ #category : 'tests - counts' }
MRHistogramTest >> testDensity [

	self
		assert: (MRHistogram new
			 xValues: #( 1 2 2 3 );
			 binEdges: #( 0 2 4 );
			 normalizedAsDensity;
			 yourself) counts
		equals: #( 0.125 0.375 )
]

{ #category : 'tests - styles' }
MRHistogramTest >> testEdgeColorAndLineWidthGiveABorder [

	| bar |
	bar := (MRHistogram new
		        xValues: #( 1 );
		        edgeColor: Color black;
		        lineWidth: 2;
		        yourself) patches first.
	self assert: bar border paint color equals: Color black.
	self assert: bar border width closeTo: 2 * MRHistogram pixelsPerPoint
]

{ #category : 'tests - styles' }
MRHistogramTest >> testFaceColorOverridesColorOfBars [

	self
		assert: (MRHistogram new
			 xValues: #( 1 );
			 color: Color red;
			 faceColor: Color blue;
			 yourself) patches first background paint color
		equals: Color blue
]

{ #category : 'tests - errors' }
MRHistogramTest >> testFewerWeightsThanValuesRaiseError [

	self
		should: [
			MRHistogram new
				xValues: #( 1 3 2 );
				weights: #( 2 0.5 ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'Dataset 1 has 3 values and 2 weights' ]
]

{ #category : 'tests - errors' }
MRHistogramTest >> testFlatWeightsOfSeveralDatasetsRaiseError [

	self
		should: [
			MRHistogram new
				xValues: #( #( 1 3 ) #( 1 ) );
				weights: #( 2 0.5 ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'The values have 2 datasets, the weights 1' ]
]

{ #category : 'tests - bars' }
MRHistogramTest >> testGroupedDatasetsFillTheirBinByDefault [

	| bars |
	bars := (MRHistogram new
		         xValues: #( #( 1 ) #( 1 ) );
		         binEdges: #( 0 10 );
		         yourself) patches.
	self assert: bars first first dataBounds left closeTo: 0.
	self assert: bars second first dataBounds right closeTo: 10
]

{ #category : 'tests - arrangement and shape' }
MRHistogramTest >> testGroupedOutlinesAreOverlaid [
	"Outlines cannot be put side by side in a bin: grouped, they are overlaid, each starting at 0."

	| patches |
	patches := (MRHistogram new
		            xValues: #( #( 1 ) #( 1 3 ) );
		            binEdges: #( 0 2 4 );
		            displayedAsOutlines;
		            yourself) patches.
	self assert: patches second first dataVertices asArray first equals: 0 @ 0
]

{ #category : 'tests - instances' }
MRHistogramTest >> testInstanceBarStackedNarrowDrawsOtherSamples [

	self deny: MRHistogram instanceBarStackedNarrow binEdges equals: MRHistogram instanceBarStacked binEdges
]

{ #category : 'tests - instances' }
MRHistogramTest >> testInstanceDifferentSampleSizesHasThreeDatasetsOfTheirSize [

	self assert: (MRHistogram instanceDifferentSampleSizes counts collect: [ :each | each sum ]) equals: #( 10000 5000 2000 )
]

{ #category : 'tests - instances' }
MRHistogramTest >> testInstanceNormalSamplesHasTwentyBinsOfAHundredSamples [

	| histogram |
	histogram := MRHistogram instanceNormalSamples.
	self assert: histogram counts size equals: 20.
	self assert: histogram counts sum equals: 100
]

{ #category : 'tests - instances' }
MRHistogramTest >> testInstanceShiftedNormalIsCenteredOnFive [

	| edges |
	edges := MRHistogram instanceShiftedNormal binEdges.
	self assert: (edges first < 5 and: [ edges last > 5 ])
]

{ #category : 'tests - instances' }
MRHistogramTest >> testInstanceWeightedWeighsHalfEachSample [

	| inRange |
	inRange := MRHistogram thousandNormalSamples count: [ :each | each between: 0 and: 3 ].
	self assert: (MRHistogram instanceWeighted counts flattened sum closeTo: inRange / 2)
]

{ #category : 'tests - instances' }
MRHistogramTest >> testInstancesOfTheMultiHistDemosShareTheirDatasets [

	self assert: MRHistogram instanceStackedBars binEdges equals: MRHistogram instanceLabeledDatasets binEdges
]

{ #category : 'tests - styles' }
MRHistogramTest >> testLineStyleDashesTheBorder [

	self denyEmpty: (MRHistogram new
		 xValues: #( 1 );
		 edgeColor: Color red;
		 lineStyleDashed;
		 yourself) patches first border style dashArray
]

{ #category : 'tests - styles' }
MRHistogramTest >> testLineStylesGiveOneStylePerDataset [

	| histogram |
	histogram := (MRHistogram xValues: #( #( 1 2 ) #( 1 2 ) ))
		             edgeColor: Color red;
		             displayedAsOutlines;
		             lineStyles: #( #solid #dashed );
		             yourself.
	self assertEmpty: histogram patches first first border style dashArray.
	self denyEmpty: histogram patches last first border style dashArray
]

{ #category : 'tests - normalization' }
MRHistogramTest >> testNormalizedAsCountsUndoesAnotherNormalization [

	self
		assert: (MRHistogram new
			 xValues: #( 1 2 2 3 );
			 binEdges: #( 0 2 4 );
			 normalizedAsPercents;
			 normalizedAsCounts;
			 yourself) counts
		equals: #( 1 3 )
]

{ #category : 'tests - bars' }
MRHistogramTest >> testOneBarPerBin [

	| histogram |
	histogram := MRHistogram new
		             xValues: #( 1 2 2 3 3 3 );
		             binNumber: 3;
		             yourself.
	self assert: histogram patches size equals: 3.
	self assert: (histogram patches allSatisfy: [ :each | each class = MRRectanglePatch ])
]

{ #category : 'tests - arrangement and shape' }
MRHistogramTest >> testOutlinesAreDrawnWithTheirColorAndNotFilled [

	| outline |
	outline := (MRHistogram new
		            xValues: #( 1 );
		            displayedAsOutlines;
		            faceColor: Color green;
		            yourself) patches first.
	self assert: outline border paint color equals: (MRPalette default colorAt: 1).
	self assert: outline background paint color equals: Color transparent
]

{ #category : 'tests - arrangement and shape' }
MRHistogramTest >> testOutlinesAreOneOpenLinePerDataset [

	| patches |
	patches := (MRHistogram new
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
MRHistogramTest >> testOverlaidBarsCoverTheirWholeBins [
	"Two datasets overlaid: the bars of each take the whole bin and start at 0."

	| bar |
	bar := (MRHistogram new
		        xValues: #( #( 1 ) #( 1 ) );
		        binEdges: #( 0 5 10 );
		        beOverlaid;
		        yourself) patches second first.
	self assert: bar dataBounds left closeTo: 0.
	self assert: bar dataBounds right closeTo: 5.
	self assert: bar dataBounds origin y closeTo: 0
]

{ #category : 'tests - normalization' }
MRHistogramTest >> testPercentsSumToAHundred [

	self
		assert: (MRHistogram new
			 xValues: #( 1 2 2 3 );
			 binEdges: #( 0 2 4 );
			 normalizedAsPercents;
			 yourself) counts
		equals: #( 25 75 )
]

{ #category : 'tests - normalization' }
MRHistogramTest >> testProbabilitiesSumToOne [

	self
		assert: (MRHistogram new
			 xValues: #( 1 2 2 3 );
			 binEdges: #( 0 2 4 );
			 normalizedAsProbabilities;
			 yourself) counts
		equals: {
			(1 / 4).
			(3 / 4) }
]

{ #category : 'tests - counts' }
MRHistogramTest >> testRange [

	self
		assert: (MRHistogram new
			 xValues: #( 1 3 12 );
			 range: #( 0 4 );
			 binNumber: 2;
			 yourself) counts
		equals: #( 1 1 )
]

{ #category : 'tests - counts' }
MRHistogramTest >> testReverseCumulative [

	self
		assert: (MRHistogram new
			 xValues: #( 1 2 2 3 3 3 );
			 binNumber: 3;
			 cumulative: -1;
			 yourself) counts
		equals: #( 6 5 3 )
]

{ #category : 'tests - normalization' }
MRHistogramTest >> testSideBySidePercentsNormalizeEachDataset [

	self
		assert: (MRHistogram new
			 xValues: #( #( 1 3 ) #( 3 3 3 3 ) );
			 binEdges: #( 0 2 4 );
			 normalizedAsPercents;
			 yourself) counts
		equals: #( #( 50 50 ) #( 0 100 ) )
]

{ #category : 'tests - bars' }
MRHistogramTest >> testStackedBarsStartAtZeroBottom [

	self assert: (self stackedBarsWithBottom: 0) equals: {
		(0 @ 0 corner: 1 @ 3).
		(0 @ 3 corner: 1 @ 4) }
]

{ #category : 'tests - bars' }
MRHistogramTest >> testStackedBarsStartOnThePreviousTop [

	| histogram |
	histogram := MRHistogram new
		             xValues: #( #( 1 1 ) #( 1 ) );
		             binEdges: #( 0 2 );
		             beStacked;
		             yourself.
	self assert: histogram patches second first dataBounds equals: (0 @ 2 corner: 2 @ 3)
]

{ #category : 'tests - counts' }
MRHistogramTest >> testStackedCountsAreSummed [

	self
		assert: (MRHistogram new
			 xValues: #( #( 0 1 ) #( 9 10 ) );
			 binNumber: 2;
			 beStacked;
			 yourself) counts
		equals: #( #( 2 0 ) #( 2 2 ) )
]

{ #category : 'tests - counts' }
MRHistogramTest >> testStackedDensityNormalizesTheSum [

	self
		assert: (MRHistogram new
			 xValues: #( #( 1 ) #( 3 ) );
			 binEdges: #( 0 2 4 );
			 beStacked;
			 normalizedAsDensity;
			 yourself) counts
		equals: #( #( 0.25 0 ) #( 0.25 0.25 ) )
]

{ #category : 'tests - arrangement and shape' }
MRHistogramTest >> testStackedOutlinesStartOnThePreviousTop [

	| patches |
	patches := (MRHistogram new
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
MRHistogramTest >> testStackedPercentsNormalizeTheSum [
	"Stacked, the datasets are normalized together, by the 4 values of the top row: 1 and 1 below, 1 and 3 on top."

	self
		assert: (MRHistogram new
			 xValues: #( #( 1 3 ) #( 3 3 ) );
			 binEdges: #( 0 2 4 );
			 beStacked;
			 normalizedAsPercents;
			 yourself) counts
		equals: #( #( 25 25 ) #( 25 75 ) )
]

{ #category : 'tests - steps' }
MRHistogramTest >> testStepCanBeDrawnBeforeLayout [

	self assert: (MRHistogram new
		 xValues: #( 1 3 3 );
		 displayedAsOutlines;
		 yourself) patches first asForm isNotNil
]

{ #category : 'tests - steps' }
MRHistogramTest >> testStepFilledFillsDownToThePreviousTop [

	| patches |
	patches := (MRHistogram new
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
MRHistogramTest >> testStepFilledIsClosed [

	self assert: (MRHistogram new
		 xValues: #( 1 3 3 );
		 binEdges: #( 0 2 4 );
		 displayedAsAreas;
		 yourself) patches first isClosed
]

{ #category : 'tests - weights' }
MRHistogramTest >> testStrategyRefusesTheWeightsOfAHistogram [

	self
		should: [
			MRHistogram new
				weights: #( 1 1 );
				binStrategy: #sturges;
				xValues: #( 1 2 ) ]
		raise: Error
		withExceptionDo: [ :error |
		self assert: error messageText equals: 'Automated estimation of the number of bins is not supported for weighted data' ]
]

{ #category : 'tests - normalization' }
MRHistogramTest >> testStudioOffersTheNormalizationAsOneChoice [

	| names |
	names := MRHistogram parameters collect: [ :each | each name ].
	self assert: (names includes: #normalization).
	self deny: (names includes: #density:)
]

{ #category : 'tests - bars' }
MRHistogramTest >> testStudioOffersTheWidth [

	self assert: ((MRHistogram parameters collect: [ :each | each name ]) includes: #width:)
]

{ #category : 'tests - bins' }
MRHistogramTest >> testTheLastBinSetterWins [

	| histogram |
	histogram := MRHistogram xValues: #( 0 1 2 3 4 ).
	histogram
		binEdges: #( 0 1 4 );
		binNumber: 4.
	self assert: histogram binEdges equals: #( 0 1 2 3 4 )
]

{ #category : 'tests - arrangement and shape' }
MRHistogramTest >> testTheShapeDoesNotChangeTheArrangement [

	| histogram |
	histogram := MRHistogram new
		             beStacked;
		             displayedAsAreas;
		             yourself.
	self assert: histogram arrangement equals: #stacked
]

{ #category : 'tests - errors' }
MRHistogramTest >> testUnknownBinStrategyRaisesError [

	self
		should: [ MRHistogram new binStrategy: #unknown ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'Unknown bin strategy: #unknown' ]
]

{ #category : 'tests - counts' }
MRHistogramTest >> testWeights [

	self
		assert: (MRHistogram new
			 xValues: #( 1 3 );
			 weights: #( 2 0.5 );
			 binEdges: #( 0 2 4 );
			 yourself) counts
		equals: #( 2 0.5 )
]

{ #category : 'tests - weights' }
MRHistogramTest >> testWeightsOfSeveralDatasets [

	self
		assert: (MRHistogram new
			 xValues: #( #( 1 3 ) #( 1 ) );
			 weights: #( #( 2 0.5 ) #( 4 ) );
			 binEdges: #( 0 2 4 );
			 yourself) counts
		equals: #( #( 2 0.5 ) #( 4 0 ) )
]

{ #category : 'tests - errors' }
MRHistogramTest >> testWidthAboveOneRaisesError [

	self
		should: [ MRHistogram new width: 1.5 ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'The width is a fraction of a bin, from more than 0 to 1' ]
]

{ #category : 'tests - bars' }
MRHistogramTest >> testWidthNarrowsTheBars [

	| bar |
	bar := (MRHistogram new
		        xValues: #( 1 );
		        binEdges: #( 0 10 );
		        width: 0.8;
		        yourself) patches first.
	self assert: bar dataBounds left closeTo: 1.
	self assert: bar dataBounds right closeTo: 9
]

{ #category : 'tests' }
MRHistogramTest >> testXValuesAnswersTheData [

	self assert: (MRHistogram xValues: #( 1 2 2 3 )) xValues equals: #( 1 2 2 3 )
]
