"
I check `MRFillBetweenPlot`, as `MRFillBetweenPlot class>>xValues:y1Values:y2Values:` and `MRFillBetweenPlot class>>yValues:x1Values:x2Values:` create it: the vertices of the polygons (including the regions selected by where, the interpolated crossings and the three step styles), the broadcasting of single values, horizontal fills, colors and outlines, the legend entry, the colors of the palette, and the sample instances.

## Implementation Notes

- My fixture fills between y1 = 1, 3, 2, 4 and 0 at x = 0, 1, 2, 3. Fractions keep the expected vertices exact.
- The fill is not in a figure: the polygons are checked in data coordinates and styles, not in pixels.
"
Class {
	#name : 'MRFillBetweenPlotTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRFillBetweenPlotTest >> crossing [
	"The curves of the gallery 'Selectively filling horizontal regions': y1 = 0.8, 0.8, 0.2, 0.2 and y2 = 0, 0, 1, 1 cross between x = 1 and 2."

	^ MRFillBetweenPlot new
		  xValues: #( 0 1 2 3 ) y1Values: {
			  (4 / 5).
			  (4 / 5).
			  (1 / 5).
			  (1 / 5) }
		  y2Values: #( 0 0 1 1 );
		  where: #( true true false false );
		  yourself
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> fill [
	"The area between y1 = 1, 3, 2, 4 and 0, at x = 0, 1, 2, 3."

	^ MRFillBetweenPlot new
		  xValues: #( 0 1 2 3 ) y1Values: #( 1 3 2 4 ) y2Values: 0;
		  yourself
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> steps: aSelector [

	^ (MRFillBetweenPlot new
		   xValues: #( 0 1 2 ) y1Values: #( 1 2 3 ) y2Values: 0;
		   perform: aSelector;
		   yourself) patches first dataVertices
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testAlphaMakesTheFillTransparent [

	self assert: ((self fill
		  alpha: 0.3;
		  yourself) patches first background paint color alpha closeTo: 0.3 precision: 0.01)
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testBeVerticalAfterBeHorizontalFillsVertically [

	self deny: (self fill
		 beHorizontal;
		 beVertical;
		 isHorizontal)
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testColorSetsTheFillAndTheOutline [

	| polygon |
	polygon := (self fill color: (MRPalette default colorAt: 4);
		            yourself) patches first.
	self assert: polygon background paint color equals: (MRPalette default colorAt: 4).
	self assert: polygon border paint color equals: (MRPalette default colorAt: 4)
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testDisplayedAsOutlinesDrawsOnlyTheOutlineInTheCycleColor [

	| chart fill polygon |
	chart := MRChart new.
	fill := chart addPlotter: ((MRFillBetweenPlot xValues: #( 0 1 2 ) y1Values: #( 1 2 3 ))
		         displayedAsOutlines;
		         yourself).
	polygon := fill patches first.
	self deny: fill isFilled.
	self assert: polygon background paint color isTransparent.
	self assert: polygon border paint color equals: (MRPalette default colorAt: 1)
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testEdgeAlphaMakesOnlyTheOutlineTransparent [

	| fill polygon |
	fill := (MRFillBetweenPlot xValues: #( 0 1 2 ) y1Values: #( 1 2 3 ))
		        color: Color red;
		        alpha: 0.2;
		        edgeAlpha: 1;
		        yourself.
	polygon := fill patches first.
	self assert: (polygon background paint color alpha closeTo: 0.2 precision: 0.01).
	self assert: polygon border paint color alpha equals: 1
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testEdgeColorAndLineWidthOutlineTheFill [

	| polygon |
	polygon := (self fill edgeColor: Color black;
		            lineWidth: 2;
		            yourself) patches first.
	self assert: polygon border paint color equals: Color black.
	self assert: (polygon border width closeTo: 2 * MRPlotter pixelsPerPoint)
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testFaceColorSetsOnlyTheFill [

	| polygon |
	polygon := (self fill faceColor: (MRPalette default colorAt: 4);
		            yourself) patches first.
	self assert: polygon background paint color equals: (MRPalette default colorAt: 4).
	self assert: polygon border width equals: 0
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testFillHasNoOutlineByDefault [

	self assert: self fill patches first border width equals: 0
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testFillTakesTheNextColorOfTheCycle [

	| chart |
	chart := MRChart new.
	chart addPlotter: (MRLinePlot xValues: #( 0 1 ) yValues: #( 0 1 )).
	self assert: (chart addPlotter: (MRFillBetweenPlot xValues: #( 0 1 ) y1Values: #( 1 2 ))) patches first background paint color equals: (MRPalette default colorAt: 2)
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testHandlersAreKeptWhenTheFillIsRebuilt [

	| fill clicked |
	fill := self fill.
	clicked := nil.
	fill whenPatch: BlClickEvent do: [ :event :polygon | clicked := polygon ].
	fill color: (MRPalette default colorAt: 4).
	BlEvent fireEvent: BlClickEvent new target: fill patches first.
	self assert: clicked identicalTo: fill patches first
]

{ #category : 'tests - instances' }
MRFillBetweenPlotTest >> testHorizontalInstancesAreHorizontal [

	self
		assert: ({
			 MRFillBetweenPlot instanceHorizontalFromZero.
			 MRFillBetweenPlot instanceHorizontalToOne.
			 MRFillBetweenPlot instanceHorizontalBetweenTwoCurves } collect: [ :each | each isHorizontal ] as: Set)
		equals: (Set with: true)
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testHorizontalSwapsTheCoordinates [

	self
		assert: (MRFillBetweenPlot new
			 xValues: #( 0 1 ) y1Values: #( 2 3 ) y2Values: 0;
			 beHorizontal;
			 yourself) patches first dataVertices
		equals: {
			(0 @ 0).
			(2 @ 0).
			(3 @ 1).
			(0 @ 1).
			(0 @ 1).
			(0 @ 0) }
]

{ #category : 'tests - instances' }
MRFillBetweenPlotTest >> testHumpInstancesHaveOnePolygonPerHump [

	self assert: MRFillBetweenPlot instancePositiveHumps patches size equals: 2
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testInterpolateEndsTheRegionWhereTheCurvesCross [

	self
		assert: (self crossing
			 interpolate: true;
			 yourself) patches first dataVertices
		equals: {
			(0 @ (4 / 5)).
			(0 @ (4 / 5)).
			(1 @ (4 / 5)).
			(3 / 2 @ (1 / 2)).
			(1 @ 0).
			(0 @ 0) }
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testInterpolateStartsTheRegionWhereTheCurvesCross [

	self
		assert: (self crossing
			 where: #( false false true true );
			 interpolate: true;
			 yourself) patches first dataVertices
		equals: {
			(3 / 2 @ (1 / 2)).
			(2 @ (1 / 5)).
			(3 @ (1 / 5)).
			(3 @ (1 / 5)).
			(3 @ 1).
			(2 @ 1) }
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testLabelGivesALegendEntry [

	self
		assert: ((self fill
			  label: 'area';
			  yourself) legendEntries collect: [ :each | each key ] as: Array)
		equals: #( 'area' )
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testLineStyleDashesTheOutline [

	| fill |
	fill := MRFillBetweenPlot xValues: #( 0 1 2 ) y1Values: #( 1 2 3 ).
	fill
		edgeColor: Color black;
		lineStyleDashed.
	self assert: fill patches first border style dashArray notEmpty
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testLineWidthZeroRemovesTheOutline [

	self
		assert: (self fill color: (MRPalette default colorAt: 4);
			 lineWidth: 0;
			 yourself) patches first border width
		equals: 0
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testNoLabelGivesNoLegendEntry [

	self assert: self fill legendEntries isEmpty
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testNoStepsJoinsThePointsByStraightLines [

	self assert: ((MRFillBetweenPlot new
		   xValues: #( 0 1 2 ) y1Values: #( 1 2 3 ) y2Values: 0;
		   stepsAfter;
		   noSteps;
		   yourself) patches first dataVertices) equals: {
		(0 @ 0). (0 @ 1). (1 @ 2). (2 @ 3). (2 @ 0). (2 @ 0). (1 @ 0). (0 @ 0) }
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testOneRegionByDefault [

	self assert: self fill patches size equals: 1
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testPolygonGoesAlongY1AndBackAlongY2 [

	self assert: self fill patches first dataVertices equals: {
		(0 @ 0).
		(0 @ 1).
		(1 @ 3).
		(2 @ 2).
		(3 @ 4).
		(3 @ 0).
		(3 @ 0).
		(2 @ 0).
		(1 @ 0).
		(0 @ 0) }
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testPolygonsAreClosed [

	self assert: self fill patches first isClosed
]

{ #category : 'tests - instances' }
MRFillBetweenPlotTest >> testSelectiveInstancesFillOneRegionEach [

	self assert: MRFillBetweenPlot instanceWhereFirstIsHigher patches size equals: 1.
	self assert: MRFillBetweenPlot instanceWhereFirstIsLower patches size equals: 1
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testStepsAfterHoldEachValueAfterItsX [

	self assert: (self steps: #stepsAfter) equals: {
		(0 @ 0).
		(0 @ 1).
		(1 @ 1).
		(1 @ 2).
		(2 @ 2).
		(2 @ 3).
		(2 @ 0).
		(2 @ 0).
		(2 @ 0).
		(1 @ 0).
		(1 @ 0).
		(0 @ 0) }
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testStepsBeforeHoldEachValueBeforeItsX [

	self assert: (self steps: #stepsBefore) equals: {
		(0 @ 0).
		(0 @ 1).
		(0 @ 2).
		(1 @ 2).
		(1 @ 3).
		(2 @ 3).
		(2 @ 0).
		(2 @ 0).
		(1 @ 0).
		(1 @ 0).
		(0 @ 0).
		(0 @ 0) }
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testStepsMiddleChangeHalfwayBetweenTheXs [

	self assert: (self steps: #stepsMiddle) equals: {
		(0 @ 0).
		(0 @ 1).
		(1 / 2 @ 1).
		(1 / 2 @ 2).
		(3 / 2 @ 2).
		(3 / 2 @ 3).
		(2 @ 3).
		(2 @ 0).
		(2 @ 0).
		(3 / 2 @ 0).
		(3 / 2 @ 0).
		(1 / 2 @ 0).
		(1 / 2 @ 0).
		(0 @ 0) }
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testWhereFalseEverywhereFillsNothing [

	self assert: (self fill
		 where: #( false false false false );
		 yourself) patches isEmpty
]

{ #category : 'tests - errors' }
MRFillBetweenPlotTest >> testWhereOfAnotherSizeRaisesError [

	self should: [ self fill where: #( true false ) ] raise: Error
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testWhereSplitsTheFillIntoRegions [

	| patches |
	patches := (self fill
		            where: #( true true false true );
		            yourself) patches.
	self assert: patches size equals: 2.
	self assert: patches second dataVertices equals: {
		(3 @ 0).
		(3 @ 4).
		(3 @ 0).
		(3 @ 0) }
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testWithoutEdgeAlphaTheOutlineTakesTheAlpha [

	| fill |
	fill := (MRFillBetweenPlot xValues: #( 0 1 2 ) y1Values: #( 1 2 3 ))
		        color: Color red;
		        alpha: 0.5;
		        yourself.
	self assert: (fill patches first border paint color alpha closeTo: 0.5 precision: 0.01)
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testWithoutInterpolationARegionEndsOnItsLastSelectedX [

	self assert: self crossing patches first dataVertices equals: {
		(0 @ 0).
		(0 @ (4 / 5)).
		(1 @ (4 / 5)).
		(1 @ 0).
		(1 @ 0).
		(0 @ 0) }
]

{ #category : 'tests - data' }
MRFillBetweenPlotTest >> testXValuesY1ValuesFillsDownToZero [

	| fill |
	fill := MRFillBetweenPlot xValues: #( 1 2 ) y1Values: #( 3 4 ).
	self assert: fill xValues equals: #( 1 2 ).
	self assert: fill y1Values equals: #( 3 4 ).
	self assert: fill y2Values equals: 0
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testXValuesY1ValuesInAChartFillDownToZero [

	| chart fill |
	chart := MRChart new.
	fill := chart addPlotter: (MRFillBetweenPlot xValues: #( 0 1 ) y1Values: #( 2 3 )).
	self assert: (chart plotters includes: fill).
	self assert: fill patches first dataVertices first equals: 0 @ 0
]

{ #category : 'tests - data' }
MRFillBetweenPlotTest >> testXValuesY1ValuesY2ValuesKeepsBothCurves [

	| fill |
	fill := MRFillBetweenPlot xValues: #( 1 2 ) y1Values: #( 3 4 ) y2Values: #( 0 1 ).
	self assert: fill y2Values equals: #( 0 1 ).
	self deny: fill isHorizontal
]

{ #category : 'tests - errors' }
MRFillBetweenPlotTest >> testY1OfAnotherSizeRaisesError [

	self should: [ MRFillBetweenPlot new xValues: #( 0 1 2 ) y1Values: #( 1 2 ) y2Values: 0 ] raise: Error
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testY2CanBeACurve [

	self
		assert: (MRFillBetweenPlot new
			 xValues: #( 0 1 ) y1Values: #( 2 3 ) y2Values: #( 1 -1 );
			 yourself) patches first dataVertices
		equals: {
			(0 @ 1).
			(0 @ 2).
			(1 @ 3).
			(1 @ -1).
			(1 @ -1).
			(0 @ 1) }
]

{ #category : 'tests - data' }
MRFillBetweenPlotTest >> testYValuesX1ValuesX2ValuesIsHorizontal [

	| fill |
	fill := MRFillBetweenPlot yValues: #( 1 2 ) x1Values: #( 3 4 ) x2Values: 0.
	self assert: fill isHorizontal.
	self assert: fill xValues equals: #( 1 2 )
]

{ #category : 'tests - instances' }
MRFillBetweenPlotTest >> testYX1FillsHorizontallyFromZero [

	| fill |
	fill := MRFillBetweenPlot yValues: #( 0 1 ) x1Values: #( 2 3 ).
	self assert: fill isHorizontal.
	self assert: (fill patches first dataVertices includes: 0 @ 0)
]

{ #category : 'tests' }
MRFillBetweenPlotTest >> testYX1X2FillsHorizontally [

	| fill |
	fill := MRChart new addPlotter: (MRFillBetweenPlot yValues: #( 0 1 ) x1Values: 0 x2Values: #( 2 3 )).
	self assert: fill isHorizontal.
	self assert: fill patches first dataVertices second equals: 0 @ 0.
	self assert: fill patches first dataVertices fourth equals: 3 @ 1
]
