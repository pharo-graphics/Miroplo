"
I check `MRPlotterExampleUsesOwnInstanceRule` on the fixture classes of `MRPlotterRuleTestCase`.
"
Class {
	#name : 'MRPlotterExampleUsesOwnInstanceRuleTest',
	#superclass : 'MRPlotterRuleTestCase',
	#category : 'Miroplo-Rules-Tests',
	#package : 'Miroplo-Rules-Tests'
}

{ #category : 'private' }
MRPlotterExampleUsesOwnInstanceRuleTest >> ruleClass [

	^ MRPlotterExampleUsesOwnInstanceRule
]

{ #category : 'tests' }
MRPlotterExampleUsesOwnInstanceRuleTest >> testClassSideMethodThatIsNotAnExampleIsNotChecked [

	self deny: (self
		 isReported: 'demoData
	^ MRChart instanceHistogram'
		 in: plotterClass class)
]

{ #category : 'tests' }
MRPlotterExampleUsesOwnInstanceRuleTest >> testExampleOfAClassThatIsNotAPlotterIsNotChecked [

	self deny: (self
		 isReported: 'exampleOne
	^ MRChart instanceHistogram'
		 in: otherClass class)
]

{ #category : 'tests' }
MRPlotterExampleUsesOwnInstanceRuleTest >> testExampleSendingAnInstanceItsClassDoesNotDefineIsReported [

	self assert: (self
		 isReported: 'exampleOne
	^ self instanceUnknown'
		 in: plotterClass class)
]

{ #category : 'tests' }
MRPlotterExampleUsesOwnInstanceRuleTest >> testExampleSendingAnInstanceToItsClassIsAccepted [

	self deny: (self
		 isReported: 'exampleOne
	^ MRFixturePlotter instanceOne'
		 in: plotterClass class)
]

{ #category : 'tests' }
MRPlotterExampleUsesOwnInstanceRuleTest >> testExampleSendingAnInstanceToSelfIsAccepted [

	self deny: (self
		 isReported: 'exampleOne
	^ self instanceOne'
		 in: plotterClass class)
]

{ #category : 'tests' }
MRPlotterExampleUsesOwnInstanceRuleTest >> testExampleUsingOnlyAnInstanceOfAnotherClassIsReported [

	self assert: (self
		 isReported: 'exampleOne
	^ MRChart instanceHistogram'
		 in: plotterClass class)
]

{ #category : 'tests' }
MRPlotterExampleUsesOwnInstanceRuleTest >> testInstanceSideExampleIsNotChecked [

	self deny: (self
		 isReported: 'exampleOne
	^ MRChart instanceHistogram'
		 in: plotterClass)
]

{ #category : 'tests' }
MRPlotterExampleUsesOwnInstanceRuleTest >> testMethodWithTheExamplePragmaIsChecked [

	self assert: (self
		 isReported: 'showOne
	<example>
	^ MRChart instanceHistogram'
		 in: plotterClass class)
]

{ #category : 'tests' }
MRPlotterExampleUsesOwnInstanceRuleTest >> testRuleIsVisibleToRenraku [

	self assert: (ReRuleManager visibleRuleClasses includes: MRPlotterExampleUsesOwnInstanceRule)
]
