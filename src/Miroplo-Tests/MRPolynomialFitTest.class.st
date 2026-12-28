"
I test the least squares of `MRPolynomialFit` against fits computed by hand, and its standard errors.
"
Class {
	#name : 'MRPolynomialFitTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests - errors' }
MRPolynomialFitTest >> testDifferentSizesRaisesError [

	self should: [ MRPolynomialFit xValues: #( 1 2 3 ) yValues: #( 1 2 ) degree: 1 ] raise: Error
]

{ #category : 'tests' }
MRPolynomialFitTest >> testLeastSquaresLine [
	"Slope 0.6 and intercept 2.2, worked by hand from the means 3 and 4."

	| fit |
	fit := MRPolynomialFit xValues: #( 1 2 3 4 5 ) yValues: #( 2 4 5 4 5 ) degree: 1.
	self assert: fit coefficients first closeTo: 2.2.
	self assert: fit coefficients second closeTo: 0.6.
	self assert: fit residualVariance closeTo: 0.8
]

{ #category : 'tests' }
MRPolynomialFitTest >> testLineThroughExactPoints [

	| fit |
	fit := MRPolynomialFit instanceLine.
	self assert: fit coefficients first closeTo: 1.
	self assert: fit coefficients second closeTo: 2.
	self assert: fit residualVariance closeTo: 0
]

{ #category : 'tests' }
MRPolynomialFitTest >> testParabolaThroughExactPoints [

	| fit |
	fit := MRPolynomialFit xValues: #( 0 1 2 3 ) yValues: #( 1 2 5 10 ) degree: 2.
	self assert: (fit valueAt: 4) closeTo: 17.
	self assert: fit degree equals: 2
]

{ #category : 'tests' }
MRPolynomialFitTest >> testStandardErrorAtTheMeanIsTheErrorOfTheMean [
	"At the mean of x the standard error of the fitted line is the residual standard deviation over the square root of the number of points."

	| fit |
	fit := MRPolynomialFit xValues: #( 1 2 3 4 5 ) yValues: #( 2 4 5 4 5 ) degree: 1.
	self assert: (fit standardErrorAt: 3) closeTo: (0.8 / 5) sqrt
]

{ #category : 'tests' }
MRPolynomialFitTest >> testStandardErrorGrowsAwayFromTheMean [

	| fit |
	fit := MRPolynomialFit xValues: #( 1 2 3 4 5 ) yValues: #( 2 4 5 4 5 ) degree: 1.
	self assert: (fit standardErrorAt: 6) > (fit standardErrorAt: 4)
]

{ #category : 'tests - errors' }
MRPolynomialFitTest >> testTooFewPointsRaisesError [

	self should: [ MRPolynomialFit xValues: #( 1 2 ) yValues: #( 1 2 ) degree: 2 ] raise: Error
]
