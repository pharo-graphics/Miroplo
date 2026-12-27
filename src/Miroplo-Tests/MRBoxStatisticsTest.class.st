"
I check the values `MRBoxStatistics` computes: numpy linear percentiles, whisker ends on data, fliers, mean, notch interval, and whiskers given as percentiles.
"
Class {
	#name : 'MRBoxStatisticsTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests - errors' }
MRBoxStatisticsTest >> testEmptyDataRaisesError [

	self should: [ MRBoxStatistics of: #(  ) ] raise: Error
]

{ #category : 'tests' }
MRBoxStatisticsTest >> testMean [

	self assert: (MRBoxStatistics of: #( 1 2 3 10 )) mean equals: 4
]

{ #category : 'tests' }
MRBoxStatisticsTest >> testNotchIsTheConfidenceIntervalOfTheMedian [

	| stats |
	stats := MRBoxStatistics of: (1 to: 9).
	self assert: (stats confidenceLow closeTo: 5 - (1.57 * 4 / 3)).
	self assert: (stats confidenceHigh closeTo: 5 + (1.57 * 4 / 3))
]

{ #category : 'tests' }
MRBoxStatisticsTest >> testPercentilesInterpolateLinearlyAsNumpy [

	| stats |
	stats := MRBoxStatistics of: #( 1 2 3 4 ).
	self assert: stats q1 equals: 7 / 4.
	self assert: stats median equals: 5 / 2.
	self assert: stats q3 equals: 13 / 4
]

{ #category : 'tests' }
MRBoxStatisticsTest >> testQuartilesOfNineValues [

	| stats |
	stats := MRBoxStatistics of: (9 to: 1 by: -1).
	self assert: stats q1 equals: 3.
	self assert: stats median equals: 5.
	self assert: stats q3 equals: 7.
	self assert: stats iqr equals: 4
]

{ #category : 'tests' }
MRBoxStatisticsTest >> testShorterWhiskers [

	| stats |
	stats := MRBoxStatistics of: #( 0 4 5 6 7 8 12 ) whiskers: (MRInterquartileWhiskers factor: 0.75).
	self assert: stats q1 equals: 9 / 2.
	self assert: stats q3 equals: 15 / 2.
	self assert: stats whiskerLow equals: 4.
	self assert: stats whiskerHigh equals: 8.
	self assert: stats fliers sorted equals: #( 0 12 )
]

{ #category : 'tests' }
MRBoxStatisticsTest >> testValuesBeyondTheWhiskersAreFliers [

	| stats |
	stats := MRBoxStatistics of: #( 1 2 3 4 100 ).
	self assert: stats whiskerHigh equals: 4.
	self assert: stats whiskerLow equals: 1.
	self assert: stats fliers asArray equals: #( 100 )
]

{ #category : 'tests' }
MRBoxStatisticsTest >> testWhiskersAsPercentiles [

	| stats |
	stats := MRBoxStatistics of: (1 to: 9) whiskers: (MRPercentileWhiskers from: 5 to: 95).
	self assert: stats whiskerLow equals: 2.
	self assert: stats whiskerHigh equals: 8.
	self assert: stats fliers sorted equals: #( 1 9 )
]

{ #category : 'tests' }
MRBoxStatisticsTest >> testWhiskersAtExtremaLeaveNoFlier [

	| stats |
	stats := MRBoxStatistics of: #( -50 1 2 3 4 5 90 ) whiskers: MRExtremaWhiskers new.
	self assert: stats whiskerLow equals: -50.
	self assert: stats whiskerHigh equals: 90.
	self assertEmpty: stats fliers
]

{ #category : 'tests' }
MRBoxStatisticsTest >> testWhiskersReachTheExtremeDataWithinOneAndAHalfIqr [

	| stats |
	stats := MRBoxStatistics of: (1 to: 9).
	self assert: stats whiskerLow equals: 1.
	self assert: stats whiskerHigh equals: 9.
	self assert: stats fliers isEmpty
]

{ #category : 'tests' }
MRBoxStatisticsTest >> testWhiskersStopAtTheBoxWhenNoDataIsBeyondIt [

	| stats |
	stats := MRBoxStatistics of: #( 0 1 9 10 ) whiskers: (MRInterquartileWhiskers factor: 0).
	self assert: stats whiskerLow equals: stats q1.
	self assert: stats whiskerHigh equals: stats q3
]
