"
I am the least-squares fit of a polynomial to points: its coefficients, its value anywhere, and the standard error of that value, from which `MRRegressionPlot` draws its confidence band.

## Examples

```
MRPolynomialFit instanceLine
```

## Design Rationale

- I solve the normal equations X'X b = X'y and keep the inverse of X'X, needed for the standard error of the fitted mean at any x: the square root of x' (X'X)^-1 x times the residual variance. For the small degrees a plot uses, the normal equations are precise enough; a QR decomposition would only matter for high degrees or badly scaled x values.
- The inverse is a Gauss-Jordan elimination with partial pivoting, written here so that Miroplo needs no linear algebra package.

## Usage

1. `MRPolynomialFit class>>xValues:yValues:degree:` creates me, done; `MRRegressionPlot>>compute` does so on each change of its points or order.
2. I am immutable: `valueAt:`, `standardErrorAt:`, `coefficients` and `residualVariance` answer what I computed.
"
Class {
	#name : 'MRPolynomialFit',
	#superclass : 'Object',
	#instVars : [
		'degree',
		'coefficients',
		'inverse',
		'residualVariance'
	],
	#category : 'Miroplo-Regression',
	#package : 'Miroplo',
	#tag : 'Regression'
}

{ #category : 'private' }
MRPolynomialFit class >> eliminate: aColumn in: someRows [
	"Make aColumn of someRows the unit column at aColumn: pick the row with the largest pivot, scale it to 1, and subtract it from the others."

	| pivot pivotValue pivotRow |
	pivot := (aColumn to: someRows size) inject: aColumn into: [ :best :row |
		((someRows at: row) at: aColumn) abs > ((someRows at: best) at: aColumn) abs ifTrue: [ row ] ifFalse: [ best ] ].
	someRows swap: aColumn with: pivot.
	pivotValue := (someRows at: aColumn) at: aColumn.
	pivotValue isZero ifTrue: [ ^ self error: 'The points do not determine the polynomial' ].
	pivotRow := (someRows at: aColumn) collect: [ :each | each / pivotValue ].
	someRows at: aColumn put: pivotRow.
	(1 to: someRows size) do: [ :row |
		| factor |
		factor := (someRows at: row) at: aColumn.
		row = aColumn ifFalse: [
			someRows at: row put: ((someRows at: row) with: pivotRow collect: [ :a :b | a - (factor * b) ]) ] ]
]

{ #category : 'instances' }
MRPolynomialFit class >> instanceLine [
	"Answer the line through (0, 1), (1, 3) and (2, 5)."

	<sampleInstance>
	^ self xValues: #( 0 1 2 ) yValues: #( 1 3 5 ) degree: 1
]

{ #category : 'private' }
MRPolynomialFit class >> inverseOf: aMatrix [
	"Answer the inverse of aMatrix, an array of rows, by Gauss-Jordan elimination with partial pivoting on aMatrix extended by the identity."

	| size work |
	size := aMatrix size.
	work := (1 to: size) collect: [ :i |
		((aMatrix at: i) collect: [ :each | each asFloat ]) , ((1 to: size) collect: [ :j | i = j ifTrue: [ 1.0 ] ifFalse: [ 0.0 ] ]) ].
	1 to: size do: [ :column | self eliminate: column in: work ].
	^ work collect: [ :row | row allButFirst: size ]
]

{ #category : 'instance creation' }
MRPolynomialFit class >> xValues: someXs yValues: someYs degree: anInteger [
	"Answer the polynomial of degree anInteger closest to the points, by least squares."

	someXs size = someYs size ifFalse: [ ^ self error: 'One y value per x value is needed' ].
	someXs size > anInteger ifFalse: [ ^ self error: 'More points than the degree are needed' ].
	^ self new
		  setXValues: someXs asArray yValues: someYs asArray degree: anInteger;
		  yourself
]

{ #category : 'accessing' }
MRPolynomialFit >> coefficients [
	"Answer the coefficients of my polynomial, from the constant up."

	^ coefficients
]

{ #category : 'accessing' }
MRPolynomialFit >> degree [
	"Answer the degree of my polynomial."

	^ degree
]

{ #category : 'private' }
MRPolynomialFit >> powersOf: aNumber [

	^ (0 to: degree) collect: [ :each | aNumber ** each ]
]

{ #category : 'accessing' }
MRPolynomialFit >> residualVariance [
	"Answer the variance of the residuals, the sum of their squares divided by the degrees of freedom."

	^ residualVariance
]

{ #category : 'private' }
MRPolynomialFit >> setXValues: someXs yValues: someYs degree: anInteger [
	"Solve the normal equations of the least squares, X'X b = X'y, keeping the inverse of X'X for the standard errors."

	| rows normal right freedom |
	degree := anInteger.
	rows := someXs collect: [ :each | self powersOf: each ].
	normal := (1 to: degree + 1) collect: [ :i |
		          (1 to: degree + 1) collect: [ :j | rows inject: 0 into: [ :sum :row | sum + ((row at: i) * (row at: j)) ] ] ].
	right := (1 to: degree + 1) collect: [ :i |
		         (1 to: rows size) inject: 0 into: [ :sum :k | sum + (((rows at: k) at: i) * (someYs at: k)) ] ].
	inverse := self class inverseOf: normal.
	coefficients := (1 to: degree + 1) collect: [ :i |
		                (1 to: degree + 1) inject: 0 into: [ :sum :j | sum + (((inverse at: i) at: j) * (right at: j)) ] ].
	freedom := someXs size - degree - 1 max: 1.
	residualVariance := ((1 to: someXs size)
		                     inject: 0
		                     into: [ :sum :k | sum + ((someYs at: k) - (self valueAt: (someXs at: k))) squared ]) / freedom
]

{ #category : 'computing' }
MRPolynomialFit >> standardErrorAt: aNumber [
	"Answer the standard error of the fitted mean at aNumber: the square root of x' (X'X)^-1 x times the residual variance."

	| powers quadratic |
	powers := self powersOf: aNumber.
	quadratic := 0.
	1 to: powers size do: [ :i |
	1 to: powers size do: [ :j | quadratic := quadratic + ((powers at: i) * ((inverse at: i) at: j) * (powers at: j)) ] ].
	^ (quadratic * residualVariance max: 0) sqrt
]

{ #category : 'computing' }
MRPolynomialFit >> valueAt: aNumber [
	"Answer the value of my polynomial at aNumber."

	| powers |
	powers := self powersOf: aNumber.
	^ (1 to: powers size) inject: 0 into: [ :sum :i | sum + ((powers at: i) * (coefficients at: i)) ]
]
