"
I test `MRTextFormatter`: the printf strings of `MRPiePlot>>percentFormat:` and the Python replacement fields of `MRPiePlot>>addLabels:`.
"
Class {
	#name : 'MRTextFormatterTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests - format' }
MRTextFormatterTest >> testFormatAbsoluteValueOneDecimal [

	self assert: (MRTextFormatter format: '{absval:.1f}' absVal: 36 frac: 0.45) equals: '36.0'
]

{ #category : 'tests - format' }
MRTextFormatterTest >> testFormatFractionAsPercent [

	self assert: (MRTextFormatter format: '{frac:.1%}' absVal: 36 frac: 0.45) equals: '45.0%'
]

{ #category : 'tests - format' }
MRTextFormatterTest >> testFormatIntegerAndPercentOnTwoLines [

	self assert: (MRTextFormatter format: '{absval:d}\n{frac:.1%}' absVal: 36 frac: 0.45) equals: (String cr join: #( '36' '45.0%' ))
]

{ #category : 'tests - format' }
MRTextFormatterTest >> testFormatKeepsSurroundingText [

	self assert: (MRTextFormatter format: '<{frac:.0%}>' absVal: 8 frac: 0.125) equals: '<13%>'
]

{ #category : 'tests - errors' }
MRTextFormatterTest >> testFormatUnknownFieldRaisesError [

	self should: [ MRTextFormatter format: '{value}' absVal: 8 frac: 0.1 ] raise: KeyNotFound
]

{ #category : 'tests - format' }
MRTextFormatterTest >> testFormatWithoutSpec [

	self assert: (MRTextFormatter format: 'v={absval}' absVal: 8 frac: 0.1) equals: 'v=8'
]

{ #category : 'tests - printf' }
MRTextFormatterTest >> testPrintfInteger [

	self assert: (MRTextFormatter printf: '%d items' with: 12.6) equals: '13 items'
]

{ #category : 'tests - printf' }
MRTextFormatterTest >> testPrintfNoDecimal [

	self assert: (MRTextFormatter printf: '%.0f%%' with: 30.4) equals: '30%'
]

{ #category : 'tests - printf' }
MRTextFormatterTest >> testPrintfOneDecimalPercent [

	self assert: (MRTextFormatter printf: '%1.1f%%' with: 15) equals: '15.0%'
]

{ #category : 'tests - printf' }
MRTextFormatterTest >> testPrintfPlainText [

	self assert: (MRTextFormatter printf: 'none' with: 12) equals: 'none'
]
