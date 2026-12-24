"
I am the weights of a histogram whose values each count for 1, its default: the null object of `MRWeights`. I am the same for every dataset and for all of them together.

See `MRWeights` for who creates and uses me.

## Examples

```
MRNoWeights instanceDefault
```
"
Class {
	#name : 'MRNoWeights',
	#superclass : 'MRWeights',
	#category : 'Miroplo-Histogram',
	#package : 'Miroplo',
	#tag : 'Histogram'
}

{ #category : 'instances' }
MRNoWeights class >> instanceDefault [
	"Answer the weights of a histogram whose values each count for 1."

	<sampleInstance>
	^ self new
]

{ #category : 'checking' }
MRNoWeights >> checkMatch: someDatasets [
	"Answer myself: values without weights all count for 1, whatever the datasets."

	^ self
]

{ #category : 'accessing' }
MRNoWeights >> concatenated [

	^ self
]

{ #category : 'testing' }
MRNoWeights >> isWeighted [

	^ false
]

{ #category : 'accessing' }
MRNoWeights >> ofDataset: anIndex [
	"No dataset has weights either."

	^ self
]

{ #category : 'accessing' }
MRNoWeights >> weightAt: anIndex [
	"Every value counts for 1."

	^ 1
]
