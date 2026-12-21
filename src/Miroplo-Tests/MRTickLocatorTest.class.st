"
I test `MRTickLocator`: nice tick steps, log ticks and the decimals of the labels.
"
Class {
	#name : 'MRTickLocatorTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRTickLocatorTest >> testLabelsOfIntegersHaveNoDecimals [

	self assert: (MRTickLocator labelsFor: #( 100 150 200 )) equals: #( '100' '150' '200' )
]

{ #category : 'tests' }
MRTickLocatorTest >> testLabelsOfMultiplesOfTwentyFiveHaveNoDecimals [

	self assert: (MRTickLocator labelsFor: #( 0 25 50 75 )) equals: #( '0' '25' '50' '75' )
]

{ #category : 'tests' }
MRTickLocatorTest >> testLabelsOfTwoAndAHalfStepsKeepTheirDecimal [

	self assert: (MRTickLocator labelsFor: #( 0 2.5 5 )) equals: #( '0.0' '2.5' '5.0' )
]

{ #category : 'tests' }
MRTickLocatorTest >> testLabelsShareTheirDecimals [

	self assert: (MRTickLocator labelsFor: #( 0 0.005 0.01 )) equals: #( '0.000' '0.005' '0.010' )
]

{ #category : 'tests' }
MRTickLocatorTest >> testLogLabels [

	self assert: (MRTickLocator logLabelsFor: #( 1 10 100 0.01 )) equals: #( '10⁰' '10¹' '10²' '10⁻²' )
]

{ #category : 'tests' }
MRTickLocatorTest >> testLogTicksArePowersOfTen [

	self assert: (MRTickLocator logTicksFrom: 0.5 to: 2000) equals: #( 1 10 100 1000 )
]

{ #category : 'tests' }
MRTickLocatorTest >> testStepAtLeastAnswersTheNextNiceStep [

	self assert: (MRTickLocator stepAtLeast: 0.9) equals: 1.
	self assert: (MRTickLocator stepAtLeast: 1.2) equals: 2.
	self assert: (MRTickLocator stepAtLeast: 2.2) equals: 5 / 2.
	self assert: (MRTickLocator stepAtLeast: 30) equals: 50
]

{ #category : 'tests' }
MRTickLocatorTest >> testStepAtLeastKeepsANiceStep [

	self assert: (MRTickLocator stepAtLeast: 5) equals: 5
]

{ #category : 'tests' }
MRTickLocatorTest >> testTicksStayInsideTheLimits [

	self assert: (MRTickLocator linearTicksFrom: 93.5 to: 306.5 count: 5) equals: #( 100 150 200 250 300 )
]

{ #category : 'tests' }
MRTickLocatorTest >> testTicksUseNiceSteps [

	self assert: (MRTickLocator linearTicksFrom: 0 to: 10 count: 5) equals: #( 0 2 4 6 8 10 )
]

{ #category : 'tests' }
MRTickLocatorTest >> testTicksWithTwoAndAHalfSteps [

	self
		assert: (MRTickLocator linearTicksFrom: 0 to: 0.02 count: 8)
		equals: #( 0.0 0.0025 0.005 0.0075 0.01 0.0125 0.015 0.0175 0.02 )
]
