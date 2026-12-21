"
I check `MRChartPlottingMessageRule` on the fixture classes of `MRPlotterRuleTestCase`.
"
Class {
	#name : 'MRChartPlottingMessageRuleTest',
	#superclass : 'MRPlotterRuleTestCase',
	#category : 'Miroplo-Rules-Tests',
	#package : 'Miroplo-Rules-Tests'
}

{ #category : 'private' }
MRChartPlottingMessageRuleTest >> ruleClass [

	^ MRChartPlottingMessageRule
]

{ #category : 'tests' }
MRChartPlottingMessageRuleTest >> testCreationMessageSentToAPlotterClassIsAccepted [

	self deny: (self
		 isReported: 'demo
	^ MRBarPlot barX: #( 1 2 ) height: #( 3 4 )'
		 in: otherClass)
]

{ #category : 'tests' }
MRChartPlottingMessageRuleTest >> testCreationMessageSentToSelfOnTheClassSideOfAPlotterIsAccepted [

	self deny: (self
		 isReported: 'instanceTwo
	^ self stem: #( 1 2 )'
		 in: plotterClass class)
]

{ #category : 'tests' }
MRChartPlottingMessageRuleTest >> testImplementationInAChartIsNotChecked [

	self deny: (self
		 isReported: 'plotTwice
	^ self plotX: #( 1 ) y: #( 2 )'
		 in: chartClass)
]

{ #category : 'tests' }
MRChartPlottingMessageRuleTest >> testMethodWithoutPlottingMessageIsAccepted [

	self deny: (self
		 isReported: 'demo
	^ MRChart new title: ''none'''
		 in: otherClass)
]

{ #category : 'tests' }
MRChartPlottingMessageRuleTest >> testPlottingMessageInAnExampleOfAPlotterIsReported [

	self assert: (self
		 isReported: 'exampleOne
	| chart |
	chart := MRChart new.
	chart hist: #( 1 2 3 ).
	^ chart'
		 in: plotterClass class)
]

{ #category : 'tests' }
MRChartPlottingMessageRuleTest >> testPlottingMessageInAnInstanceOfAChartClassIsReported [

	self assert: (self
		 isReported: 'instanceOne
	| chart |
	chart := self new.
	chart scatterX: #( 1 ) y: #( 2 ).
	^ chart'
		 in: chartClass class)
]

{ #category : 'tests' }
MRChartPlottingMessageRuleTest >> testPlottingMessageSentToAChartIsReported [

	self assert: (self
		 isReported: 'demo
	^ MRChart new plotX: #( 1 2 ) y: #( 3 4 )'
		 in: otherClass)
]

{ #category : 'tests' }
MRChartPlottingMessageRuleTest >> testRuleIsVisibleToRenraku [

	self assert: (ReRuleManager visibleRuleClasses includes: MRChartPlottingMessageRule)
]
