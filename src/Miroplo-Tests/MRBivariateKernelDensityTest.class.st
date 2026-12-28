"
I test `MRBivariateKernelDensity` and the two-dimensional factors of the bandwidth rules (`MRBandwidth>>factorForCount:dimension:`).
"
Class {
	#name : 'MRBivariateKernelDensityTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRBivariateKernelDensityTest >> testCovariance [

	| estimate |
	estimate := MRBivariateKernelDensity xValues: #( 1 2 3 4 ) yValues: #( 2 1 4 3 ) bandwidth: (MRFactorBandwidth new factor: 1).
	self assert: estimate covariance first closeTo: 5 / 3.
	self assert: estimate covariance second closeTo: 1.
	self assert: estimate covariance third closeTo: 5 / 3
]

{ #category : 'tests' }
MRBivariateKernelDensityTest >> testDensityIntegratesToOne [

	| estimate step total |
	estimate := MRBivariateKernelDensity xValues: #( 0 1 2 1 ) yValues: #( 0 2 1 1 ) bandwidth: MRScottBandwidth new.
	step := 0.1.
	total := 0.
	(-4 to: 6 by: step) do: [ :x | (-4 to: 6 by: step) do: [ :y | total := total + ((estimate densityAt: x @ y) * step squared) ] ].
	self assert: total closeTo: 1 precision: 0.01
]

{ #category : 'tests' }
MRBivariateKernelDensityTest >> testDensityIsHighestAmongThePoints [

	| estimate |
	estimate := MRBivariateKernelDensity instancePenguinBills.
	self assert: (estimate densityAt: 40 @ 18) > (estimate densityAt: 60 @ 22)
]

{ #category : 'tests - errors' }
MRBivariateKernelDensityTest >> testDifferentSizesRaiseError [

	self should: [ MRBivariateKernelDensity xValues: #( 1 2 3 ) yValues: #( 2 4 ) bandwidth: MRScottBandwidth new ] raise: Error
]

{ #category : 'tests' }
MRBivariateKernelDensityTest >> testFactorScalesTheKernel [

	| narrow wide |
	narrow := MRBivariateKernelDensity xValues: #( 0 1 2 1 ) yValues: #( 0 2 1 1 ) bandwidth: (MRFactorBandwidth new factor: 0.2).
	wide := MRBivariateKernelDensity xValues: #( 0 1 2 1 ) yValues: #( 0 2 1 1 ) bandwidth: (MRFactorBandwidth new factor: 0.4).
	self assert: wide xDeviation closeTo: 2 * narrow xDeviation
]

{ #category : 'tests' }
MRBivariateKernelDensityTest >> testOneDimensionalFactorsAreUnchanged [

	self assert: (MRScottBandwidth new factorForCount: 32) closeTo: 0.5.
	self assert: (MRSilvermanBandwidth new factorForCount: 100) closeTo: 75 ** -0.2
]

{ #category : 'tests - errors' }
MRBivariateKernelDensityTest >> testPointsOnALineRaiseError [

	self should: [ MRBivariateKernelDensity xValues: #( 1 2 3 ) yValues: #( 2 4 6 ) bandwidth: MRScottBandwidth new ] raise: Error
]

{ #category : 'tests' }
MRBivariateKernelDensityTest >> testScottFactorInTwoDimensions [

	self assert: (MRScottBandwidth new factorForCount: 64 dimension: 2) closeTo: 0.5
]

{ #category : 'tests' }
MRBivariateKernelDensityTest >> testSilvermanIsScottInTwoDimensions [

	self
		assert: (MRSilvermanBandwidth new factorForCount: 100 dimension: 2)
		closeTo: (MRScottBandwidth new factorForCount: 100 dimension: 2)
]
