"
I am the common superclass of the tests of the Renraku rules of Miroplo. My `setUp` builds fixture classes in a private environment, so that nothing is installed: a subclass of `MRPlotter`, a subclass of `MRChart` and a class that is neither. Their methods are compiled without logging (`compile:in:`) and checked by the rule my subclass names (`ruleClass`) with `isReported:in:`.
"
Class {
	#name : 'MRPlotterRuleTestCase',
	#superclass : 'TestCase',
	#instVars : [
		'chartClass',
		'otherClass',
		'rule',
		'plotterClass'
	],
	#category : 'Miroplo-Rules-Tests',
	#package : 'Miroplo-Rules-Tests'
}

{ #category : 'testing' }
MRPlotterRuleTestCase class >> isAbstract [

	^ self == MRPlotterRuleTestCase
]

{ #category : 'private' }
MRPlotterRuleTestCase >> compile: aSource in: aBehavior [
	"Compile aSource in aBehavior without logging it, and answer the method."

	| selector |
	selector := aBehavior
		            compile: aSource
		            classified: #fixture
		            withStamp: nil
		            logSource: false.
	^ aBehavior >> selector
]

{ #category : 'private' }
MRPlotterRuleTestCase >> isReported: aSource in: aBehavior [

	^ rule basicCheck: (self compile: aSource in: aBehavior)
]

{ #category : 'private' }
MRPlotterRuleTestCase >> ruleClass [
	"Answer the class of the rule my tests check."

	^ self subclassResponsibility
]

{ #category : 'running' }
MRPlotterRuleTestCase >> setUp [

	| environment |
	super setUp.
	environment := SystemEnvironment new.
	environment codeChangeAnnouncer: Announcer new.
	environment at: #FixedLayout put: FixedLayout.
	plotterClass := (MRPlotter << #MRFixturePlotter)
		                environment: environment;
		                build.
	chartClass := (MRChart << #MRFixtureChart)
		              environment: environment;
		              build.
	otherClass := (Object << #MRFixtureObject)
		              environment: environment;
		              build.
	environment
		at: #MRFixturePlotter put: plotterClass;
		at: #MRChart put: MRChart;
		at: #MRBarPlot put: MRBarPlot.
	self
		compile: 'instanceOne
	^ self new'
		in: plotterClass class.
	rule := self ruleClass new
]
