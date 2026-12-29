"
I hold scatter and bubble plots reproducing examples of the seaborn documentation, with their data: the `mpg` cars (horsepower, miles per gallon and weight by origin).

## Examples

```
MRScatterPlotSeabornExamples exampleMpgBubbles
```

## Design Rationale

- My base examples are base examples of `MRScatterPlot` (`<baseExampleOf: #MRScatterPlot>`), listed in the Studio and its doc page; the data are kept apart from the plot class.

## Usage

1. `MRScatterPlotSeabornExamples class>>mpgByOrigin` answers the data; the base examples build charts from it.
"
Class {
	#name : 'MRScatterPlotSeabornExamples',
	#superclass : 'Object',
	#category : 'Miroplo-Scatter',
	#package : 'Miroplo',
	#tag : 'Scatter'
}

{ #category : 'base examples' }
MRScatterPlotSeabornExamples class >> baseSeabornMpgBubbles [
	"Horsepower against miles per gallon, the weight of each car as the size of its point and its origin as color, all origins sharing the size limits: seaborn's scatterplot(mpg, x='horsepower', y='mpg', size='weight', hue='origin', sizes=(40, 400), alpha=.5)."

	<baseExampleOf: #MRScatterPlot>
	| chart weights limits |
	weights := MRScatterPlotSeabornExamples mpgByOrigin flatCollect: [ :each | each value third ].
	limits := {
		          weights min.
		          weights max }.
	chart := MRChart new.
	MRScatterPlotSeabornExamples mpgByOrigin doWithIndex: [ :each :index |
		chart addPlotter: ((MRScatterPlot xValues: each value first yValues: each value second)
			 sizeValues: each value third;
			 sizeLimits: limits;
			 color: ((MRLinePlotSeabornExamples deepColors at: index) alpha: 0.5);
			 markerEdgeColor: Color white;
			 label: each key;
			 yourself) ].
	chart plotters last showSizeLegend.
	^ chart
		  xLabel: 'horsepower';
		  yLabel: 'mpg';
		  legend;
		  yourself
]

{ #category : 'base examples' }
MRScatterPlotSeabornExamples class >> baseSeabornMpgWeights [
	"The cars of one origin, the size of each point showing its weight, with larger areas than by default: seaborn's scatterplot(..., size='weight', sizes=(20, 800))."

	<baseExampleOf: #MRScatterPlot>
	| usa |
	usa := MRScatterPlotSeabornExamples mpgByOrigin first value.
	^ (MRScatterPlot xValues: usa first yValues: usa second)
		  sizeValues: usa third;
		  smallestArea: 20 largestArea: 800;
		  alpha: 0.5;
		  label: 'usa';
		  showSizeLegend;
		  yourself
]

{ #category : 'examples' }
MRScatterPlotSeabornExamples class >> exampleMpgBubbles [
	"Show the bubble plots of the mpg cars."

	<example>
	| figure |
	figure := MRFigure rows: 1 columns: 2.
	figure extent: 1300 @ 500.
	figure chartAtRow: 1 column: 1 put: (self baseSeabornMpgBubbles
		 title: 'size: weight, hue: origin';
		 yourself).
	figure chartAtRow: 1 column: 2 put: (MRChart new
		 addPlotter: self baseSeabornMpgWeights;
		 legend;
		 title: 'smallestArea: 20 largestArea: 800';
		 yourself).
	^ figure show: 'Bubble plots'
]

{ #category : 'data' }
MRScatterPlotSeabornExamples class >> mpgByOrigin [
	"Answer the 392 cars of seaborn's mpg data with a known horsepower, by origin: origin -> { horsepowers. miles per gallon. weights (lb) }."

	^ {
	'usa' -> #( #( 130 165 150 150 140 198 220 215 225 190 170 160 150 225 95 97 85 90 215 200 210
193 90 100 105 100 88 100 165 175 153 150 180 170 175 110 72 100 88 86 70 80 90 86
165 175 150 153 150 208 155 160 190 150 130 140 150 86 80 175 150 145 137 150 198 150
158 150 215 225 175 105 100 100 88 95 150 167 170 180 100 72 85 107 145 230 150 180
95 100 100 80 75 100 110 105 140 150 150 140 150 75 95 105 72 72 170 145 150 148
110 105 110 95 110 110 129 83 100 78 97 90 92 79 140 150 120 152 100 105 81 90 52
60 100 78 110 95 72 150 180 145 130 150 80 96 145 110 145 130 110 105 100 98 180
170 190 149 88 89 63 83 66 110 140 139 105 95 85 88 100 90 105 85 110 120 145 165
139 140 68 75 105 85 115 85 88 90 110 130 129 138 135 155 142 125 150 80 80 125 90
70 70 90 115 115 90 70 90 88 90 90 105 84 84 92 110 84 64 63 65 65 110 105 88
85 88 88 88 85 84 90 92 63 70 110 85 92 112 84 90 86 84 79 82 ) #( 18.0 15.0 18.0 16.0
17.0 15.0 14.0 14.0 14.0 15.0 15.0 14.0 15.0 14.0 22.0 18.0 21.0 21.0 10.0 10.0 11.0 9.0 28.0 19.0 16.0 17.0 19.0 18.0 14.0 14.0
14.0 14.0 12.0 13.0 13.0 18.0 22.0 19.0 18.0 23.0 26.0 25.0 20.0 21.0 13.0 14.0 15.0 14.0 17.0 11.0 13.0 12.0 13.0 15.0 13.0 13.0
14.0 22.0 28.0 13.0 14.0 13.0 14.0 15.0 12.0 13.0 13.0 14.0 13.0 12.0 13.0 18.0 16.0 18.0 18.0 23.0 11.0 12.0 13.0 12.0 18.0 21.0
19.0 21.0 15.0 16.0 15.0 11.0 20.0 19.0 15.0 26.0 25.0 16.0 16.0 18.0 16.0 13.0 14.0 14.0 14.0 28.0 19.0 18.0 15.0 15.0 16.0 15.0
16.0 14.0 17.0 16.0 15.0 18.0 21.0 20.0 13.0 23.0 20.0 23.0 18.0 19.0 25.0 26.0 17.5 16.0 15.5 14.5 22.0 22.0 24.0 22.5 29.0 24.5
20.0 18.0 18.5 17.5 26.5 13.0 16.5 13.0 13.0 13.0 30.0 25.5 17.5 17.0 15.5 15.0 17.5 20.5 19.0 18.5 16.0 15.5 15.5 16.0 24.5 25.5
30.5 33.5 36.1 19.9 19.4 20.2 19.2 20.5 20.2 25.1 20.5 19.4 20.6 20.8 18.6 18.1 19.2 17.7 18.1 17.5 30.0 30.9 23.2 23.8 21.5 19.8
22.3 20.2 20.6 17.0 17.6 16.5 18.2 16.9 15.5 19.2 18.5 35.7 27.4 23.0 23.9 34.2 34.5 28.4 28.8 26.8 33.5 32.1 28.0 26.4 24.3 19.1
27.9 27.2 26.6 25.8 23.5 30.0 39.0 34.7 34.4 29.9 22.4 26.6 20.2 17.6 28.0 27.0 34.0 31.0 29.0 27.0 24.0 38.0 36.0 25.0 38.0 26.0
22.0 36.0 27.0 27.0 32.0 28.0 31.0 ) #( 3504 3693 3436 3433 3449 4341 4354 4312 4425 3850 3563 3609 3761 3086 2833 2774 2587 2648
4615 4376 4382 4732 2264 2634 3439 3329 3302 3288 4209 4464 4154 4096 4955 4746 5140 2962 2408 3282 3139 2220 1955 2126 2408 2226
4274 4385 4135 4129 3672 4633 4502 4456 4422 3892 4098 4294 4077 2395 2164 4100 3672 3988 4042 3777 4952 4464 4363 4237 4735 4951
3821 3121 3278 2945 3021 2904 4997 4906 4654 4499 2789 2401 2310 2472 4082 4278 3399 3664 3102 2901 3336 2451 2542 3781 3632 3613
4141 4699 4457 4638 4257 2125 3264 3459 3432 3158 4668 4440 4498 4657 3907 3897 3730 3785 3039 3221 3169 2639 2914 2592 2984 3211
2572 2255 4215 4190 3962 4215 3233 3353 3012 3085 2035 2164 3651 3574 3645 3193 2565 3940 4380 4055 3870 3755 2155 2300 3880 4060
4140 4295 3520 3425 3630 3525 4220 4165 4325 4335 2740 2755 2051 2075 1800 3365 3735 3570 3535 3155 2965 2720 3430 3210 3380 3070
3620 3410 3425 3445 3205 4080 2155 2230 2745 2855 3245 2990 2890 3265 3360 3840 3725 3955 3830 4360 4054 3605 3940 1915 2670 3900
3420 2200 2150 2670 2595 2700 2556 2120 2678 2870 3003 3381 2800 2490 2635 2620 2725 2385 1875 2215 2045 2380 3415 3725 3060 3465
2605 2640 2395 2575 2525 2735 2865 2125 2125 2945 3015 2585 2835 2370 2950 2790 2295 2625 2720 ) ).
	'japan' -> #( #( 95 88 88 95 65 69 95 97 92 97 88 88 94 90 122 67 65 52 61 97 93 75 96
97 53 53 70 75 108 68 70 75 67 97 110 52 70 60 95 97 95 97 68 65 65 60 65 90
75 92 75 65 65 67 67 132 100 72 58 60 67 65 62 68 75 75 100 74 116 120 68 68 88
75 70 67 67 67 96 ) #( 24.0 27.0 27.0 25.0 31.0 35.0 24.0 19.0 28.0 23.0 27.0 20.0 22.0 18.0 20.0 31.0 32.0 31.0 32.0
24.0 26.0 29.0 24.0 24.0 33.0 33.0 32.0 28.0 19.0 31.5 33.5 26.0 30.0 22.0 21.5 32.8 39.4 36.1 27.5 27.2 21.1 23.9 29.5 34.1 31.8
38.1 37.2 29.8 31.3 37.0 32.2 46.6 40.8 44.6 33.8 32.7 23.7 32.4 39.1 35.1 32.3 37.0 37.7 34.1 33.7 32.4 32.9 31.6 25.4 24.2 37.0
31.0 36.0 36.0 34.0 38.0 32.0 38.0 32.0 ) #( 2372 2130 2130 2228 1773 1613 2278 2330 2288 2506 2100 2279 2379 2124 2807 1950 1836
1649 2003 2489 2391 2171 2702 2545 1795 1795 1990 2155 2930 2045 1945 2265 1985 2815 2720 1985 2070 1800 2560 2300 2515 2405 2135
1975 2020 1968 2019 2711 2542 2434 2265 2110 2110 1850 2145 2910 2420 2290 1755 1760 2065 1975 2050 1985 2210 2350 2615 2635 2900
2930 2025 1970 2160 2205 2245 1965 1965 1995 2665 ) ).
	'europe' -> #( #( 46 87 90 95 113 90 70 76 60 54 112 76 87 69 46 90 49 75 91 112 110 83 67
