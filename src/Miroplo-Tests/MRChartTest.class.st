"
I test `MRChart`: autoscaling with margins and sticky values, log scales, ticks, the grid, title, legend, the rendering of the patches of histograms and scatters, and the interaction handlers on their patches.
"
Class {
	#name : 'MRChartTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'helpers' }
MRChartTest >> boundsOf: anElement [
	"Answer the bounds of anElement in its parent, its transformation applied."

	^ anElement bounds inParent asRectangle
]

{ #category : 'helpers' }
MRChartTest >> chartWithLegend [

	| chart bars |
	chart := self newChart.
	bars := MRBarPlot positions: #( 1 2 3 ).
	bars
		addSeries: 'Apples' heightValues: #( 3 5 2 );
		addSeries: 'Pears' heightValues: #( 4 1 6 ).
	chart
		addPlotter: bars;
		legend.
	^ chart
]

{ #category : 'tests - tick label angle' }
MRChartTest >> chartWithLongXTickLabels [

	| chart |
	chart := self newChart.
	chart addPlotter: (MRBarPlot new xValues: #( 1 2 3 ) heightValues: #( 20 14 23 )).
	chart xTicks: #( 1 2 3 ) labels: #( 'Product Alpha' 'Product Beta' 'Product Gamma' ).
	^ chart
]

{ #category : 'tests - zero lines' }
MRChartTest >> chartWithNegativeBars [

	| chart bars |
	bars := MRBarPlot positions: #( 1 2 ).
	bars addSeries: 'a' heightValues: #( 3 -2 ).
	chart := MRChart new.
	chart addPlotter: bars.
	^ chart
]

{ #category : 'tests - interaction' }
MRChartTest >> click: aChart atData: aDataPoint [
	"Click aChart, shown in a headless space, at a point given in data coordinates, once it is laid out."

	aChart inNewHeadlessSpaceDo: [ :space |
		space settle.
		aChart eventSimulator clickAt: aChart plotBounds origin + (aChart dataTransform pointFor: aDataPoint) ]
]

{ #category : 'tests - fonts' }
MRChartTest >> fontNamesOf: aTextElement [
	"Answer the names of the font families of the first character of the text of aTextElement."

	^ ((aTextElement text attributesAt: 1)
		   select: [ :each | each isKindOf: BlFontFamilyAttribute ]
		   thenCollect: [ :each | each name ]) asSet
]

{ #category : 'helpers' }
MRChartTest >> legendBoundsOf: aChart [

	aChart forceLayout.
	^ self boundsOf: aChart plotArea legend
]

{ #category : 'tests' }
MRChartTest >> newChart [

	^ MRChart new
		  extent: 400 @ 300;
		  yourself
]

{ #category : 'tests - legend' }
MRChartTest >> testAutomaticLegendStandsBesideNormalizedBars [

	| chart |
	chart := self newChart.
	chart
		addPlotter: MRBarPlot baseMarimekkoMarkets;
		legend.
	self deny: (chart plotArea children includes: chart legendElement).
	self assert: chart legendElement parent equals: chart
]

{ #category : 'tests - legend' }
MRChartTest >> testAutomaticLegendStandsInsideAPlotAreaLeftFree [

	| chart |
	chart := self newChart.
	chart
		addPlotter: MRBarPlot baseMarimekkoMarkets absolute;
		legend.
	self assert: (chart plotArea children includes: chart legendElement)
]

{ #category : 'tests - layout' }
MRChartTest >> testAutomaticMarginsComeBack [

	| chart |
	chart := MRChart new.
	chart margins: (BlInsets all: 3).
	self assert: chart hasFixedMargins.
	chart automaticMargins.
	self deny: chart hasFixedMargins
]

{ #category : 'tests - axis labels' }
MRChartTest >> testAxisLabelsAreEmptyByDefault [

	| chart |
	chart := self newChart.
	self assert: chart xLabel equals: ''.
	self assert: chart yLabel equals: ''
]

{ #category : 'tests - plot area' }
MRChartTest >> testBackgroundColorFillsThePlotArea [

	| chart |
	chart := MRChart new.
	chart backgroundColor: Color yellow.
	self assert: chart plotArea background paint color equals: Color yellow
]

{ #category : 'tests - legend' }
MRChartTest >> testBestLegendAvoidsThePatches [

	| chart legend |
	chart := self newChart.
	chart addPlotter: ((MRScatterPlot xValues: (1 to: 30) asArray yValues: (1 to: 30) asArray)
		 label: 'points';
		 yourself).
	chart
		legend;
		legendLocation: #best;
		extent: 400 @ 300;
		forceLayout.
	legend := chart legendElement.
	self deny: (chart plotArea patches anySatisfy: [ :each |
		 each isVisible and: [ each bounds inParent asRectangle intersects: legend bounds inParent asRectangle ] ])
]

{ #category : 'tests - box plot' }
MRChartTest >> testBoxPlotLimitsAreHalfAUnitAroundThePositions [

	| chart |
	chart := MRChart new.
	chart addPlotter: (MRBoxPlot new
	 values: #( #( 1 2 3 ) #( 4 5 6 ) );
	 yourself).
	self assert: chart dataTransform xLimits equals: #( 0.5 2.5 )
]

{ #category : 'tests - box plot' }
MRChartTest >> testBoxPlotPositionLabels [

	| chart |
	chart := MRChart new.
	(chart addPlotter: (MRBoxPlot values: #( #( 1 2 3 ) #( 4 5 6 ) ))) positionLabels: #( 'A' 'B' ).
	self
		assert: ((chart ticks select: [ :each | each axis = #x ]) collect: [ :each | each label text asString ] as: Array)
		equals: #( 'A' 'B' )
]

{ #category : 'tests - box plot' }
MRChartTest >> testBoxPlotPutsATickAtEachPosition [

	| chart |
	chart := MRChart new.
	chart addPlotter: (MRBoxPlot new
	 values: #( #( 1 2 3 ) #( 4 5 6 ) );
	 yourself).
	self
		assert:
		((chart ticks select: [ :each | each axis = #x ]) collect: [ :each | each location -> each label text asString ] as: Array)
		equals: {
			(1 -> '1').
			(2 -> '2') }
]

{ #category : 'tests - legend' }
MRChartTest >> testCenterRightLegendIsHalfwayDown [

	| chart legend |
	chart := self newChart.
	chart
		addPlotter: MRBarPlot baseMarimekkoMarkets;
		legend;
		legendLocation: #centerRight;
		extent: 500 @ 400;
		forceLayout.
	legend := chart legendElement.
	self assert: (legend bounds inParent center y - (chart plotArea height / 2)) abs < 2
]

{ #category : 'tests' }
MRChartTest >> testChangingTheHistogramUpdatesThePlotArea [

	| chart histogram |
	chart := self newChart.
	histogram := chart addPlotter: (MRHistogramPlot xValues: #( 1 2 3 )).
	histogram binNumber: 3.
	self assert: chart plotArea patches size equals: 3
]

{ #category : 'tests - palette' }
MRChartTest >> testChangingThePaletteRecolorsThePlots [

	| chart palette second |
	palette := MRQualitativePalette set1.
	chart := self newChart.
	chart addPlotter: (MRLinePlot xValues: #( 0 1 ) yValues: #( 0 1 )).
	second := chart addPlotter: (MRLinePlot xValues: #( 0 1 ) yValues: #( 1 2 )).
	chart palette: palette.
	self assert: second linePatch border paint color equals: (palette colorAt: 2)
]

{ #category : 'tests - palette' }
MRChartTest >> testChartPlottersTakeTheColorsOfACubehelixPalette [

	| chart palette |
	palette := MRCubehelixPalette classic resizedTo: 3 lightFrom: 0.2 to: 0.8.
	chart := MRChart new
		         palette: palette;
		         yourself.
	self assert: (chart addPlotter: (MRLinePlot xValues: #( 1 2 ) yValues: #( 1 2 ))) linePatch border paint color equals: (palette colorAt: 1)
]

{ #category : 'tests - plot area' }
MRChartTest >> testDefaultGridColorGivesTheGridLinesTheirGrey [

	| chart grey |
	chart := MRChart new.
	chart
		addPlotter: MRLinePlot instanceSine;
		grid: true.
	grey := chart plotArea gridLines first background paint color.
	chart
		gridColor: Color red;
		defaultGridColor.
	chart plotArea gridLines do: [ :each | self assert: each background paint color equals: grey ]
]

{ #category : 'tests' }
MRChartTest >> testExplicitLimitsReplaceAutoScaling [

	| chart |
	chart := self newChart.
	chart addPlotter: (MRHistogramPlot xValues: #( 1 2 3 )).
	chart xLimits: #( 0 100 ).
	self assert: chart xLimits equals: #( 0 100 )
]

{ #category : 'tests - ticks' }
MRChartTest >> testExplicitTickLabelsAreNeverLeftOut [

	| chart |
	chart := self newChart.
	chart addPlotter: (MRScatterPlot xValues: #( 1 2 ) yValues: #( 1 2 )).
	chart xTicks: (1 to: 2 by: 0.05) asArray labels: ((1 to: 21) collect: [ :each | 'label ' , each printString ]).
	chart extent: 300 @ 300.
	chart forceLayout.
	chart ticks do: [ :each | each axis = #x ifTrue: [ self assert: each showsLabel ] ]
]

{ #category : 'tests - layout' }
MRChartTest >> testFixedMarginsPlaceThePlotArea [

	| chart |
	chart := MRChart new.
	chart extent: 400 @ 300.
	chart addPlotter: (MRLinePlot xValues: #( 1 2 ) yValues: #( 1 1000000 )).
	chart margins: (BlInsets
		 top: 5
		 left: 70
		 bottom: 40
		 right: 8).
	chart asForm.
	self assert: chart plotArea position equals: 70 @ 5.
	self assert: chart plotArea extent equals: 400 - 78 @ (300 - 45)
]

{ #category : 'tests - box plot' }
MRChartTest >> testFixedTicksWinOverTheBoxPlotTicks [

	| chart |
	chart := MRChart new.
	chart addPlotter: (MRBoxPlot new
	 values: #( #( 1 2 3 ) #( 4 5 6 ) );
	 yourself).
	chart xTicks: #( 1 1.5 2 ).
	self assert: ((chart ticks select: [ :each | each axis = #x ]) collect: [ :each | each location ] as: Array) equals: #( 1 1.5 2 )
]

{ #category : 'tests - fonts' }
MRChartTest >> testFontFamilyReachesEveryText [

	| chart |
	chart := self newChart.
	chart addPlotter: ((MRScatterPlot xValues: #( 1 2 ) yValues: #( 1 2 ))
		 label: 'points';
		 yourself).
	chart
		title: 'Title';
		xLabel: 'x';
		legend.
	chart fontFamily: 'Inria Serif'.
	self assert: (self fontNamesOf: chart titleElement) equals: (Set with: 'Inria Serif').
	self assert: (self fontNamesOf: chart xLabelElement) equals: (Set with: 'Inria Serif').
	self assert: (self fontNamesOf: chart ticks first label) equals: (Set with: 'Inria Serif').
	self assert: (self fontNamesOf: chart legendElement children first children second) equals: (Set with: 'Inria Serif')
]

{ #category : 'tests - fonts' }
MRChartTest >> testFontScaleGrowsEveryText [

	| chart |
	chart := self newChart.
	chart fontScale: 2.
	self assert: chart titleFontSize equals: 28.
	self assert: chart axisLabelFontSize equals: 24.
	self assert: chart tickLabelFontSize equals: 22.
	self assert: chart legendFontSize equals: 22
]

{ #category : 'tests - plot area' }
MRChartTest >> testGridColorColorsTheGridLines [

	| chart |
	chart := MRChart new.
	chart
		addPlotter: MRLinePlot instanceSine;
		grid: true;
		gridColor: Color red.
	chart plotArea gridLines do: [ :each | self assert: each background paint color equals: Color red ]
]

{ #category : 'tests - plot area' }
MRChartTest >> testGridColorColorsTheRingsOfAKiviat [

	| kiviat |
	kiviat := MRKiviat new.
	kiviat addRow: #( 1 2 3 4 ).
	kiviat gridColor: Color red.
	kiviat plotArea gridLines do: [ :each | self assert: each border paint color equals: Color red ]
]

{ #category : 'tests - grid' }
MRChartTest >> testGridFalseRemovesTheLines [

	| chart |
	chart := self newChart.
	chart addPlotter: (MRHistogramPlot xValues: #( 1 2 3 )).
	chart
		grid: true;
		grid: false.
	self assert: chart plotArea gridLines isEmpty
]

{ #category : 'tests - grid' }
MRChartTest >> testGridHasOneLinePerTick [

	| chart |
	chart := self newChart.
	chart addPlotter: (MRHistogramPlot xValues: #( 1 2 3 )).
	chart grid: true.
	self
		assert: (chart plotArea gridLines collect: [ :each | each location ] as: Array)
		equals: (chart ticks collect: [ :each | each location ] as: Array)
]

{ #category : 'tests - grid' }
MRChartTest >> testGridIsDrawnBelowBars [

	| chart bars children |
	chart := MRChart new.
	bars := chart addPlotter: MRBarPlot basePenguinMasses.
	chart grid: true.
	children := chart plotArea children asArray.
	self assert:
		(bars patches allSatisfy: [ :each | (children indexOf: each) > (children findLast: [ :line | line isKindOf: MRGridLine ]) ])
]

{ #category : 'tests - plot' }
MRChartTest >> testGridIsDrawnBelowLines [

	| chart line children |
	chart := MRChart new.
	line := chart addPlotter: (MRLinePlot xValues: #( 0 1 ) yValues: #( 0 1 )).
	chart grid: true.
	children := chart plotArea children asArray.
	self assert: (children indexOf: line linePatch) > (children findLast: [ :each | each isKindOf: MRGridLine ])
]

{ #category : 'tests - grid' }
MRChartTest >> testGridIsDrawnBelowScatterPoints [

	| chart scatter children |
	chart := MRChart new.
	scatter := chart addPlotter: (MRScatterPlot xValues: #( 0 1 ) yValues: #( 0 1 )).
	chart grid: true.
	children := chart plotArea children asArray.
	self assert: (children indexOf: scatter patches first) > (children findLast: [ :each | each isKindOf: MRGridLine ])
]

{ #category : 'tests - grid' }
MRChartTest >> testGridLinesCrossThePlotArea [

	| chart |
	chart := self newChart.
	chart addPlotter: (MRHistogramPlot xValues: #( 1 2 3 )).
	chart grid: true.
	chart inNewHeadlessSpaceDo: [ :space |
		space settle.
		self assert: (chart plotArea gridLines detect: [ :each | each axis = #x ]) height equals: chart plotArea height ]
]

{ #category : 'tests - plot area' }
MRChartTest >> testHideFrameRemovesTheEdgeOfThePlotArea [

	| chart |
	chart := MRChart new.
	chart hideFrame.
	self assert: chart plotArea border equals: BlBorder empty
]

{ #category : 'tests - ticks' }
MRChartTest >> testHideTicksHidesTheTicksOfBothAxes [

	| chart |
	chart := self newChart.
	chart hideTicks.
	self assert: chart ticks isEmpty
]

{ #category : 'tests - ticks' }
MRChartTest >> testHideXTicksKeepsTheYTicks [

	| chart |
	chart := self newChart.
	chart hideXTicks.
	self assert: (chart ticks noneSatisfy: [ :each | each axis = #x ]).
	self assert: (chart ticks anySatisfy: [ :each | each axis = #y ])
]

{ #category : 'tests - ticks' }
MRChartTest >> testHideYTicksKeepsTheXTicks [

	| chart |
	chart := self newChart.
	chart hideYTicks.
	self assert: (chart ticks noneSatisfy: [ :each | each axis = #y ]).
	self assert: (chart ticks anySatisfy: [ :each | each axis = #x ])
]

{ #category : 'tests - zero lines' }
MRChartTest >> testHideYZeroLineRemovesIt [

	| chart |
	chart := self chartWithNegativeBars.
	chart
		showYZeroLine;
		hideYZeroLine.
	self assertEmpty: chart plotArea zeroLines
]

{ #category : 'tests' }
MRChartTest >> testHistogramsTakeTheNextCycleColors [

	| chart |
	chart := self newChart.
	chart addPlotter: (MRHistogramPlot xValues: #( 1 2 3 )).
	self assert: (chart addPlotter: (MRHistogramPlot xValues: #( 1 2 3 ))) patches first background paint color equals: (MRPalette default colorAt: 2)
]

{ #category : 'tests - box plot' }
MRChartTest >> testHorizontalBoxPlotPutsTheTicksOnTheYAxis [

	| chart |
	chart := MRChart new.
	(chart addPlotter: (MRBoxPlot new
		  values: #( #( 1 2 3 ) );
		  yourself)) beHorizontal.
	self assert: ((chart ticks select: [ :each | each axis = #y ]) collect: [ :each | each location ] as: Array) equals: #( 1 )
]

{ #category : 'tests' }
MRChartTest >> testHorizontalHistogramsStickToZeroOnX [

	| chart |
	chart := self newChart.
	(chart addPlotter: (MRHistogramPlot xValues: #( 1 1 )))
		binEdges: #( 0 10 );
		beHorizontal.
	self assert: chart xLimits first equals: 0
]

{ #category : 'tests - instances' }
MRChartTest >> testInstanceGroupedBarsAreSideBySide [

	| patches |
	patches := MRChart instanceGroupedBars plotters first patches.
	self assert: (patches first dataBounds corner x closeTo: patches fourth dataBounds origin x)
]

{ #category : 'tests - instances' }
MRChartTest >> testInstanceGroupedBarsHasASeriesPerAttribute [

	self
		assert: (MRChart instanceGroupedBars plotters first series collect: [ :each | each label ] as: Array)
		equals: #( 'Bill Depth' 'Bill Length' 'Flipper Length' )
]

{ #category : 'tests - instances' }
MRChartTest >> testInstanceLinePlotTypeDrawsThreeLinesInFixedLimits [

	| chart |
	chart := MRChart instanceLinePlotType.
	self assert: chart plotters size equals: 3.
	self assert: chart xLimits equals: #( 0 8 )
]

{ #category : 'tests - instances' }
MRChartTest >> testInstanceLineStylesDrawsThreeLinesInTheColorsOfSet1 [

	| chart |
	chart := MRChart instanceLineStyles.
	self assert: chart palette name equals: 'set1'.
	self
		assert: ((chart plotters flatCollect: [ :each | each legendEntries ]) collect: [ :each | each key ] as: Array)
		equals: #( 'linear' 'quadratic' 'cubic' )
]

{ #category : 'tests - instances' }
MRChartTest >> testInstanceStackedBarsStartOnTheTopsOfThePreviousOnes [

	| patches |
	patches := MRChart instanceStackedBars plotters first patches.
	self assert: patches fourth dataBounds origin y equals: patches first dataBounds corner y
]

{ #category : 'tests - legend location' }
MRChartTest >> testLegendInTheLowerLeftCorner [

	| chart bounds |
	chart := self chartWithLegend.
	chart legendLocation: #lowerLeft.
	bounds := self legendBoundsOf: chart.
	self assert: bounds left equals: 6.
	self assert: bounds bottom equals: chart plotArea height - 6
]

{ #category : 'tests - legend location' }
MRChartTest >> testLegendInTheLowerRightCorner [

	| chart bounds |
	chart := self chartWithLegend.
	chart legendLocation: #lowerRight.
	bounds := self legendBoundsOf: chart.
	self assert: bounds corner equals: chart plotArea extent - 6
]

{ #category : 'tests - legend location' }
MRChartTest >> testLegendInTheUpperLeftCorner [

	| chart bounds |
	chart := self chartWithLegend.
	chart legendLocation: #upperLeft.
	bounds := self legendBoundsOf: chart.
	self assert: bounds origin equals: 6 @ 6
]

{ #category : 'tests - legend location' }
MRChartTest >> testLegendIsInTheUpperRightCornerByDefault [

	| chart bounds |
	chart := self chartWithLegend.
	bounds := self legendBoundsOf: chart.
	self assert: bounds top equals: 6.
	self assert: bounds right equals: chart plotArea width - 6
]

{ #category : 'tests - legend' }
MRChartTest >> testLegendLocationIsAutomaticByDefault [

	self assert: self newChart legendLocation equals: #automatic
]

{ #category : 'tests' }
MRChartTest >> testLegendShowsTheLabels [

	| chart |
	chart := self newChart.
	(chart addPlotter: (MRHistogramPlot xValues: #( #( 1 ) #( 2 ) #( 3 ) ))) label: #( 'red' 'tan' 'lime' ).
	chart legend.
	self assert: chart legendElement labels asArray equals: #( 'red' 'tan' 'lime' )
]

{ #category : 'tests' }
MRChartTest >> testLegendSkipsDatasetsWithoutLabel [

	| chart |
	chart := self newChart.
	chart addPlotter: (MRHistogramPlot xValues: #( 1 2 3 )).
	(chart addPlotter: (MRHistogramPlot xValues: #( 1 2 3 ))) label: 'second'.
	chart legend.
	self assert: chart legendElement labels asArray equals: #( 'second' )
]

{ #category : 'tests - errors' }
MRChartTest >> testLimitsOfOneNumberRaisesError [

	self
		should: [ self newChart xLimits: #( 1 ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'Limits are two numbers: the low then the high one' ]
]

{ #category : 'tests' }
MRChartTest >> testLogHistogramPutsTheValueAxisOnALogScale [

	| chart |
	chart := self newChart.
	(chart addPlotter: (MRHistogramPlot xValues: #( 1 2 2 3 3 3 ))) log: true.
	self assert: chart yScale equals: #log.
	self assert: chart yLimits first > 0
]

{ #category : 'tests' }
MRChartTest >> testLogTicksArePowersOfTen [
	"All bars are 100 high: the limits go one decade below and above."

	| chart |
	chart := self newChart.
	(chart addPlotter: (MRHistogramPlot xValues: ((1 to: 1000) collect: [ :each | each \\ 10 ]))) log: true.
	self
		assert: ((chart ticks select: [ :each | each axis = #y ] thenCollect: [ :each | each location ]) as: Array)
		equals: #( 10 100 1000 )
]

{ #category : 'tests - fonts' }
MRChartTest >> testNegativeFontScaleRaisesError [

	self
		should: [ self newChart fontScale: -1 ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'A font scale is a positive number' ]
]

{ #category : 'tests - fonts' }
MRChartTest >> testNegativeFontSizeRaisesError [

	self
		should: [ self newChart legendFontSize: 0 ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'A font size is a positive number' ]
]

{ #category : 'tests - errors' }
MRChartTest >> testNegativeXTickLabelAngleRaisesError [

	self
		should: [ self newChart xTickLabelAngle: -10 ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'A tick label angle is in degrees, from 0 to 90' ]
]

{ #category : 'tests - errors' }
MRChartTest >> testNilTicksRaisesError [

	self should: [ self newChart xTicks: nil ] raise: MessageNotUnderstood
]

{ #category : 'tests - grid' }
MRChartTest >> testNoGridByDefault [

	| chart |
	chart := self newChart.
	chart addPlotter: (MRHistogramPlot xValues: #( 1 2 3 )).
	self assert: chart plotArea gridLines isEmpty
]

{ #category : 'tests' }
MRChartTest >> testNoLegendByDefault [

	| chart |
	chart := self newChart.
	(chart addPlotter: (MRHistogramPlot xValues: #( 1 2 3 ))) label: 'a'.
	self assert: chart legendElement isNil
]

{ #category : 'tests - legend' }
MRChartTest >> testOutsideLegendNarrowsThePlotArea [

	| inside outside |
	inside := self newChart
		          addPlotter: MRBarPlot baseMarimekkoMarkets;
		          legend;
		          legendLocation: #upperRight;
		          yourself.
	outside := self newChart
		           addPlotter: MRBarPlot baseMarimekkoMarkets;
		           legend;
		           legendLocation: #outsideRight;
		           yourself.
	{
		inside.
		outside } do: [ :each |
			each
				extent: 500 @ 400;
				forceLayout ].
	self assert: outside plotBounds width < (inside plotBounds width - 50)
]

{ #category : 'tests - palette' }
MRChartTest >> testPaletteColorsGoOnAfterARecolor [

	| chart palette third |
	palette := MRQualitativePalette set1.
	chart := self newChart.
	chart addPlotter: (MRLinePlot xValues: #( 0 1 ) yValues: #( 0 1 )).
	chart palette: palette.
	chart addPlotter: (MRLinePlot xValues: #( 0 1 ) yValues: #( 1 2 )).
	third := chart addPlotter: (MRLinePlot xValues: #( 0 1 ) yValues: #( 2 3 )).
	self assert: third linePatch border paint color equals: (palette colorAt: 3)
]

{ #category : 'tests - palette' }
MRChartTest >> testPaletteIsTab10ByDefault [

	self assert: self newChart palette name equals: 'tab10'
]

{ #category : 'tests' }
MRChartTest >> testPatchesAreShownInThePlotArea [

	| chart histogram |
	chart := self newChart.
	histogram := chart addPlotter: (MRHistogramPlot xValues: #( 1 2 3 )).
	self assert: (histogram patches allSatisfy: [ :each | each parent == chart plotArea ])
]

{ #category : 'tests - plot' }
MRChartTest >> testPlotAutoScalesOnItsPoints [

	| chart |
	chart := MRChart new.
	chart addPlotter: (MRLinePlot xValues: #( 0 10 ) yValues: #( 0 1 )).
	self assert: chart dataTransform xLimits equals: #( -0.5 10.5 )
]

{ #category : 'tests - palette' }
MRChartTest >> testPlotsTakeTheColorsOfThePalette [

	| chart palette first second |
	palette := MRQualitativePalette set1.
	chart := self newChart.
	chart palette: palette.
	first := chart addPlotter: (MRLinePlot xValues: #( 0 1 ) yValues: #( 0 1 )).
	second := chart addPlotter: (MRLinePlot xValues: #( 0 1 ) yValues: #( 1 2 )).
	self assert: first linePatch border paint color equals: (palette colorAt: 1).
	self assert: second linePatch border paint color equals: (palette colorAt: 2)
]

{ #category : 'tests - plot' }
MRChartTest >> testPlotsTakeTheNextColorsOfTheCycle [

	| chart |
	chart := MRChart new.
	chart addPlotter: (MRLinePlot xValues: #( 0 1 ) yValues: #( 0 1 )).
	self assert: (chart addPlotter: (MRLinePlot xValues: #( 0 1 ) yValues: #( 1 2 ))) linePatch border paint color equals: (MRPalette default colorAt: 2)
]

{ #category : 'tests - ticks' }
MRChartTest >> testReversedLimitsKeepTheTicks [
	"Limits given from the largest to the smallest value turn the axis around."

	| chart |
	chart := self newChart.
	chart addPlotter: (MRLinePlot xValues: #( 0 10 ) yValues: #( 0 10 )).
	chart yLimits: #( 10 0 ).
	self
		assert: ((chart ticks select: [ :each | each axis = #y ]) collect: [ :each | each location ] as: Array)
		equals: #( 0 2 4 6 8 10 )
]

{ #category : 'tests - scatter' }
MRChartTest >> testScatterLimitsHaveFivePercentMarginsOnBothAxes [

	| chart |
	chart := self newChart.
	chart addPlotter: (MRScatterPlot xValues: #( 0 10 ) yValues: #( 0 20 )).
	self assert: chart xLimits equals: #( -0.5 10.5 ).
	self assert: chart yLimits equals: #( -1 21 )
]

{ #category : 'tests - scatter' }
MRChartTest >> testScatterMarkersArePlacedOnTheirPoints [

	| chart scatter |
	chart := self newChart.
	scatter := chart addPlotter: (MRScatterPlot xValues: #( 0 10 ) yValues: #( 0 20 )).
	chart inNewHeadlessSpaceDo: [ :space |
		space settle.
		self assert: scatter patches first bounds center equals: (chart dataTransform pointFor: 0 @ 0) ]
]

{ #category : 'tests - scatter' }
MRChartTest >> testScatterTakesTheNextCycleColor [

	| chart scatter |
	chart := self newChart.
	chart addPlotter: (MRHistogramPlot xValues: #( 1 2 )).
	scatter := chart addPlotter: (MRScatterPlot xValues: #( 1 ) yValues: #( 1 )).
	self assert: scatter patches first background paint color equals: (MRPalette default colorAt: 2)
]

{ #category : 'tests - layout' }
MRChartTest >> testShareXOfTakesTheLimitsOfTheOtherChart [

	| main other |
	main := MRChart new
		        addPlotter: (MRLinePlot xValues: #( 0 10 ) yValues: #( 0 1 ));
		        xLimits: #( -5 20 );
		        yourself.
	other := MRChart new
		         addPlotter: (MRLinePlot xValues: #( 3 4 ) yValues: #( 0 100 ));
		         yourself.
	other shareXOf: main.
	self assert: other xLimits equals: #( -5 20 ).
	self deny: other yLimits = #( -5 20 )
]

{ #category : 'tests - layout' }
MRChartTest >> testShareYOfAnXAxis [
	"The marginal chart on the right of a joint plot takes on its y axis the y limits of the main chart; a chart can also take on one axis the limits of the other axis of another chart."

	| main other |
	main := MRChart new
		        xLimits: #( 1 2 );
		        yLimits: #( 7 9 );
		        yourself.
	other := MRChart new.
	other shareY: #x of: main.
	self assert: other yLimits equals: #( 1 2 )
]

{ #category : 'tests - layout' }
MRChartTest >> testSharedLimitsFollowTheOtherChart [

	| main other |
	main := MRChart new
		        addPlotter: (MRLinePlot xValues: #( 0 10 ) yValues: #( 0 1 ));
		        yourself.
	other := MRChart new.
	other shareXOf: main.
	main xLimits: #( 2 3 ).
	self assert: other xLimits equals: #( 2 3 )
]

{ #category : 'tests - plot area' }
MRChartTest >> testShowFrameDrawsTheEdgeOfThePlotArea [

	| chart |
	chart := MRChart new.
	chart
		hideFrame;
		showFrame.
	self assert: chart plotArea border paint color equals: Color black
]

{ #category : 'tests - ticks' }
MRChartTest >> testShowTicksGivesBackTheFixedTicks [

	| chart |
	chart := self newChart.
	chart
		xTicks: #( 1 2 ) labels: #( 'one' 'two' );
		hideTicks;
		showTicks.
	self assert: (self tickLabelsOf: chart on: #x) equals: {
			(1 -> 'one').
			(2 -> 'two') }
]

{ #category : 'tests - ticks' }
MRChartTest >> testShowXTicksShowsOnlyTheXAxis [

	| chart |
	chart := self newChart.
	chart
		hideTicks;
		showXTicks.
	self assert: (chart ticks allSatisfy: [ :each | each axis = #x ]).
	self assert: chart ticks isNotEmpty
]

{ #category : 'tests - zero lines' }
MRChartTest >> testShowXZeroLineDrawsAVerticalLineAtZero [

	| chart |
	chart := MRChart new.
	chart addPlotter: (MRLinePlot xValues: #( -1 2 ) yValues: #( 1 2 )).
	chart showXZeroLine.
	self assert: (chart plotArea zeroLines collect: [ :each | each axis ] as: Array) equals: #( #x )
]

{ #category : 'tests - ticks' }
MRChartTest >> testShowYTicksShowsOnlyTheYAxis [

	| chart |
	chart := self newChart.
	chart
		hideTicks;
		showYTicks.
	self assert: (chart ticks allSatisfy: [ :each | each axis = #y ]).
	self assert: chart ticks isNotEmpty
]

{ #category : 'tests - zero lines' }
MRChartTest >> testShowYZeroLineDrawsAHorizontalLineAtZero [

	| chart line |
	chart := self chartWithNegativeBars.
	chart showYZeroLine.
	self assert: chart plotArea zeroLines size equals: 1.
	line := chart plotArea zeroLines first.
	self assert: line axis equals: #y.
	self assert: line location equals: 0
]

{ #category : 'tests' }
MRChartTest >> testStepIsDrawnAsAnOutline [
	"The outline of an unfilled step goes up at the left edge; inside, the plot stays white."

	| chart form |
	chart := self newChart.
	(chart addPlotter: (MRHistogramPlot xValues: #( 1 1 1 3 )))
		binEdges: #( 0 2 4 );
		displayedAsOutlines;
		color: Color red.
	form := chart asForm.
	self assert: (form colorAt: (chart plotBounds origin + (chart dataTransform pointFor: 1 @ 1.5)) rounded) equals: Color white.
	self assert: (form colorAt: (chart plotBounds origin + (chart dataTransform pointFor: 0 @ 1.5)) rounded) red > 0.8
]

{ #category : 'tests' }
MRChartTest >> testTickCountsAreSettingsNotDerivedFromTheSize [

	| chart |
	chart := self newChart.
	self assert: chart xTickCount equals: 6.
	self assert: chart yTickCount equals: 8
]

{ #category : 'tests' }
MRChartTest >> testTickFormatterGivesTheLabels [

	| chart |
	chart := self newChart.
	(chart addPlotter: (MRHistogramPlot xValues: #( 1 2 3 ))) normalizedAsDensity.
	chart yTickFormatter: [ :value | (value * 100) rounded printString , '%' ].
	self assert: (chart ticks detect: [ :each | each axis = #y ]) label text asString equals: '0%'
]

{ #category : 'tests - ticks' }
MRChartTest >> testTickFormatterLabelsTheFixedTicks [

	| chart |
	chart := self newChart.
	chart
		xTicks: #( 1 2 );
		xTickFormatter: [ :each | each printString , ' %' ].
	self assert: (self tickLabelsOf: chart on: #x) equals: {
			(1 -> '1 %').
			(2 -> '2 %') }
]

{ #category : 'tests - tick label style' }
MRChartTest >> testTickLabelColor [

	| chart gray |
	gray := Color gray: 0.4.
	chart := self chartWithLongXTickLabels.
	chart tickLabelColor: gray.
	(self tickLabelAttributesOf: chart) do: [ :each |
		self
			assert:
				(each select: [ :attribute | attribute isKindOf: BlTextForegroundAttribute ] thenCollect: [ :attribute | attribute paint ])
					asArray
			equals: { gray } ]
]

{ #category : 'tests - tick label style' }
MRChartTest >> testTickLabelColorIsBlackByDefault [

	self assert: self newChart tickLabelColor equals: Color black
]

{ #category : 'tests - tick label style' }
MRChartTest >> testTickLabelFontSize [

	| chart |
	chart := self chartWithLongXTickLabels.
	chart tickLabelFontSize: 14.
	(self tickLabelAttributesOf: chart) do: [ :each |
		self
			assert:
			(each select: [ :attribute | attribute isKindOf: BlFontSizeAttribute ] thenCollect: [ :attribute | attribute size ]) asArray
			equals: #( 14 ) ]
]

{ #category : 'tests - tick label style' }
MRChartTest >> testTickLabelFontSizeIsElevenByDefault [

	self assert: self newChart tickLabelFontSize equals: 11
]

{ #category : 'tests' }
MRChartTest >> testTicksAreInsideTheLimits [

	| chart |
	chart := self newChart.
	chart addPlotter: (MRHistogramPlot xValues: #( 1 2 3 7 )).
	self assert: (chart ticks allSatisfy: [ :each |
		 | limits |
		 limits := each axis = #x
			           ifTrue: [ chart xLimits ]
			           ifFalse: [ chart yLimits ].
		 each location between: limits first and: limits last ])
]

{ #category : 'tests - errors' }
MRChartTest >> testTicksLabelsOfAnotherSizeRaisesError [

	self
		should: [ self newChart yTicks: #( 1 2 ) labels: #( 'one' ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'There must be one label per tick location' ]
]

{ #category : 'tests' }
MRChartTest >> testTitle [

	| chart |
	chart := self newChart.
	chart title: 'stepfilled'.
	self assert: chart title equals: 'stepfilled'
]

{ #category : 'tests - fonts' }
MRChartTest >> testTitleFontSizeKeepsTheTitle [

	| chart |
	chart := self newChart.
	chart title: 'Sales'.
	chart titleFontSize: 20.
	self assert: chart title equals: 'Sales'.
	self assert: chart titleFontSize equals: 20
]

{ #category : 'tests - tick label angle' }
MRChartTest >> testTurnedXTickLabelsAreBelowThePlot [

	| chart |
	chart := self chartWithLongXTickLabels.
	chart xTickLabelAngle: 45.
	chart forceLayout.
	(self tickLabelBoundsOn: #x of: chart) do: [ :each | self assert: each top > chart plotBounds bottom ]
]

{ #category : 'tests - tick label angle' }
MRChartTest >> testTurnedXTickLabelsAreTallerThanWide [

	| chart |
	chart := self chartWithLongXTickLabels.
	chart xTickLabelAngle: 60.
	chart forceLayout.
	(self tickLabelBoundsOn: #x of: chart) do: [ :each | self assert: each height > each width ]
]

{ #category : 'tests - tick label angle' }
MRChartTest >> testTurnedXTickLabelsEndAtTheirTick [

	| chart |
	chart := self chartWithLongXTickLabels.
	chart xTickLabelAngle: 45.
	chart forceLayout.
	chart ticks
		select: [ :each | each axis = #x ]
		thenDo: [ :each | self assert: ((self boundsOf: each label) right - (self boundsOf: each mark) center x) abs < 10 ]
]

{ #category : 'tests - tick label angle' }
MRChartTest >> testTurnedXTickLabelsMakeRoomBelowThePlot [

	| chart bottom |
	chart := self chartWithLongXTickLabels.
	chart forceLayout.
	bottom := chart plotBounds bottom.
	chart xTickLabelAngle: 45.
	chart forceLayout.
	self assert: chart plotBounds bottom < bottom.
	(self tickLabelBoundsOn: #x of: chart) do: [ :each | self assert: each bottom <= chart height ]
]

{ #category : 'tests - errors' }
MRChartTest >> testUnknownLegendLocationRaisesError [

	self
		should: [ self newChart legendLocation: #middle ]
		raise: Error
		withExceptionDo: [ :error |
		self assert: error messageText equals: 'A legend location is one of automatic upperRight upperLeft lowerLeft lowerRight centerRight centerLeft lowerCenter upperCenter center best outsideRight' ]
]

{ #category : 'tests - ticks' }
MRChartTest >> testUnturnedXTickLabelsAreCenteredOnTheirTick [

	| chart |
	chart := self chartWithLongXTickLabels.
	chart forceLayout.
	chart ticks
		select: [ :each | each axis = #x ]
		thenDo: [ :each | self assert: ((self boundsOf: each label) center x - (self boundsOf: each mark) center x) abs < 1 ]
]

{ #category : 'tests - interaction' }
MRChartTest >> testWhenPatchDoReceivesTheClickedBar [

	| chart histogram clicked |
	clicked := nil.
	chart := self newChart.
	histogram := chart addPlotter: (MRHistogramPlot xValues: #( 1 1 1 3 )).
	histogram
		binEdges: #( 0 2 4 );
		whenPatch: BlClickEvent do: [ :event :patch | clicked := patch ].
	self click: chart atData: 3 @ 0.5.
	self assert: clicked identicalTo: histogram patches second
]

{ #category : 'tests - scatter' }
MRChartTest >> testWhenPatchDoReceivesTheClickedMarker [

	| chart scatter clicked |
	clicked := nil.
	chart := self newChart.
	scatter := chart addPlotter: (MRScatterPlot xValues: #( 0 5 10 ) yValues: #( 0 5 10 )).
	scatter
		markerSize: 20;
		whenPatch: BlClickEvent do: [ :event :patch | clicked := patch ].
	self click: chart atData: 5 @ 5.
	self assert: clicked index equals: 2
]

{ #category : 'tests - interaction' }
MRChartTest >> testWhenPatchDoSurvivesARebuild [

	| chart histogram clicked |
	clicked := nil.
	chart := self newChart.
	histogram := chart addPlotter: (MRHistogramPlot xValues: #( 1 1 1 3 )).
	histogram whenPatch: BlClickEvent do: [ :event :patch | clicked := patch ].
	histogram binEdges: #( 0 2 4 ).
	self click: chart atData: 1 @ 0.5.
	self assert: clicked identicalTo: histogram patches first
]

{ #category : 'tests - ticks' }
MRChartTest >> testWideChartKeepsEveryTickLabel [

	| chart |
	chart := MRBarPlotPlotlyExamples exampleColoredAndStyled charts first.
	chart extent: 1600 @ 400.
	chart forceLayout.
	chart ticks do: [ :each | each axis = #x ifTrue: [ self assert: each showsLabel ] ]
]

{ #category : 'tests - axis labels' }
MRChartTest >> testXLabel [

	| chart |
	chart := self newChart.
	chart xLabel: 'Body mass (g)'.
	self assert: chart xLabel equals: 'Body mass (g)'
]

{ #category : 'tests - axis labels' }
MRChartTest >> testXLabelIsBelowTheTickLabels [

	| chart labels |
	chart := self chartWithNegativeBars.
	chart xLabel: 'Fruit'.
	chart forceLayout.
	labels := self tickLabelBoundsOn: #x of: chart.
	self assert: (self boundsOf: chart xLabelElement) top >= (labels inject: 0 into: [ :max :each | max max: each bottom ])
]

{ #category : 'tests - axis labels' }
MRChartTest >> testXLabelMakesRoomBelowThePlot [

	| chart bottom |
	chart := self chartWithNegativeBars.
	chart forceLayout.
	bottom := chart plotBounds bottom.
	chart xLabel: 'Fruit'.
	chart forceLayout.
	self assert: chart plotBounds bottom < bottom
]

{ #category : 'tests' }
MRChartTest >> testXLimitsHaveFivePercentMargins [

	| chart |
	chart := self newChart.
	(chart addPlotter: (MRHistogramPlot xValues: #( 1 ))) binEdges: #( 0 10 ).
	self assert: chart xLimits equals: #( -0.5 10.5 )
]

{ #category : 'tests - tick label angle' }
MRChartTest >> testXTickLabelAngle [

	| chart |
	chart := self newChart.
	chart xTickLabelAngle: 45.
	self assert: chart xTickLabelAngle equals: 45
]

{ #category : 'tests - errors' }
MRChartTest >> testXTickLabelAngleAboveRightAngleRaisesError [

	self
		should: [ self newChart xTickLabelAngle: 120 ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'A tick label angle is in degrees, from 0 to 90' ]
]

{ #category : 'tests - tick label angle' }
MRChartTest >> testXTickLabelAngleIsZeroByDefault [

	self assert: self newChart xTickLabelAngle equals: 0
]

{ #category : 'tests - ticks' }
MRChartTest >> testXTickLabelsDoNotOverlap [

	| chart labels |
	chart := MRBarPlotPlotlyExamples exampleColoredAndStyled charts first.
	chart extent: 600 @ 400.
	chart forceLayout.
	labels := chart ticks
		          select: [ :each | each axis = #x and: [ each showsLabel ] ]
		          thenCollect: [ :each | self boundsOf: each label ].
	self assert: labels size > 4.
	labels overlappingPairsDo: [ :a :b | self assert: a right <= b left ]
]

{ #category : 'tests - ticks' }
MRChartTest >> testXTickLabelsFollowTheLimits [

	| chart |
	chart := self newChart.
	chart
		xTickLabels: #( 'start' 'end' );
		xLimits: #( 2 4 ).
	self assert: (self tickLabelsOf: chart on: #x) equals: {
			(2 -> 'start').
			(4 -> 'end') }
]

{ #category : 'tests - plot' }
MRChartTest >> testXTicksAreTheGivenLocations [

	| chart |
	chart := MRChart new.
	chart addPlotter: (MRLinePlot xValues: #( 0 10 ) yValues: #( 0 10 )).
	chart xTicks: (1 to: 7).
	self
		assert: ((chart ticks select: [ :each | each axis = #x ]) collect: [ :each | each location ] as: Array)
		equals: #( 1 2 3 4 5 6 7 )
]

{ #category : 'tests - ticks' }
MRChartTest >> testXTicksLabelsPlacesEachLabelAtItsNumber [

	| chart |
	chart := self newChart.
	chart xTicks: #( 1 2 ) labels: #( 'one' 'two' ).
	self assert: (self tickLabelsOf: chart on: #x) equals: {
			(1 -> 'one').
			(2 -> 'two') }
]

{ #category : 'tests - axis labels' }
MRChartTest >> testYLabel [

	| chart |
	chart := self newChart.
	chart yLabel: 'Count'.
	self assert: chart yLabel equals: 'Count'
]

{ #category : 'tests - axis labels' }
MRChartTest >> testYLabelIsLeftOfTheTickLabels [

	| chart labels |
	chart := self chartWithNegativeBars.
	chart yLabel: 'Amount'.
	chart forceLayout.
	labels := self tickLabelBoundsOn: #y of: chart.
	self assert: (self boundsOf: chart yLabelElement) right <= (labels inject: chart width into: [ :min :each | min min: each left ])
]

{ #category : 'tests - axis labels' }
MRChartTest >> testYLabelIsVertical [

	| chart bounds |
	chart := self chartWithNegativeBars.
	chart yLabel: 'Amount'.
	chart forceLayout.
	bounds := self boundsOf: chart yLabelElement.
	self assert: bounds height > bounds width
]

{ #category : 'tests - axis labels' }
MRChartTest >> testYLabelMakesRoomLeftOfThePlot [

	| chart left |
	chart := self chartWithNegativeBars.
	chart forceLayout.
	left := chart plotBounds left.
	chart yLabel: 'Amount'.
	chart forceLayout.
	self assert: chart plotBounds left > left
]

{ #category : 'tests' }
MRChartTest >> testYLimitsStickToZero [

	| chart |
	chart := self newChart.
	(chart addPlotter: (MRHistogramPlot xValues: #( 1 1 ))) binEdges: #( 0 10 ).
	self assert: chart yLimits first equals: 0.
	self assert: chart yLimits last closeTo: 2.1
]

{ #category : 'tests - ticks' }
MRChartTest >> testYTickLabelsSpreadFromTheLowToTheHighLimit [

	| chart |
	chart := self newChart.
	chart
		yLimits: #( 0 9 );
		yTickLabels: #( 'low' 'middle' 'high' ).
	self assert: (self tickLabelsOf: chart on: #y) equals: {
			(0 -> 'low').
			(9 / 2 -> 'middle').
			(9 -> 'high') }
]

{ #category : 'tests - plot' }
MRChartTest >> testYTicksAreTheGivenLocations [

	| chart |
	chart := MRChart new.
	chart addPlotter: (MRLinePlot xValues: #( 0 10 ) yValues: #( 0 10 )).
	chart yTicks: #( 2 4 ).
	self
		assert: ((chart ticks select: [ :each | each axis = #y ]) collect: [ :each | each label text asString ] as: Array)
		equals: #( '2' '4' )
]

{ #category : 'tests - ticks' }
MRChartTest >> testYTicksLabelsPlacesEachLabelAtItsNumber [

	| chart |
	chart := self newChart.
	chart yTicks: #( 0 5 10 ) labels: #( 'low' 'middle' 'high' ).
	self assert: (self tickLabelsOf: chart on: #y) equals: {
			(0 -> 'low').
			(5 -> 'middle').
			(10 -> 'high') }
]

{ #category : 'tests - zero lines' }
MRChartTest >> testZeroLineIsDrawnAboveThePatches [

	| chart children |
	chart := self chartWithNegativeBars.
	chart showYZeroLine.
	children := chart plotArea children asArray.
	self assert: (children indexOf: chart plotArea zeroLines first) > (children indexOf: chart plotArea patches last)
]

{ #category : 'tests - zero lines' }
MRChartTest >> testZeroLineOutsideTheLimitsIsNotDrawn [

	| chart |
	chart := self chartWithNegativeBars.
	chart
		yLimits: #( 1 5 );
		showYZeroLine.
	self assertEmpty: chart plotArea zeroLines
]

{ #category : 'tests - zero lines' }
MRChartTest >> testZeroLinesAreHiddenByDefault [

	self assertEmpty: self chartWithNegativeBars plotArea zeroLines
]

{ #category : 'tests - errors' }
MRChartTest >> testZeroTickLabelFontSizeRaisesError [

	self
		should: [ self newChart tickLabelFontSize: 0 ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'A font size is a positive number' ]
]

{ #category : 'helpers' }
MRChartTest >> tickLabelAttributesOf: aChart [

	^ aChart ticks collect: [ :each | each label text attributesAt: 1 ]
]

{ #category : 'helpers' }
MRChartTest >> tickLabelBoundsOn: anAxis of: aChart [

	^ aChart ticks select: [ :each | each axis = anAxis ] thenCollect: [ :each | self boundsOf: each label ]
]

{ #category : 'tests - ticks' }
MRChartTest >> tickLabelsOf: aChart on: anAxis [
	"Answer the location -> label of each tick of aChart on anAxis."

	^ (aChart ticks select: [ :each | each axis = anAxis ]) collect: [ :each | each location -> each label text asString ] as: Array
]
