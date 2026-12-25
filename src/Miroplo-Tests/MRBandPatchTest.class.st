"
I test `MRBandPatch`: its range on its axis, the limits it spans on the other one, and the values it gives autoscaling (with `MRPatch>>dataValuesOn:` for a rectangle). Its use by `MRDotIntervalPlot` is tested in `MRDotIntervalPlotTest`.
"
Class {
	#name : 'MRBandPatchTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRBandPatchTest >> testBandGivesOnlyItsRangeOnItsAxis [

	| band |
	band := MRBandPatch axis: #y from: 1.5 to: 2.5.
	self assert: (band dataValuesOn: #y) equals: #( 1.5 2.5 ).
	self assertEmpty: (band dataValuesOn: #x)
]

{ #category : 'tests' }
MRBandPatchTest >> testHorizontalBandSpansTheXLimits [

	| transform |
	transform := MRDataTransform new
		             xLimits: #( -3 8 );
		             yLimits: #( 0 5 );
		             yourself.
	self assert: ((MRBandPatch axis: #y from: 1.5 to: 2.5) dataBoundsWith: transform) equals: (-3 @ 1.5 corner: 8 @ 2.5)
]

{ #category : 'tests' }
MRBandPatchTest >> testRectanglePatchGivesTheSidesOfItsBounds [

	| patch |
	patch := MRRectanglePatch new
		         dataBounds: (1 @ 2 corner: 3 @ 4);
		         yourself.
	self assert: (patch dataValuesOn: #x) equals: #( 1 3 ).
	self assert: (patch dataValuesOn: #y) equals: #( 2 4 )
]

{ #category : 'tests' }
MRBandPatchTest >> testVerticalBandSpansTheYLimits [

	| transform |
	transform := MRDataTransform new
		             xLimits: #( 0 5 );
		             yLimits: #( -3 8 );
		             yourself.
	self assert: ((MRBandPatch axis: #x from: 1.5 to: 2.5) dataBoundsWith: transform) equals: (1.5 @ -3 corner: 2.5 @ 8)
]
