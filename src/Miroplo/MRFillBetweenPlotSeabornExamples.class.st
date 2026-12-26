"
I hold the examples of the seaborn Band mark (https://seaborn.pydata.org/generated/seaborn.objects.Band.html), drawn with `MRFillBetweenPlot`, so that Miroplo's fill API can be compared with seaborn's. I am the seaborn counterpart of `MRFillBetweenPlotPlotlyExamples`.

## Examples

```
MRFillBetweenPlotSeabornExamples exampleSeaIce.
MRFillBetweenPlotSeabornExamples exampleSeaIceWithEdges.
MRFillBetweenPlotSeabornExamples exampleFmriEstimate.
MRFillBetweenPlotSeabornExamples exampleFmriFullExtent
```

## Design Rationale

- Each example builds its chart with a `baseSeaborn…` method, marked `<baseExampleOf: #MRFillBetweenPlot>`, so that the studio lists it among the base examples of `MRFillBetweenPlot`; it names its classes, since the studio copies its body as code.
- `so.Band` is a fill between `ymin` and `ymax`: `MRFillBetweenPlot class>>xValues:y1Values:y2Values:`. Its defaults, a fill of alpha 0.2 without edge, are `alpha: 0.2` on a fill without outline; `edgewidth` is `lineWidth:` with `edgeColor:`, `edgealpha` is `edgeAlpha:`, and `fill=False` is `displayedAsOutlines`.
- seaborn computes the bounds with a stat (`so.Est()`, `so.Agg()`); Miroplo has no stats, so the data methods hold the values computed beforehand from the seaborn datasets (https://github.com/mwaskom/seaborn-data):
	- `seaice`: the daily extent of 1980 and 2019 by day of the year, the missing days linearly interpolated.
	- `fmri`: by event and timepoint, the mean signal (`so.Agg()`), its 95% bootstrap confidence interval (`so.Est()`, 1000 resamples), and the minimum and maximum (a band without stat).
- The colors are seaborn's first two (C0 and C1, the tab10 blue and orange); the events are ordered as in the data, stim first.
- Not drawn yet: seaborn's theme (grey background, white grid). In the last example a subject's line is its mean over the two regions, where seaborn joins the values of both regions.

## Usage

I have no instances: evaluate and inspect my class-side examples, or send `show:` to their figure for a window.
"
Class {
	#name : 'MRFillBetweenPlotSeabornExamples',
	#superclass : 'Object',
	#category : 'Miroplo-Fill',
	#package : 'Miroplo',
	#tag : 'Fill'
}

{ #category : 'base examples' }
MRFillBetweenPlotSeabornExamples class >> baseSeabornFmriEstimate [
	"For each event, the mean signal by timepoint as a line, and the 95% confidence interval of the mean as a band around it."

	<baseExampleOf: #MRFillBetweenPlot>
	| chart timepoints |
	chart := MRChart new.
	timepoints := (0 to: 18) asArray.
	{
		('stim' -> MRFillBetweenPlotSeabornExamples fmriStim -> (Color r: 31 g: 119 b: 180 range: 255)).
		('cue' -> MRFillBetweenPlotSeabornExamples fmriCue -> (Color r: 255 g: 127 b: 14 range: 255)) } do: [ :each |
		| values color |
		values := each key value.
		color := each value.
		chart addPlotter: ((MRFillBetweenPlot xValues: timepoints y1Values: values second y2Values: values third)
				 faceColor: color;
				 alpha: 0.2;
				 yourself).
		chart addPlotter: ((MRLinePlot xValues: timepoints yValues: values first)
				 color: color;
				 label: each key key;
				 yourself) ].
	^ chart
		  xLabel: 'timepoint';
		  yLabel: 'signal';
		  legend;
		  yourself
]

{ #category : 'base examples' }
MRFillBetweenPlotSeabornExamples class >> baseSeabornFmriFullExtent [
	"For each event, a thin line per subject, and a band covering all the values, from their minimum to their maximum at each timepoint."

	<baseExampleOf: #MRFillBetweenPlot>
	| chart timepoints |
	chart := MRChart new.
	timepoints := (0 to: 18) asArray.
	{
		('stim' -> MRFillBetweenPlotSeabornExamples fmriStim -> MRFillBetweenPlotSeabornExamples fmriStimBySubject -> (Color r: 31 g: 119 b: 180 range: 255)).
		('cue' -> MRFillBetweenPlotSeabornExamples fmriCue -> MRFillBetweenPlotSeabornExamples fmriCueBySubject -> (Color r: 255 g: 127 b: 14 range: 255)) } do: [ :each |
		| values subjects color |
		values := each key key value.
		subjects := each key value.
		color := each value.
		subjects do: [ :signal |
			chart addPlotter: ((MRLinePlot xValues: timepoints yValues: signal)
					 color: color;
					 lineWidth: 0.5;
					 yourself) ].
		chart addPlotter: ((MRFillBetweenPlot xValues: timepoints y1Values: (values at: 4) y2Values: (values at: 5))
				 faceColor: color;
				 alpha: 0.2;
				 label: each key key key;
				 yourself) ].
	^ chart
		  xLabel: 'timepoint';
		  yLabel: 'signal';
		  legend;
		  yourself
]

{ #category : 'base examples' }
MRFillBetweenPlotSeabornExamples class >> baseSeabornSeaIce [
	"The interval between the sea ice extents of 1980 and 2019, day by day: a faint ribbon without edges."

	<baseExampleOf: #MRFillBetweenPlot>
	^ MRChart new
		addPlotter: ((MRFillBetweenPlot
			  xValues: MRFillBetweenPlotSeabornExamples seaIceDays
			  y1Values: MRFillBetweenPlotSeabornExamples seaIce1980
			  y2Values: MRFillBetweenPlotSeabornExamples seaIce2019)
			faceColor: (Color r: 31 g: 119 b: 180 range: 255);
			alpha: 0.2;
			yourself);
		xLabel: 'Day';
		yourself
]

{ #category : 'base examples' }
MRFillBetweenPlotSeabornExamples class >> baseSeabornSeaIceWithEdges [
	"The same interval, half transparent, with opaque edges 2 points wide."

	<baseExampleOf: #MRFillBetweenPlot>
	^ MRChart new
		addPlotter: ((MRFillBetweenPlot
			  xValues: MRFillBetweenPlotSeabornExamples seaIceDays
			  y1Values: MRFillBetweenPlotSeabornExamples seaIce1980
			  y2Values: MRFillBetweenPlotSeabornExamples seaIce2019)
			color: (Color r: 31 g: 119 b: 180 range: 255);
			alpha: 0.5;
			edgeAlpha: 1;
			lineWidth: 2;
			yourself);
		xLabel: 'Day';
		yourself
]

{ #category : 'examples' }
MRFillBetweenPlotSeabornExamples class >> exampleFmriEstimate [

	<example>
	^ self figureOf: self baseSeabornFmriEstimate
]

{ #category : 'examples' }
MRFillBetweenPlotSeabornExamples class >> exampleFmriFullExtent [

	<example>
	^ self figureOf: self baseSeabornFmriFullExtent
]

{ #category : 'examples' }
MRFillBetweenPlotSeabornExamples class >> exampleSeaIce [

	<example>
	^ self figureOf: self baseSeabornSeaIce
]

{ #category : 'examples' }
MRFillBetweenPlotSeabornExamples class >> exampleSeaIceWithEdges [

	<example>
	^ self figureOf: self baseSeabornSeaIceWithEdges
]

{ #category : 'private' }
MRFillBetweenPlotSeabornExamples class >> figureOf: aChart [
	"Answer a figure showing aChart alone."

	| figure |
	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: aChart.
	^ figure
]

{ #category : 'private - data' }
MRFillBetweenPlotSeabornExamples class >> fmriCue [
	"Answer, for the event cue at the timepoints 0 to 18: the mean signal, the lower and upper bounds of its 95% confidence interval, the minimum and the maximum."

	^ #( #( -0.0182 -0.0220 -0.0108 0.0201 0.0513 0.0555 0.0277 -0.0144 -0.0450 -0.0526 -0.0430 -0.0290 -0.0167 -0.0088 -0.0046 -0.0026 -0.0038 -0.0047 -0.0050 ) #( -0.0268 -0.0306 -0.0213 0.0048 0.0307 0.0331 0.0117 -0.0304 -0.0647 -0.0696 -0.0582 -0.0422 -0.0293 -0.0194 -0.0131 -0.0109 -0.0128 -0.0145 -0.0156 ) #( -0.0096 -0.0134 -0.0000 0.0356 0.0753 0.0796 0.0460 0.0012 -0.0281 -0.0355 -0.0276 -0.0159 -0.0045 0.0015 0.0047 0.0057 0.0047 0.0055 0.0064 ) #( -0.0635 -0.0741 -0.0766 -0.0714 -0.0463 -0.0179 -0.0544 -0.1082 -0.1812 -0.1529 -0.1765 -0.1498 -0.1038 -0.0637 -0.0484 -0.0423 -0.0419 -0.0448 -0.0527 ) #( 0.0214 0.0164 0.0332 0.1296 0.2131 0.2157 0.1815 0.0656 0.0184 0.0144 0.0110 0.0305 0.0558 0.0595 0.0501 0.0471 0.0571 0.0738 0.0905 ) )
]

{ #category : 'private - data' }
MRFillBetweenPlotSeabornExamples class >> fmriCueBySubject [
	"Answer, for the event cue, the signal of each of the 14 subjects at the timepoints 0 to 18, the mean of its two regions."

	^ #( #( 0.0004 0.0084 0.0288 0.0664 0.0925 0.0846 0.0573 0.0300 0.0077 -0.0050 -0.0109 -0.0158 -0.0220 -0.0288 -0.0276 -0.0226 -0.0217 -0.0181 -0.0091 ) #( -0.0493 -0.0583 -0.0396 0.0354 0.1309 0.1722 0.1202 0.0059 -0.1009 -0.1495 -0.1372 -0.0913 -0.0458 -0.0122 0.0006 0.0079 0.0021 -0.0055 -0.0140 ) #( 0.0070 -0.0047 0.0053 0.0297 0.0308 -0.0031 -0.0506 -0.0782 -0.0735 -0.0458 -0.0129 0.0159 0.0366 0.0437 0.0374 0.0282 0.0197 0.0141 0.0166 ) #( -0.0109 -0.0104 -0.0057 0.0174 0.0558 0.0847 0.0795 0.0341 -0.0254 -0.0717 -0.0925 -0.0916 -0.0761 -0.0557 -0.0395 -0.0323 -0.0294 -0.0269 -0.0316 ) #( -0.0425 -0.0346 0.0203 0.1241 0.2086 0.1873 0.0564 -0.0975 -0.1710 -0.1429 -0.0678 -0.0219 -0.0120 -0.0161 -0.0193 -0.0224 -0.0308 -0.0411 -0.0491 ) #( -0.0114 -0.0042 0.0138 0.0361 0.0462 0.0323 0.0017 -0.0284 -0.0427 -0.0428 -0.0377 -0.0312 -0.0201 -0.0107 -0.0062 -0.0058 0.0030 0.0159 0.0298 ) #( 0.0201 0.0049 -0.0069 -0.0002 0.0123 0.0152 -0.0004 -0.0311 -0.0601 -0.0701 -0.0640 -0.0518 -0.0431 -0.0341 -0.0175 0.0082 0.0261 0.0242 0.0159 ) #( -0.0533 -0.0597 -0.0598 -0.0555 -0.0386 -0.0131 0.0100 0.0196 0.0171 0.0071 -0.0043 -0.0127 -0.0171 -0.0158 -0.0142 -0.0207 -0.0321 -0.0355 -0.0254 ) #( -0.0025 -0.0137 -0.0170 -0.0029 0.0195 0.0327 0.0289 0.0121 -0.0081 -0.0227 -0.0305 -0.0304 -0.0248 -0.0090 0.0073 0.0145 0.0086 0.0039 -0.0014 ) #( -0.0186 -0.0113 0.0091 0.0389 0.0580 0.0514 0.0221 -0.0099 -0.0243 -0.0163 -0.0015 0.0081 0.0101 0.0016 -0.0119 -0.0180 -0.0198 -0.0206 -0.0258 ) #( -0.0219 -0.0306 -0.0230 -0.0052 0.0150 0.0145 -0.0106 -0.0433 -0.0593 -0.0535 -0.0361 -0.0235 -0.0126 -0.0086 -0.0018 0.0012 -0.0034 -0.0130 -0.0234 ) #( -0.0510 -0.0589 -0.0558 -0.0345 0.0017 0.0290 0.0299 0.0058 -0.0197 -0.0314 -0.0235 -0.0020 0.0267 0.0438 0.0457 0.0423 0.0432 0.0528 0.0669 ) #( -0.0048 -0.0165 -0.0085 0.0141 0.0289 0.0204 0.0030 -0.0076 -0.0103 -0.0125 -0.0136 -0.0124 -0.0104 -0.0123 -0.0126 -0.0146 -0.0122 -0.0059 -0.0035 ) #( -0.0155 -0.0178 -0.0125 0.0174 0.0562 0.0689 0.0398 -0.0129 -0.0597 -0.0790 -0.0698 -0.0455 -0.0232 -0.0092 -0.0047 -0.0022 -0.0060 -0.0107 -0.0165 ) )
]

{ #category : 'private - data' }
MRFillBetweenPlotSeabornExamples class >> fmriStim [
	"Answer, for the event stim at the timepoints 0 to 18: the mean signal, the lower and upper bounds of its 95% confidence interval, the minimum and the maximum."

	^ #( #( -0.0152 -0.0280 -0.0149 0.0488 0.1451 0.2200 0.2274 0.1657 0.0719 -0.0115 -0.0643 -0.0874 -0.0884 -0.0783 -0.0627 -0.0492 -0.0411 -0.0380 -0.0387 ) #( -0.0263 -0.0407 -0.0303 0.0246 0.1123 0.1807 0.1859 0.1192 0.0325 -0.0416 -0.0858 -0.1086 -0.1067 -0.0974 -0.0790 -0.0634 -0.0547 -0.0500 -0.0506 ) #( -0.0033 -0.0145 -0.0006 0.0736 0.1804 0.2619 0.2737 0.2087 0.1148 0.0222 -0.0427 -0.0693 -0.0706 -0.0612 -0.0464 -0.0363 -0.0290 -0.0258 -0.0265 ) #( -0.0645 -0.0822 -0.1106 -0.0897 -0.0121 0.0428 0.0328 -0.0182 -0.0671 -0.1143 -0.1598 -0.2385 -0.2555 -0.2244 -0.1693 -0.1348 -0.1316 -0.1216 -0.1035 ) #( 0.0744 0.0636 0.0773 0.1856 0.3468 0.4761 0.5650 0.4948 0.3371 0.2217 0.0892 -0.0201 0.0031 0.0033 -0.0009 0.0152 0.0143 0.0386 0.0465 ) )
]

{ #category : 'private - data' }
MRFillBetweenPlotSeabornExamples class >> fmriStimBySubject [
	"Answer, for the event stim, the signal of each of the 14 subjects at the timepoints 0 to 18, the mean of its two regions."

	^ #( #( -0.0304 -0.0284 0.0003 0.0566 0.1123 0.1305 0.1013 0.0412 -0.0188 -0.0528 -0.0542 -0.0388 -0.0249 -0.0260 -0.0276 -0.0325 -0.0396 -0.0553 -0.0620 ) #( -0.0553 -0.0673 -0.0363 0.0749 0.2447 0.3960 0.4432 0.3499 0.1657 -0.0174 -0.1382 -0.1861 -0.1744 -0.1385 -0.0952 -0.0579 -0.0320 -0.0269 -0.0413 ) #( -0.0257 -0.0393 -0.0010 0.0832 0.1623 0.1796 0.1222 0.0303 -0.0474 -0.0844 -0.0818 -0.0614 -0.0417 -0.0344 -0.0317 -0.0347 -0.0478 -0.0632 -0.0725 ) #( 0.0012 -0.0359 -0.0839 -0.0825 0.0130 0.1736 0.3114 0.3547 0.2927 0.1748 0.0509 -0.0454 -0.0974 -0.1120 -0.1002 -0.0769 -0.0525 -0.0340 -0.0290 ) #( -0.0332 -0.0663 -0.0254 0.1310 0.3355 0.4582 0.4083 0.2195 0.0142 -0.1115 -0.1425 -0.1182 -0.0852 -0.0730 -0.0673 -0.0635 -0.0567 -0.0535 -0.0560 ) #( -0.0371 -0.0455 -0.0068 0.0897 0.1971 0.2480 0.2089 0.1037 -0.0095 -0.0861 -0.1166 -0.1123 -0.0950 -0.0748 -0.0593 -0.0493 -0.0455 -0.0433 -0.0358 ) #( -0.0156 -0.0139 -0.0027 0.0443 0.1358 0.2263 0.2589 0.2092 0.1105 0.0088 -0.0757 -0.1365 -0.1531 -0.1330 -0.0937 -0.0544 -0.0214 0.0119 0.0197 ) #( -0.0084 -0.0237 -0.0165 0.0368 0.1134 0.1769 0.1946 0.1628 0.0999 0.0355 -0.0116 -0.0368 -0.0414 -0.0281 -0.0080 0.0029 -0.0038 -0.0213 -0.0401 ) #( -0.0077 -0.0294 -0.0462 -0.0266 0.0405 0.1278 0.1921 0.2078 0.1754 0.1085 0.0282 -0.0444 -0.0947 -0.1167 -0.1153 -0.0987 -0.0788 -0.0595 -0.0378 ) #( -0.0077 -0.0092 0.0131 0.0833 0.1739 0.2202 0.1894 0.1100 0.0273 -0.0338 -0.0668 -0.0825 -0.0907 -0.0974 -0.0960 -0.0914 -0.0842 -0.0758 -0.0567 ) #( 0.0635 0.0467 0.0213 0.0277 0.0870 0.1633 0.1946 0.1584 0.0823 0.0141 -0.0285 -0.0491 -0.0533 -0.0438 -0.0297 -0.0165 -0.0083 -0.0107 -0.0234 ) #( -0.0365 -0.0528 -0.0571 -0.0126 0.0816 0.1775 0.2194 0.1775 0.0762 -0.0344 -0.1163 -0.1526 -0.1469 -0.1115 -0.0720 -0.0445 -0.0352 -0.0337 -0.0385 ) #( 0.0209 0.0277 0.0762 0.1492 0.1922 0.1696 0.0953 0.0173 -0.0346 -0.0548 -0.0553 -0.0460 -0.0425 -0.0445 -0.0540 -0.0652 -0.0747 -0.0743 -0.0717 ) #( -0.0404 -0.0554 -0.0436 0.0284 0.1420 0.2319 0.2439 0.1778 0.0723 -0.0274 -0.0924 -0.1134 -0.0955 -0.0619 -0.0281 -0.0055 0.0056 0.0076 0.0034 ) )
]

{ #category : 'private - data' }
MRFillBetweenPlotSeabornExamples class >> seaIce1980 [
	"Answer the sea ice extent of 1980 by day of the year, in millions of square kilometers."

	^ #( 14.2 14.251 14.302 14.358 14.414 14.466 14.518 14.556 14.594 14.63 14.665 14.718 14.771 14.801 14.831 14.894 14.957 15.038 15.12 15.13 15.141 15.168 15.195 15.202 15.209 15.166 15.124 15.191 15.258 15.374 15.491 15.446 15.401 15.52 15.639 15.7 15.76 15.824 15.888 15.892 15.895 15.933 15.97 15.994 16.017 16.056 16.095 16.095 16.095 16.133 16.17 16.118 16.066 16.076 16.087 16.078 16.069 16.145 16.22 16.188 16.157 16.203 16.248 16.275 16.302 16.296 16.289 16.229 16.168 16.104 16.04 16.003 15.966 15.98 15.994 15.991 15.988 15.996 16.005 15.976 15.946 15.945 15.945 15.934 15.923 15.954 15.986 15.939 15.891 15.852 15.813 15.747 15.681 15.672 15.664 15.686 15.707 15.68 15.653 15.649 15.644 15.648 15.652 15.587 15.523 15.516 15.509 15.45 15.39 15.383 15.376 15.391 15.406 15.332 15.259 15.188 15.117 15.056 14.996 14.928 14.859 14.788 14.718 14.633 14.549 14.48 14.412 14.366 14.32 14.253 14.186 14.098 14.011 13.927 13.843 13.8 13.757 13.715 13.672 13.602 13.531 13.468 13.405 13.372 13.34 13.273 13.206 13.114 13.023 12.97 12.916 12.841 12.766 12.736 12.706 12.66 12.614 12.612 12.61 12.598 12.586 12.527 12.468 12.373 12.278 12.274 12.269 12.2 12.13 12.087 12.043 12.025 12.007 11.925 11.842 11.771 11.699 11.642 11.585 11.526 11.466 11.374 11.283 11.179 11.075 11.029 10.983 10.918 10.852 10.776 10.7 10.637 10.575 10.441 10.307 10.255 10.203 10.075 9.946 9.896 9.847 9.813 9.779 9.686 9.594 9.476 9.358 9.262 9.166 9.116 9.065 8.966 8.868 8.814 8.76 8.686 8.611 8.579 8.548 8.448 8.348 8.275 8.202 8.122 8.041 7.931 7.82 7.793 7.765 7.763 7.761 7.739 7.717 7.737 7.758 7.668 7.578 7.623 7.667 7.627 7.588 7.594 7.6 7.572 7.544 7.55 7.555 7.544 7.533 7.553 7.574 7.567 7.56 7.559 7.557 7.55 7.543 7.572 7.602 7.591 7.58 7.615 7.651 7.668 7.686 7.734 7.782 7.818 7.854 7.91 7.966 7.992 8.019 8.121 8.223 8.218 8.213 8.349 8.485 8.508 8.532 8.671 8.809 8.892 8.975 9.068 9.161 9.189 9.218 9.245 9.272 9.331 9.389 9.428 9.468 9.527 9.586 9.614 9.643 9.742 9.841 9.876 9.911 10.055 10.198 10.309 10.42 10.471 10.523 10.587 10.652 10.72 10.789 10.835 10.88 10.928 10.976 11.032 11.087 11.152 11.217 11.277 11.337 11.482 11.628 11.704 11.78 11.938 12.096 12.176 12.256 12.366 12.476 12.551 12.626 12.634 12.643 12.838 13.032 13.077 13.122 13.21 13.298 13.316 13.334 13.451 13.569 13.627 13.685 13.797 13.91 13.836 13.762 13.729 13.697 13.738 13.779 13.788 13.798 13.899 14 14.086 14.172 14.133 14.093 )
]

{ #category : 'private - data' }
MRFillBetweenPlotSeabornExamples class >> seaIce2019 [
	"Answer the sea ice extent of 2019 by day of the year, in millions of square kilometers."

	^ #( 12.934 12.992 12.98 13.045 13.147 13.316 13.282 13.236 13.458 13.383 13.389 13.324 13.339 13.462 13.537 13.575 13.633 13.639 13.686 13.759 13.82 13.805 13.865 13.906 13.89 13.939 14.054 14.076 14.051 14.041 14.021 14.086 14.019 14.025 14.026 14.093 14.082 14.108 14.172 14.251 14.254 14.295 14.32 14.471 14.513 14.419 14.448 14.462 14.553 14.596 14.678 14.709 14.708 14.699 14.652 14.573 14.611 14.606 14.594 14.546 14.595 14.622 14.65 14.643 14.656 14.719 14.772 14.801 14.772 14.896 14.797 14.818 14.76 14.716 14.694 14.659 14.556 14.531 14.694 14.618 14.597 14.486 14.451 14.382 14.33 14.331 14.308 14.227 14.096 14.06 14.014 14.013 13.966 13.889 13.767 13.627 13.539 13.565 13.554 13.547 13.515 13.462 13.5 13.49 13.431 13.394 13.328 13.254 13.214 13.23 13.262 13.221 13.279 13.254 13.307 13.179 13.103 13.08 13.033 13.016 12.862 12.812 12.807 12.662 12.554 12.543 12.576 12.592 12.471 12.368 12.403 12.371 12.264 12.254 12.232 12.192 12.134 12.096 12.044 11.937 11.942 11.96 11.932 11.899 11.877 11.837 11.806 11.665 11.606 11.578 11.487 11.36 11.246 11.207 11.136 11.127 11.089 11.027 10.979 10.962 10.871 10.829 10.788 10.903 10.9 10.849 10.821 10.74 10.637 10.529 10.453 10.33 10.258 10.199 10.15 10.008 9.902 9.736 9.655 9.577 9.54 9.176 9.093 9.049 8.973 8.861 8.7 8.573 8.381 8.253 8.115 8.055 7.958 7.868 7.791 7.673 7.621 7.446 7.25 7.117 7.107 6.982 6.901 6.86 6.734 6.661 6.591 6.477 6.362 6.339 6.187 6.115 6.023 5.924 5.828 5.78 5.595 5.464 5.392 5.385 5.303 5.1 5.098 5.1 4.981 4.963 4.901 4.898 4.851 4.766 4.767 4.756 4.744 4.635 4.625 4.641 4.675 4.636 4.602 4.632 4.649 4.59 4.512 4.442 4.433 4.359 4.328 4.352 4.371 4.408 4.369 4.376 4.344 4.319 4.326 4.269 4.215 4.186 4.204 4.188 4.166 4.244 4.251 4.303 4.296 4.357 4.411 4.47 4.522 4.563 4.596 4.601 4.648 4.828 4.881 4.855 4.882 4.903 4.915 4.952 4.963 4.977 5.061 5.069 5.165 5.161 5.228 5.288 5.327 5.445 5.58 5.726 5.794 5.9 6.027 6.143 6.292 6.509 6.78 7.029 7.32 7.427 7.573 7.782 7.987 8.169 8.29 8.379 8.558 8.675 8.686 8.739 8.825 8.879 8.993 9.178 9.249 9.387 9.43 9.433 9.45 9.552 9.719 9.76 9.811 9.932 10 10.029 10.066 10.171 10.137 10.269 10.41 10.422 10.542 10.628 10.77 10.914 10.978 11.123 11.359 11.518 11.581 11.618 11.666 11.698 11.781 11.883 11.994 12.042 11.998 12.018 12.077 12.182 12.226 12.327 12.436 12.494 12.545 12.638 12.721 12.712 12.78 12.858 12.889 )
]

{ #category : 'private - data' }
MRFillBetweenPlotSeabornExamples class >> seaIceDays [
	"Answer the days of the year of the sea ice extents."

	^ #( 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 61 62 63 64 65 66 67 68 69 70 71 72 73 74 75 76 77 78 79 80 81 82 83 84 85 86 87 88 89 90 91 92 93 94 95 96 97 98 99 100 101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 146 147 148 149 150 151 152 153 154 155 156 157 158 159 160 161 162 163 164 165 166 167 168 169 170 171 172 173 174 175 176 177 178 179 180 181 182 183 184 185 186 187 188 189 190 191 192 193 194 195 196 197 198 199 200 201 202 203 204 205 206 207 208 209 210 211 212 213 214 215 216 217 218 219 220 221 222 223 224 225 226 227 228 229 230 231 232 233 234 235 236 237 238 239 240 241 242 243 244 245 246 247 248 249 250 251 252 253 254 255 256 257 258 259 260 261 262 263 264 265 266 267 268 269 270 271 272 273 274 275 276 277 278 279 280 281 282 283 284 285 286 287 288 289 290 291 292 293 294 295 296 297 298 299 300 301 302 303 304 305 306 307 308 309 310 311 312 313 314 315 316 317 318 319 320 321 322 323 324 325 326 327 328 329 330 331 332 333 334 335 336 337 338 339 340 341 342 343 344 345 346 347 348 349 350 351 352 353 354 355 356 357 358 359 360 361 362 363 364 365 )
]
