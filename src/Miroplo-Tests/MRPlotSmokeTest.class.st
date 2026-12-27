"
I am the smoke verifier of the examples of a plotter: my subclasses name a plotter class (`plotterClass`), and I check that each of its sample instances, its base examples (wherever they are defined, as the studio lists them) and the examples of its example classes that open no window build and draw a chart without error, by saving each as a PNG.

I check only that nothing breaks; what an example draws is checked by its own tests (for example `MRLinePlotSeabornExamplesTest`).

## Usage

To verify a new plotter, add a subclass answering it from `plotterClass`. The examples of classes named after the plotter and ending with Examples (`MRViolinPlotSeabornExamples`) are found by name. Examples that send `show:` open a window and are not run.
"
Class {
	#name : 'MRPlotSmokeTest',
	#superclass : 'TestCase',
	#instVars : [
		'directory'
	],
	#category : 'Miroplo-Tests-Smoke',
	#package : 'Miroplo-Tests',
	#tag : 'Smoke'
}

{ #category : 'testing' }
MRPlotSmokeTest class >> isAbstract [

	^ self = MRPlotSmokeTest
]

{ #category : 'accessing' }
MRPlotSmokeTest class >> plotterClass [
	"Answer the plotter class whose examples I verify."

	^ self subclassResponsibility
]

{ #category : 'private' }
MRPlotSmokeTest >> answerOf: aMethod [
	"Answer what aMethod, a class-side method, answers."

	^ aMethod methodClass instanceSide perform: aMethod selector
]

{ #category : 'private' }
MRPlotSmokeTest >> assertDraws: aMethod [
	"Run aMethod, draw what it answers as a PNG, and check that the PNG was written."

	| file |
	file := directory / (aMethod methodClass instanceSide name , '-' , aMethod selector , '.png').
	[ (self figureOf: (self answerOf: aMethod)) saveAsPNG: file ]
		on: Error
		do: [ :error | self fail: aMethod printString , ' failed: ' , error messageText ].
	self assert: file size > 0 description: aMethod printString , ' drew nothing'
]

{ #category : 'accessing' }
MRPlotSmokeTest >> baseExampleMethods [
	"Answer the base examples the studio lists for my plotter class, wherever they are defined."

	^ (self plotterClass respondsTo: #baseExamples)
		  ifTrue: [ self plotterClass baseExamples ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'private' }
MRPlotSmokeTest >> chartOf: aPlotter [
	"Answer a chart showing aPlotter."

	^ MRChart new
		  addPlotter: aPlotter;
		  yourself
]

{ #category : 'accessing' }
MRPlotSmokeTest >> exampleClasses [
	"Answer the classes holding examples of my plotter class, named after it and ending with Examples."

	^ Smalltalk allClasses select: [ :each | (each name beginsWith: self plotterClass name) and: [ each name endsWith: 'Examples' ] ]
]

{ #category : 'private' }
MRPlotSmokeTest >> figureOf: anObject [
	"Answer a figure showing anObject: a figure, a chart or a plotter, in the chart of `chartOf:`."

	| figure |
	(anObject isKindOf: MRFigure) ifTrue: [ ^ anObject ].
	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: ((anObject isKindOf: MRPlotter)
			 ifTrue: [ self chartOf: anObject ]
			 ifFalse: [ anObject ]).
	^ figure
]

{ #category : 'accessing' }
MRPlotSmokeTest >> plotterClass [

	^ self class plotterClass
]

{ #category : 'accessing' }
MRPlotSmokeTest >> sampleInstanceMethods [

	^ self plotterClass class methods select: [ :each | each hasPragmaNamed: #sampleInstance ]
]

{ #category : 'running' }
MRPlotSmokeTest >> setUp [

	super setUp.
	self timeLimit: 120 seconds.
	directory := FileReference newTempFilePrefix: 'miroplo-smoke-' suffix: ''.
	directory ensureCreateDirectory
]

{ #category : 'running' }
MRPlotSmokeTest >> tearDown [

	directory ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
MRPlotSmokeTest >> testBaseExamplesDraw [

	self baseExampleMethods do: [ :each | self assertDraws: each ]
]

{ #category : 'tests' }
MRPlotSmokeTest >> testSampleInstancesDraw [

	self sampleInstanceMethods do: [ :each | self assertDraws: each ]
]

{ #category : 'tests' }
MRPlotSmokeTest >> testWindowlessExamplesDraw [

	self windowlessExampleMethods do: [ :each | self assertDraws: each ]
]

{ #category : 'accessing' }
MRPlotSmokeTest >> windowlessExampleMethods [
	"Answer the examples of my plotter class and of its example classes that open no window: they send no message starting with show:."

	^ ({ self plotterClass } , self exampleClasses flatCollect: [ :each | each class methods ]) select: [ :each |
		  (each hasPragmaNamed: #example) and: [ each messages noneSatisfy: [ :selector | selector beginsWith: 'show:' ] ] ]
]
