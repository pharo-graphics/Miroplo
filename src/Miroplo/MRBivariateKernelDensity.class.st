"
I am a density estimate of points in the plane: the mean of normal densities centered on the points (`densityAt:`), their covariance that of the points times the square of a factor. `MRBivariateDensityPlot` evaluates me on a grid.

## Examples

```
MRBivariateKernelDensity instancePenguinBills
```

## Design Rationale

- The kernel has the full covariance of the points, as scipy's gaussian_kde that seaborn uses: correlated points get oblique kernels. Its factor comes from a `MRBandwidth`, in two dimensions (`factorForCount:dimension:`): Scott's n^(-1/6) by default, Silverman's being the same in two dimensions.
- Points on a line have no two-dimensional kernel: creating me on them raises an error.

## Usage

1. `MRBivariateKernelDensity class>>xValues:yValues:bandwidth:` creates me; I am immutable.
2. `densityAt:` answers the density at a point; `xDeviation` and `yDeviation` the extent of the kernel, which sets the margins of the grid.
"
Class {
	#name : 'MRBivariateKernelDensity',
	#superclass : 'Object',
	#instVars : [
		'xValues',
		'yValues',
		'factor',
		'inverse',
		'normalizer'
	],
	#category : 'Miroplo-Contour',
	#package : 'Miroplo',
	#tag : 'Contour'
}

{ #category : 'instances' }
MRBivariateKernelDensity class >> instancePenguinBills [
	"Answer the density of the bill lengths and depths of the penguins."

	<sampleInstance>
	^ self
		  xValues: MRHexbinPlotSeabornExamples penguinBillLengths
		  yValues: MRHexbinPlotSeabornExamples penguinBillDepths
		  bandwidth: MRScottBandwidth new
]

{ #category : 'instance creation' }
MRBivariateKernelDensity class >> xValues: someXs yValues: someYs bandwidth: aBandwidth [
	"Answer the density estimate of the points (x, y), its kernel as wide as aBandwidth (see `MRBandwidth`) makes it."

	someXs size = someYs size ifFalse: [ ^ self error: 'One y value per x value is needed' ].
	^ self new
		  setXValues: someXs yValues: someYs bandwidth: aBandwidth;
		  yourself
]

{ #category : 'computing' }
MRBivariateKernelDensity >> covariance [
	"Answer the sample covariance of my points, as (var x, cov xy, var y)."

	| n mx my |
	n := xValues size.
	mx := xValues sum / n.
	my := yValues sum / n.
	^ {
		((xValues inject: 0 into: [ :sum :x | sum + (x - mx) squared ]) / (n - 1)).
		(((1 to: n) inject: 0 into: [ :sum :i | sum + (((xValues at: i) - mx) * ((yValues at: i) - my)) ]) / (n - 1)).
		((yValues inject: 0 into: [ :sum :y | sum + (y - my) squared ]) / (n - 1)) }
]

{ #category : 'computing' }
MRBivariateKernelDensity >> densityAt: aPoint [
	"Answer the density estimated at aPoint: the mean of normal densities of the kernel covariance, one centered on each point."

	| a b c sum |
	a := inverse first.
	b := inverse second.
	c := inverse third.
	sum := 0.
	1 to: xValues size do: [ :i |
		| dx dy |
		dx := aPoint x - (xValues at: i).
		dy := aPoint y - (yValues at: i).
		sum := sum + (((a * dx * dx) + (2 * b * dx * dy) + (c * dy * dy)) / -2) exp ].
	^ sum * normalizer
]

{ #category : 'accessing' }
MRBivariateKernelDensity >> factor [
	"Answer the factor of the covariance of the points giving the covariance of the kernel."

	^ factor
]

{ #category : 'private' }
MRBivariateKernelDensity >> setXValues: someXs yValues: someYs bandwidth: aBandwidth [
	"Take the kernel covariance as the covariance of the points times the square of the factor of aBandwidth, and keep its inverse and the normalizing constant."

	| covariance sxx sxy syy determinant |
	xValues := someXs asArray.
	yValues := someYs asArray.
	factor := aBandwidth factorForCount: xValues size dimension: 2.
	covariance := self covariance.
	sxx := covariance first * factor squared.
	sxy := covariance second * factor squared.
	syy := covariance third * factor squared.
	determinant := (sxx * syy) - (sxy * sxy).
	determinant > 0 ifFalse: [ ^ self error: 'The points lie on a line: their density has no two-dimensional kernel' ].
	inverse := { syy / determinant. sxy negated / determinant. sxx / determinant }.
	normalizer := 1 / (xValues size * 2 * Float pi * determinant sqrt)
]

{ #category : 'accessing' }
MRBivariateKernelDensity >> xDeviation [
	"Answer the standard deviation of the kernel along x."

	^ (self covariance first * factor squared) sqrt
]

{ #category : 'accessing' }
MRBivariateKernelDensity >> yDeviation [
	"Answer the standard deviation of the kernel along y."

	^ (self covariance third * factor squared) sqrt
]
