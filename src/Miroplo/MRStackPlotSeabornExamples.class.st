"
I hold the stacked area example of seaborn (`so.Area` with `so.Stack`, https://seaborn.pydata.org/generated/seaborn.objects.Area.html), drawn with `MRStackPlot`, so that Miroplo's stack API can be compared with seaborn's. I am the stack counterpart of `MRFillBetweenPlotSeabornExamples`.

## Examples

```
MRStackPlotSeabornExamples exampleHealthExpStacked.
MRStackPlotSeabornExamples exampleHealthExpShares
```

## Design Rationale

- Each example builds its chart with a `baseSeaborn…` method, marked `<baseExampleOf: #MRStackPlot>`, so that the studio lists it among the base examples of `MRStackPlot`; it names its classes, since the studio copies its body as code.
- `so.Stack()` on an `so.Area` is `MRStackPlot class>>xValues:layers:`, one layer per value of the color variable, in the order the values appear in the data; `so.Area(alpha=.7)` is `alpha: 0.7`.
- The data are seaborn's `healthexp` (https://github.com/mwaskom/seaborn-data): the health spending per person of six countries from 1970 to 2020.
- The colors are seaborn's default palette (deep).
- `exampleHealthExpShares` is not on seaborn's page: it shows the same stack with `normalizedAsPercents`, each country's share of the total (seaborn's `so.Norm`), over the years where all six countries have data.

## Not drawn yet

- seaborn's theme (grey background, white grid).
- The edges of the areas, opaque and of the color of each layer: `edgeColor:` gives one color to all the layers.
- France, Great Britain and Canada lack some years: seaborn draws each country over its own years, Miroplo stacks layers that have a value at every year, so a missing year counts as 0 and the layer narrows to nothing there.

## Usage

I have no instances: evaluate and inspect my class-side examples, or send `show:` to their figure for a window.
"
Class {
	#name : 'MRStackPlotSeabornExamples',
	#superclass : 'Object',
	#category : 'Miroplo-Stack',
	#package : 'Miroplo',
	#tag : 'Stack'
}

{ #category : 'base examples' }
MRStackPlotSeabornExamples class >> baseSeabornHealthExpShares [
	"The share of each country in the total spending of each year, in percents, over the years where all six countries have data."

	<baseExampleOf: #MRStackPlot>
	| spending complete |
	spending := MRStackPlotSeabornExamples healthExpSpending.
	complete := (1 to: MRStackPlotSeabornExamples healthExpYears size) select: [ :index |
		            spending allSatisfy: [ :country | (country at: index) > 0 ] ].
	^ MRChart new
		addPlotter: ((MRStackPlot
			  xValues: (complete collect: [ :index | MRStackPlotSeabornExamples healthExpYears at: index ])
			  layers: (spending collect: [ :country | complete collect: [ :index | country at: index ] ]))
			normalizedAsPercents;
			colors: MRStackPlotSeabornExamples deepColors;
			alpha: 0.7;
			label: MRStackPlotSeabornExamples healthExpCountries;
			yourself);
		xLabel: 'Year';
		yLabel: 'Spending_USD (%)';
		legend;
		yourself
]

{ #category : 'base examples' }
MRStackPlotSeabornExamples class >> baseSeabornHealthExpStacked [
	"The health spending per person of six countries from 1970 to 2020, stacked: the top of the stack is their total."

	<baseExampleOf: #MRStackPlot>
	^ MRChart new
		addPlotter: ((MRStackPlot xValues: MRStackPlotSeabornExamples healthExpYears layers: MRStackPlotSeabornExamples healthExpSpending)
			colors: MRStackPlotSeabornExamples deepColors;
			alpha: 0.7;
			label: MRStackPlotSeabornExamples healthExpCountries;
			yourself);
		xLabel: 'Year';
		yLabel: 'Spending_USD';
		legend;
		yourself
]

{ #category : 'private - data' }
MRStackPlotSeabornExamples class >> deepColors [
	"Answer the first six colors of the default palette."

	^ {
		  (Color r: 76 g: 114 b: 176 range: 255).
		  (Color r: 221 g: 132 b: 82 range: 255).
		  (Color r: 85 g: 168 b: 104 range: 255).
		  (Color r: 196 g: 78 b: 82 range: 255).
		  (Color r: 129 g: 114 b: 179 range: 255).
		  (Color r: 147 g: 120 b: 96 range: 255) }
]

{ #category : 'examples' }
MRStackPlotSeabornExamples class >> exampleHealthExpShares [

	<example>
	^ self figureOf: self baseSeabornHealthExpShares
]

{ #category : 'examples' }
MRStackPlotSeabornExamples class >> exampleHealthExpStacked [

	<example>
	^ self figureOf: self baseSeabornHealthExpStacked
]

{ #category : 'private' }
MRStackPlotSeabornExamples class >> figureOf: aChart [
	"Answer a figure showing aChart alone."

	| figure |
	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: aChart.
	^ figure
]

{ #category : 'private - data' }
MRStackPlotSeabornExamples class >> healthExpCountries [
	"Answer the countries of the health expenditure data, in the order they appear in it."

	^ #( 'Germany' 'France' 'Great Britain' 'Japan' 'USA' 'Canada' )
]

{ #category : 'private - data' }
MRStackPlotSeabornExamples class >> healthExpSpending [
	"Answer, for each country of healthExpCountries, its health spending per person in US dollars in each year of healthExpYears, 0 for the years it lacks."

	^ #( #( 252.3 298.3 337.4 384.5 452.7 532.5 591.1 647.4 729.5 800.7 908.2 1014.7 1044.5 1104.6 1196.6 1298.6 1386.5 1480.1 1616.3 1596.2 1724.3 0 2019.3 2040.3 2188.7 2349.1 2480.2 2496.2 2566 2697.9 2895.5 3009.4 3239.8 3329.4 3391.5 3430 3567.1 3750.8 3955.1 4158.3 4423.1 4566.7 4745.5 4951.7 5151.7 5296 5669.1 5970.2 6281.8 6407.9 6939 ) #( 192.1 0 0 0 0 363.6 0 0 0 0 659.8 0 0 0 0 1001.1 0 0 0 0 1459.1 1558 1651.1 1753.5 1817 2100.9 2169.5 2236.6 2321.9 2431.3 2687.5 2875.3 3152 3056.3 3170.9 3264.6 3444.9 3588.2 3729.4 3880.8 4045.1 4161.7 4299.4 4545 4626.7 4667.2 4928.1 5005.8 5099.3 5167.8 5468.4 ) #( 124 134.2 0 0 0 0 0 0 0 0 385.1 434 448.5 501.9 521.5 549.6 578.6 635 688 739.7 782.6 842.8 930.7 995.7 1058.7 1094 1171.6 1507.4 1572.1 1683.9 1897.2 2067.2 2287.5 2469.2 2724.9 2731.4 2952.3 3021.7 3207.9 3334.5 3441.7 3495.7 3614.1 3667.6 3758.9 3805.8 3960.1 4059.1 4189.7 4385.5 5018.7 ) #( 150.4 163.9 185.4 205.8 242 284.3 303.7 340.6 392.6 452.9 535 604 664.8 714.9 746 818.4 859.9 916.7 969.3 1021.2 1089 1166.4 1253.4 1332.2 1420.3 1413.4 1436.4 1529.6 1571.1 1667.9 1847.8 1945.6 2065.1 2194.4 2303.7 2471.2 2561.2 2689.9 2799.2 2971.4 3169.2 3740.8 3970.8 4308.3 4328.4 4515.6 4295.9 4412.9 4554.3 4610.8 4665.6 ) #( 327 358 397.1 439.3 495.1 560.8 638.9 726.2 808.9 909 1036.3 1191.5 1329.7 1451.9 1590.7 1735.2 1847.8 1976.2 2195.4 2424.7 2685 2901.6 3100.3 3286.6 3432.1 3586.7 4158.9 3894.3 4061.5 4262 4536.6 4888.5 5316.5 5726.5 6069.5 6430.8 6808.1 7166.5 7385 7645 7879.3 8079.5 8346.1 8519.6 8925.9 9355.1 9717.6 10046.5 10451.4 10855.5 11859.2 ) #( 0 313.4 0 0 0 0 543.3 0 0 692.3 791.8 898.8 996.1 1066.7 1135 1212.8 1278.8 1357.5 1461.3 1579.5 1699.8 1805.2 1897.5 1930.9 1962.2 1984.9 1999.8 2092 2200.5 2278.3 2450.6 2624.3 2758.1 2914.2 3122.4 3291.9 3486.6 3709.6 3849.5 3945.9 4155.5 4229 4336.2 4428.8 4536.8 4635.3 5044.3 5150.5 5308.4 5189.7 5828.3 ) )
]

{ #category : 'private - data' }
MRStackPlotSeabornExamples class >> healthExpYears [
	"Answer the years of the health expenditure data, 1970 to 2020."

	^ #( 1970 1971 1972 1973 1974 1975 1976 1977 1978 1979 1980 1981 1982 1983 1984 1985 1986 1987 1988 1989 1990 1991 1992 1993 1994 1995 1996 1997 1998 1999 2000 2001 2002 2003 2004 2005 2006 2007 2008 2009 2010 2011 2012 2013 2014 2015 2016 2017 2018 2019 2020 )
]
