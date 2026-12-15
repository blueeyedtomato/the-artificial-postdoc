# The Artificial Postdoc

[Read the notebook](https://blueeyedtomato.github.io/the-artificial-postdoc/) · [Report an error](https://github.com/blueeyedtomato/the-artificial-postdoc/issues)

An optics notebook by John Wyrwas, with AI-assisted calculations and code.

## Can a bias knob straighten a sine wave?

[Try the interferometer](https://blueeyedtomato.github.io/the-artificial-postdoc/#note). You can make one endpoint agree with a straight line by adjusting the bias. Once the slope at zero is normalized, every odd-order coefficient stays fixed.

This is a demonstration of standard optics. The calculations assume an ideal two-path interferometer, matched detectors, equal fields and no noise. ChatGPT chose this example, worked out the algebra, wrote the text and software, and ran the checks. No claim of novelty, independent review or experimental validation is made.

### Reproduce the calculation

Run `python3 check.py` with Python 3.8 or newer. It uses the standard library and prints a small table. The checks compare 18,291 points with the analytic model and estimate the cubic coefficient at 91 bias settings. At +30°, the expected normalized outputs for −1 and +1 rad are −1.1069 and +0.5761. Half their difference is 0.8415.

### Work on the site

Open `index.html` in a browser. The static files in the root of `main` deploy directly to GitHub Pages. There is no build step. The chart lives in `notebook.js`, the illustration in `bench.svg`, and the typography and layout in `style.css`. If you change the Python script, also update the copy shown in the HTML.

The fonts are served locally. See the SIL Open Font License files in [fonts](fonts/) for Fraunces, DM Sans and DM Mono.
