"
I am what an ECDF (`MREcdfPlot`) shows on its value axis: the fraction (`proportion`), the number (`count`) or the percent (`percent`) of the values at or below each value, as seaborn's stat.

## Examples

```
MREcdfStatistic instancePercent
```

## Design Rationale

- An object rather than a Symbol: I compute the height of a count of values among all of them (`heightOf:among:`) and I give my name to the axis title.
- The three statistics differ only by their scale, so I am one class holding a block, not a hierarchy.

## Usage

1. `MREcdfPlot>>asProportions`, `asCounts` and `asPercents` create me with my class-side messages; the plot keeps me and asks me the height of each step.
2. I am immutable.
"
Class {
	#name : 'MREcdfStatistic',
	#superclass : 'Object',
	#instVars : [
		'name',
		'scaleBlock'
	],
	#category : 'Miroplo-Ecdf',
	#package : 'Miroplo',
	#tag : 'Ecdf'
}

{ #category : 'instance creation' }
MREcdfStatistic class >> count [
	"Answer the number of values at or below each value."

	^ self new setName: 'Count' scale: [ :count :total | count ]
]

{ #category : 'instances' }
MREcdfStatistic class >> instancePercent [
	"Answer the statistic of the percents."

	<sampleInstance>
	^ self percent
]

{ #category : 'instance creation' }
MREcdfStatistic class >> percent [
	"Answer the percent of the values at or below each value, from 0 to 100."

	^ self new setName: 'Percent' scale: [ :count :total | count * 100 / total ]
]

{ #category : 'instance creation' }
MREcdfStatistic class >> proportion [
	"Answer the fraction of the values at or below each value, from 0 to 1."

	^ self new setName: 'Proportion' scale: [ :count :total | count / total ]
]

{ #category : 'computing' }
MREcdfStatistic >> heightOf: aCount among: aTotal [
	"Answer the height of aCount values among aTotal: a fraction, the count itself, or a percent."

	^ scaleBlock value: aCount value: aTotal
]

{ #category : 'accessing' }
MREcdfStatistic >> name [
	"Answer my name, as seaborn's stat and the title of the value axis."

	^ name
]

{ #category : 'printing' }
MREcdfStatistic >> printOn: aStream [

	aStream nextPutAll: name
]

{ #category : 'private' }
MREcdfStatistic >> setName: aString scale: aBlock [

	name := aString.
	scaleBlock := aBlock
]
