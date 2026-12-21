"
I check `MRArtistExampleUsesOwnInstanceRule` on the fixture classes of `MRPlotterRuleTestCase`.
"
Class {
	#name : 'MRArtistExampleUsesOwnInstanceRuleTest',
	#superclass : 'MRPlotterRuleTestCase',
	#category : 'Miroplo-Rules-Tests',
	#package : 'Miroplo-Rules-Tests'
}

{ #category : 'private' }
MRArtistExampleUsesOwnInstanceRuleTest >> ruleClass [

	^ MRArtistExampleUsesOwnInstanceRule
]

{ #category : 'tests' }
MRArtistExampleUsesOwnInstanceRuleTest >> testClassSideMethodThatIsNotAnExampleIsNotChecked [

	self deny: (self
		 isReported: 'demoData
	^ MRChart instanceHistogram'
		 in: artistClass class)
]

{ #category : 'tests' }
MRArtistExampleUsesOwnInstanceRuleTest >> testExampleOfAClassThatIsNotAnArtistIsNotChecked [

	self deny: (self
		 isReported: 'exampleOne
	^ MRChart instanceHistogram'
		 in: otherClass class)
]

{ #category : 'tests' }
MRArtistExampleUsesOwnInstanceRuleTest >> testExampleSendingAnInstanceItsClassDoesNotDefineIsReported [

	self assert: (self
		 isReported: 'exampleOne
	^ self instanceUnknown'
		 in: artistClass class)
]

{ #category : 'tests' }
MRArtistExampleUsesOwnInstanceRuleTest >> testExampleSendingAnInstanceToItsClassIsAccepted [

	self deny: (self
		 isReported: 'exampleOne
	^ MRFixtureArtist instanceOne'
		 in: artistClass class)
]

{ #category : 'tests' }
MRArtistExampleUsesOwnInstanceRuleTest >> testExampleSendingAnInstanceToSelfIsAccepted [

	self deny: (self
		 isReported: 'exampleOne
	^ self instanceOne'
		 in: artistClass class)
]

{ #category : 'tests' }
MRArtistExampleUsesOwnInstanceRuleTest >> testExampleUsingOnlyAnInstanceOfAnotherClassIsReported [

	self assert: (self
		 isReported: 'exampleOne
	^ MRChart instanceHistogram'
		 in: artistClass class)
]

{ #category : 'tests' }
MRArtistExampleUsesOwnInstanceRuleTest >> testInstanceSideExampleIsNotChecked [

	self deny: (self
		 isReported: 'exampleOne
	^ MRChart instanceHistogram'
		 in: artistClass)
]

{ #category : 'tests' }
MRArtistExampleUsesOwnInstanceRuleTest >> testMethodWithTheExamplePragmaIsChecked [

	self assert: (self
		 isReported: 'showOne
	<example>
	^ MRChart instanceHistogram'
		 in: artistClass class)
]

{ #category : 'tests' }
MRArtistExampleUsesOwnInstanceRuleTest >> testRuleIsVisibleToRenraku [

	self assert: (ReRuleManager visibleRuleClasses includes: MRArtistExampleUsesOwnInstanceRule)
]
