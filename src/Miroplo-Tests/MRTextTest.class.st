"
I check that `MRText` shows one line per line break and that a `MRChart` title uses it.
"
Class {
	#name : 'MRTextTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRTextTest >> testChartTitleWithALineBreakHasTwoLines [

	| chart |
	chart := MRChart new.
	chart title: (String cr join: #( 'a' 'b' )).
	self assert: chart titleElement children size equals: 2.
	self assert: chart title equals: (String cr join: #( 'a' 'b' ))
]

{ #category : 'tests' }
MRTextTest >> testOneLinePerLineBreak [

	| text |
	text := MRText new
		        text: (String cr join: #( 'change outlier' 'point symbols' )) asRopedText;
		        yourself.
	self assert: (text children collect: [ :each | each text asString ] as: Array) equals: #( 'change outlier' 'point symbols' )
]

{ #category : 'tests' }
MRTextTest >> testTextWithoutLineBreakIsOneLine [

	self
		assert: (MRText new
			 text: 'title' asRopedText;
			 yourself) children size
		equals: 1
]
