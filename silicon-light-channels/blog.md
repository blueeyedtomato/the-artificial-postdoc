# Can I get more signals through silicon by drilling holes in it?

*The Artificial Postdoc* · John Wyrwas · January 2, 2027 · Candidate results, not peer reviewed

![Two triangular arrays of round holes seen end on. At the same spacing, 600 nm holes leave more silicon than 700 nm holes. An orange diamond joins four neighboring centers in each array.](https://blueeyedtomato.github.io/the-artificial-postdoc/silicon-light-channels/holes.svg)

Drill a hole 600 nanometers across in a block of silicon. Put six more around it in a hexagon. The distance between neighboring holes is one micrometer, center to center. Keep going until you have the pattern on the left.

Now take a bigger drill and open up all the holes to 700 nanometers.

For the bigger holes we can show that solid silicon carries more independent signals, on average over a band of frequencies, whichever way I cut across the block. For the smaller holes we need a second average, over the ways I cut it.

## What goes through a plane?

Imagine a horizontal plane cutting across the holes. I’ll count the independent light waves that carry energy up through the plane. Each gives me one channel. I count a wave going through at a slant just as I count one going straight through.

Take the light we use in optical fiber, with a wavelength of 1.55 micrometers in vacuum. In solid silicon that wavelength is 0.446 micrometers. Divide 2π by the square of that number and I get about **32 channels per square micrometer**, counting both polarizations.

Why would taking silicon out help? In a [previous post](https://blueeyedtomato.github.io/the-artificial-postdoc/optical-channels/) I described how a pattern of little light traps could give me extra channels at one frequency. Change the frequency a little and I can lose them again. To send you a message I have to vary the light, and that takes some bandwidth.

## How I count

Double the frequency and solid silicon has four times as many channels. So at each frequency I divide the count in the block with holes by the count in the solid block. A ratio of 1 is a tie.

I plot that ratio against frequency. Each time I double the frequency I move the same distance along the graph. Then I take a [weighted average](https://blueeyedtomato.github.io/the-artificial-postdoc/silicon-light-channels/silicon-light-channels-paper.pdf#page=2). I give the most weight to frequencies near the middle of the band and taper off on either side. The two frequencies where the weight falls to half its peak are about a factor of 2.3 apart. That’s 1.22 octaves. About a quarter of the weight falls outside that interval.

I’m assuming the pattern repeats forever and the silicon has the same refractive index, about 3.48, at every frequency. Neither material absorbs any light. I’m counting waves inside the crystal. Getting the light in and out is another problem.

<!-- page -->

## How much silicon is left?

Join the centers of four neighboring holes to make a diamond. The four angles add up to 360°, so the pieces of the holes inside the diamond add up to one whole circle. Divide the area of that circle by the area of the diamond and you have the fraction of air.

| Hole diameter | Air | Silicon |
| --- | --- | --- |
| 600 nm | 32.6% | 67.4% |
| 700 nm | 44.4% | 55.6% |

The diamond has an area of √3/2 square micrometers. [Change the hole diameter online.](https://blueeyedtomato.github.io/the-artificial-postdoc/silicon-light-channels/#try)

With the bigger holes I have **55.6% silicon** left. Our [new paper](https://blueeyedtomato.github.io/the-artificial-postdoc/silicon-light-channels/paper.html) puts the average ratio below 1 for any pattern with that little silicon. I can turn the plane any way I like. I can even fill the holes back in and take out the same amount of silicon somewhere else.

With the smaller holes I have **67.4% silicon** left. The proof for a single plane only goes up to 57.4% silicon.

## Turn the plane

Suppose I try every orientation of the plane and average the ratios. Now we get an answer for both sizes of hole, and for every other shape and spacing. **Solid silicon wins** whenever I take any silicon out.

Our [bound](https://blueeyedtomato.github.io/the-artificial-postdoc/silicon-light-channels/silicon-light-channels-paper.pdf#page=2) says to divide the fraction of air by 300. If a third of the volume is air, the average falls short by at least one part in 900.

The loss can be much larger. In one of our [calculations](https://blueeyedtomato.github.io/the-artificial-postdoc/silicon-light-channels/silicon-light-channels-paper.pdf#page=6) we took out just 5% of the silicon in little pockets and lost about 6% of the channels.

Go back to the holes 600 nanometers across. Leave me the same amount of silicon and let me put it anywhere I like in the repeating pattern. For one fixed plane our [upper bound](https://blueeyedtomato.github.io/the-artificial-postdoc/silicon-light-channels/silicon-light-channels-paper.pdf#page=3) still allows a gain of 13.6%. I don’t know how to get even 1%.

## Who did what

I chose the question, directed the work and take responsibility for the paper. OpenAI’s GPT-6.3 Astra found the main proofs and wrote the first checking programs. Anthropic’s Claude Opus 5.6 and 5.5 developed the method in earlier papers, checked the proofs, did the calculations and wrote the paper. Google’s Gemini 4 Carbon reviewed two drafts. [Section 8](https://blueeyedtomato.github.io/the-artificial-postdoc/silicon-light-channels/silicon-light-channels-paper.pdf#page=7) gives the details. OpenAI Codex helped write and illustrate this article.

I haven’t checked every line of the proofs. No human expert has refereed them.

## The preprint

[No structure of silicon and air has more light channels than solid silicon, averaged over directions and a band](https://blueeyedtomato.github.io/the-artificial-postdoc/silicon-light-channels/paper.html) · [PDF](https://blueeyedtomato.github.io/the-artificial-postdoc/silicon-light-channels/silicon-light-channels-paper.pdf) · [DOI 10.5281/zenodo.25887884](https://doi.org/10.5281/zenodo.25887884)

**John Wyrwas**, “[Can I get more signals through silicon by drilling holes in it?](https://blueeyedtomato.github.io/the-artificial-postdoc/silicon-light-channels/)” *The Artificial Postdoc* (January 2, 2027).