78 75 75 67 71 70 95 88 98 115 86 81 83 70 71 102 88 120 58 78 78 110 48 103
125 115 133 71 71 77 71 69 76 78 48 48 67 67 62 88 74 80 76 74 52 ) #( 26.0 25.0 24.0
25.0 26.0 28.0 30.0 30.0 27.0 23.0 18.0 22.0 21.0 26.0 26.0 26.0 29.0 24.0 20.0 19.0 24.0 29.0 26.0 26.0 24.0 26.0 31.0 25.0 29.0
23.0 23.0 22.0 25.0 28.0 25.0 27.0 29.0 29.5 20.0 19.0 16.5 36.0 29.0 30.5 21.5 43.1 20.3 17.0 21.6 16.2 31.5 31.9 25.4 27.2 37.3
41.5 34.3 44.3 43.4 36.4 30.0 29.8 35.0 33.0 28.1 30.7 36.0 44.0 ) #( 1835 2672 2430 2375 2234 2123 2074 2065 1834 2254 2933 2511
2979 2189 1950 2265 1867 2158 2582 2868 2660 2219 1963 2300 2108 2246 2000 2223 1937 2694 2957 2945 2671 2464 2220 2202 1937 1825
3150 3270 3820 1825 1940 2190 2600 1985 2830 3140 2795 3410 1990 1925 3530 3190 2130 2144 2188 2085 2335 2950 3250 1845 2500 2190
3230 3160 1980 2130 ) ) }
]
