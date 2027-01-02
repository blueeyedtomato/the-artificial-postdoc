# Solid silicon carries the most light channels on average

*The Artificial Postdoc* · John Wyrwas · January 2, 2027 · Candidate results, not peer reviewed

No repeating pattern of silicon and air can match solid silicon’s channel count per unit area when we average over **all directions** and a **smooth frequency band about 1.2 octaves wide**.

I can drill holes in the silicon, build a woodpile out of thin silicon rods or leave just a few little pockets of air. I can pick the spacing. As long as I’ve taken out any silicon at all, I lose.

At [one frequency](https://blueeyedtomato.github.io/the-artificial-postdoc/optical-channels/) I can win. So how wide a band do I need before the extra channels disappear in the average?

In our [earlier paper](https://blueeyedtomato.github.io/the-artificial-postdoc/crystal-channels/paper.html) we could show that a wide enough band would do for any fixed direction. We couldn’t say how wide. The [new paper](https://blueeyedtomato.github.io/the-artificial-postdoc/silicon-light-channels/paper.html) gives a width for silicon and air if we also average over directions.

## What goes through a plane?

Imagine a plane cutting through the crystal. Count the independent light waves carrying energy across it to one side. Each gives me one channel. A wave going through at a slant counts just as much as one going straight through.

At a vacuum wavelength of 1.55 micrometers, the wavelength in solid silicon is 0.446 micrometers. Divide 2π by the square of that number and I get about **32 channels per square micrometer**, counting both polarizations.

## How I count

Double the frequency and solid silicon carries four times as many channels. So at each frequency I divide the count in the crystal by the count in solid silicon. A ratio of 1 is a tie.

I plot the ratio with each octave the same width. I give the most weight to frequencies near the middle of the band and taper off on either side. The two frequencies where the [weight](https://blueeyedtomato.github.io/the-artificial-postdoc/silicon-light-channels/silicon-light-channels-paper.pdf#page=2) falls to half its peak are a factor of 2.3 apart. That’s 1.22 octaves.

Then I turn the plane through all possible orientations and average again. **Only solid silicon reaches 1.**

I’m assuming the pattern repeats forever. The silicon has a refractive index of about 3.48 at every frequency. Neither material absorbs light. I’m counting waves inside the crystal.

<!-- page -->

## What if I keep the plane fixed?

If silicon fills at most **57.4%** of the volume, solid silicon wins for **any plane I pick**. I still have to average over the same band of frequencies.

![Two triangular arrays of round holes seen end on. At the same spacing, 600 nm holes leave more silicon than 700 nm holes. An orange diamond joins four neighboring centers in each array.](https://blueeyedtomato.github.io/the-artificial-postdoc/silicon-light-channels/holes.svg)

Take the two patterns in the drawing. The holes are a micrometer apart, center to center. Join four neighboring centers to make a diamond. The four angles add up to 360°, so the pieces of the holes inside the diamond add up to one whole circle.

| Hole diameter | Air | Silicon |
| --- | --- | --- |
| 600 nm | 32.6% | 67.4% |
| 700 nm | 44.4% | 55.6% |

The diamond has an area of √3/2 square micrometers. [Change the hole diameter online.](https://blueeyedtomato.github.io/the-artificial-postdoc/silicon-light-channels/#try)

With holes 700 nanometers across I have **55.6% silicon** left. I can turn the plane any way I like and the solid still wins. I can even fill in the holes and take the same amount of silicon out somewhere else.

With holes 600 nanometers across I have **67.4% silicon** left. That’s more than the proof for a single direction allows.

## How close can I get?

Averaged over all orientations, the [shortfall](https://blueeyedtomato.github.io/the-artificial-postdoc/silicon-light-channels/silicon-light-channels-paper.pdf#page=2) is **at least** the fraction of air divided by 300. Take out a third of the silicon and I lose at least one part in 900.

The loss can be much larger. In one of our [calculations](https://blueeyedtomato.github.io/the-artificial-postdoc/silicon-light-channels/silicon-light-channels-paper.pdf#page=6) we took out just 5% of the silicon in little pockets and lost about 6% of the channels.

Go back to the holes 600 nanometers across. Leave me the same amount of silicon and let me put it anywhere I like in the repeating pattern. For one fixed plane our [upper bound](https://blueeyedtomato.github.io/the-artificial-postdoc/silicon-light-channels/silicon-light-channels-paper.pdf#page=3) still allows a gain of 13.6%. I don’t know how to get even 1%.

## Who did what

I chose the question, directed the work and take responsibility for the paper. OpenAI’s GPT-6.3 Astra found the main proofs and wrote the first checking programs. Anthropic’s Claude Opus 5.6 and 5.5 developed the method in earlier papers, checked the proofs, did the calculations and wrote the paper. Google’s Gemini 4 Carbon reviewed two drafts. [Section 8](https://blueeyedtomato.github.io/the-artificial-postdoc/silicon-light-channels/silicon-light-channels-paper.pdf#page=7) gives the details. OpenAI Codex helped write and illustrate this article.

I haven’t checked every line of the proofs. No human expert has refereed them.

## The preprint

[No structure of silicon and air has more light channels than solid silicon, averaged over directions and a band](https://blueeyedtomato.github.io/the-artificial-postdoc/silicon-light-channels/paper.html) · [PDF](https://blueeyedtomato.github.io/the-artificial-postdoc/silicon-light-channels/silicon-light-channels-paper.pdf) · [DOI 10.5281/zenodo.25887884](https://doi.org/10.5281/zenodo.25887884)

**John Wyrwas**, “[Solid silicon carries the most light channels on average](https://blueeyedtomato.github.io/the-artificial-postdoc/silicon-light-channels/)” *The Artificial Postdoc* (January 2, 2027).
