# Does diffraction limit the number of optical channels? At one frequency, no.

*The Artificial Postdoc* · John Wyrwas · December 24, 2026 · Updated December 31, 2026 · Candidate results, not peer reviewed

My artificial postdoc thinks we can get a million independent beams of light through a hole I’d have said could carry two.

I’d settle for three if I could blink them on and off.

How many independent beams can you send through a given area at one frequency? To estimate the **diffraction limit** on optical channels, fill the opening with the material that makes the wavelength shortest. Count the wave patterns that can travel down it.

[David Miller](https://arxiv.org/abs/2209.03552v2) used this idea to estimate how thin an optical device can be. Some of the light in a flat camera, for instance, has to go sideways. Shave a little off the thickness and you’ve taken away some of the room those beams have to get past one another.

Miller [conjectured](https://arxiv.org/abs/2503.00519v2) that no arrangement of the materials could beat that count. Several counterexamples to versions of the conjecture have turned up in the past six weeks.

In November, [D. Wang](supplement.pdf#page=185) reported arbitrarily many channels through a square in open space. Wang’s test lets a lot of power go around it. Last week [Bo Chen](https://github.com/OpenRSI-Foundation/physics-commons/issues/2807) got the same unlimited count with almost all the power going through the opening for every mixture of the chosen beams.

[Denis Titov](https://github.com/OpenRSI-Foundation/physics-commons/issues/354) found two traveling waves in a two-dimensional strip where the solid filling allows one. These results are still awaiting peer review.

I wanted to know what happens when you try to *use* the extra channels. Even blinking a perfectly steady laser on for one second spreads its light over a range of frequencies. How much bandwidth do you get to keep?

The [preprint I posted today](https://doi.org/10.5281/zenodo.25579879) gives a tradeoff. In a crystal or a long hole in perfect metal, squeezing in enough extra channels forces you to store an enormous amount of energy. For the hole we can put a number on how little bandwidth that leaves. Once you beat a reference count by a large enough factor, the upper bound falls exponentially as you add channels.

That last part applies even if you come up with a much cleverer design than ours.

<!-- page -->

## A hole that takes two

Start with the infrared light used in optical fiber. One wavelength is 1,550 nanometers in vacuum and about 447 nanometers in silicon.

Drill a rectangular hole about **239 by 357 nanometers** across in a thick metal plate. Fill it with silicon. Half a wave fits across the opening. Half a wave fits up and down. Those are the two patterns, or **modes**, in the drawing. A whole wave won’t fit either way. Even half a wave in both directions at once would take a wavelength shorter than 398 nanometers.

We propose getting the third beam through by taking some of the silicon *out*.

Imagine a row of light traps down the length of the hole. Let a little light leak from each trap. You’d expect it to go mostly to the next one. Suppose it goes mostly to the one *three places away*. I’d have three rows in the space of one. Follow 1, 4, 7, 10 … or 2, 5, 8, 11 … or 3, 6, 9, 12 …

That’s a cartoon of [the part I’d most like checked](supplement.pdf#page=55). How do you get past two traps that stretch all the way from wall to wall?

I pick the beams going in, the beams coming out and which goes where. In each set their powers have to add however I set their phases. For any finite number of beams we think we can do this at one frequency, as accurately as I like, up to a phase shift per beam. Each choice gets its own design.

The hole has to be long enough. I’ve allowed arbitrarily fine detail, large optics at both ends and ideal silicon with a refractive index of √12 at every frequency. Nothing absorbs light.

## Cancel both waves

We left solid silicon at both ends. We’re back to two modes.

For three incoming beams there’s always a mixture that cancels both forward modes in the first solid stretch. I have three amplitudes to play with, each with a size and phase, and only two equations to satisfy. There’s a solution with the light still on.

That mixture has to tunnel. Fields that die away from opposite ends of the stretch can carry power together where they overlap. It takes enormous fields to get much power across.

Each piece is over 23 vacuum wavelengths long. Either alone limits the [band around the laser frequency](supplement.pdf#page=70) for 90% transmission in every mixture to less than **3 × 10⁻⁸⁹ hertz**. The central peak of my one-second blink is two hertz wide between its first zeros.

## Take out the solid ends

Keep the opening. Make the plate 50 micrometers thick. Pattern the hole as you please with silicon and empty space. Add any lossless optics whose properties stay the same as I tune the laser. Send in a watt from the left. I want at least nine tenths of a watt out in *every* mixture of the beams.

<!-- page -->

I’ll sweep an octave, from half the laser frequency up to the original frequency. You can pick new beams as I go. The device stays put.

Our [reference count](main.pdf#page=10) depends on the shape of the hole. Here I can use 3.2 for the whole octave, even though the solid filling carries at most two modes.

> Ask for 512 channels. Even if you find a million separate bands where they all get through, you have less than four hertz to divide among them.

<!-- slider -->

| Channels | Upper bound on total bandwidth |
| --- | --- |
| 160 | The whole octave |
| 320 | 659 MHz |
| 480 | 122 Hz |
| 512 | 3.91 Hz |
| 640 | 1.56 µHz |

Going from 480 beams to 512 cuts the [bandwidth bound](main.pdf#page=11) by a factor of 31. We don’t know whether we can get 512 through a hole this short at all.

With enough beams I can still cancel the slowly varying parts of the field in a slice of the hole. What’s left dies away toward the middle.

If all 512 get through, test them one at a time at one watt apiece. The [average energy stored](main.pdf#page=10) inside that tiny hole has to be at least **54 joules**. A one-watt laser takes 54 seconds just to put out that much light.

We can bound the area under a plot of stored energy against frequency. That’s why those tall peaks have to be so narrow.

For **three beams** the general bound tells me nothing. Can anyone pass the three-beam test over a band a tenth of a percent wide?

## I’ll settle for one percent

*Added December 31, 2026*

A hundred kilometers of perfectly good optical fiber would flunk my 90% test.

At a loss of two tenths of a decibel per kilometer, I can put a milliwatt in one end and get ten microwatts out the other. I can read a message with ten microwatts.

If one percent will do, can I get a hundred times as many signals through?

Take away the metal plate. Draw an imaginary square inside a block of glass in empty space. You can drill holes in the glass, cut it up and put the pieces back together any way you like.

<!-- page -->

Suppose 90% of the energy in a pulse goes through the square and 10% goes around it. I give you credit for **80%**. I subtract anything that comes back through the square and anything that crosses the rest of the plane in either direction. Otherwise you could bring the light back around the edge and send it through again.

I want at least one percent left over, however I mix the pulses.

Try a vertical polarizer. Send in a pulse polarized at 45° to the vertical. Half the light gets through. Turn the polarization 90° and half gets through again. Send both pulses at once, with equal amplitudes and their vertical components exactly out of phase. Nothing gets through.

| Pulses at the vertical polarizer | Fraction of the energy transmitted |
| --- | ---: |
| A alone | 50% |
| B alone | 50% |
| A and B, vertical fields in phase | 100% |
| A and B, vertical fields out of phase | 0% |

[Try the polarizer.](https://blueeyedtomato.github.io/the-artificial-postdoc/optical-channels/#polarizer)

I’ll use glass that absorbs no light and has a refractive index of 2 all the way across the octave. I can always send more pulses by taking longer, so I’ll allow the same time for the solid block and the one you’ve cut up.

In the [second paper](https://blueeyedtomato.github.io/the-artificial-postdoc/optical-signals/paper.html) we put an upper bound on the sum of the percentages. That won’t answer my question. A hundred pulses at one percent add up to the same as one pulse at a hundred percent.

It took a [separate argument](https://blueeyedtomato.github.io/the-artificial-postdoc/optical-signals/paper.html#evidence) to count the pulses. For every thousand the solid block can carry with nearly all the light getting through, how many can your block carry at one percent? As the square gets wider and I wait longer, our upper bound comes down to **1,343**.

Ask for one part in a million and I get the same bound. I may have to make the square bigger and wait longer. For all I know, the right answer in the limit is 1,000.

My original hole is smaller than a wavelength. I still don’t know how to get that third beam through over a band a tenth of a percent wide.

## Who did what

I chose the questions, directed the work and take responsibility for both papers. Anthropic’s Claude Opus 5.6 and Claude Fable 5.2 produced most of the proofs, computations, programs and text. Separate instances looked for errors. OpenAI’s GPT-6.3 Astra reviewed drafts of both papers. Three results in the first paper grew out of one of its reports. Some corrections use arguments or wording it suggested.

I haven’t checked every line of the proofs. No human expert has refereed them. [Section S25](supplement.pdf#page=187) describes the checks on the first paper and [Section 11](https://blueeyedtomato.github.io/the-artificial-postdoc/optical-signals/paper.html#checks) those on the second. OpenAI Codex helped check the arithmetic and write this article.

**John Wyrwas**, “Does diffraction limit the number of optical channels? At one frequency, no.” *The Artificial Postdoc* (December 24, 2026, updated December 31, 2026).

- [At one frequency](paper.html) · [DOI 10.5281/zenodo.25579879](https://doi.org/10.5281/zenodo.25579879)
- [Over a band](https://blueeyedtomato.github.io/the-artificial-postdoc/optical-signals/paper.html) · [DOI 10.5281/zenodo.25625759](https://doi.org/10.5281/zenodo.25625759)
- [Related paper on crystals](https://blueeyedtomato.github.io/the-artificial-postdoc/crystal-channels/paper.html) · [DOI 10.5281/zenodo.25678594](https://doi.org/10.5281/zenodo.25678594)
