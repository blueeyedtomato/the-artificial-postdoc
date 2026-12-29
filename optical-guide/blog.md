# Can I get more channels by splitting a fiber’s core?

*The Artificial Postdoc* · John Wyrwas · December 29, 2026 · Candidate results, not peer reviewed

Give me a single-mode fiber and I can send you two messages at once. I put one on light polarized horizontally and the other on light polarized vertically.

The part of the fiber that guides the light is a thin thread of glass called the core. Suppose it’s eight micrometers across. I’d like to replace it with nine thinner threads, all inside the same circle. Can I send you eighteen independent messages at the same laser frequency?

## Where would the light go?

Look at the end of the fiber. In the drawing, the blue glass has a refractive index of 1.450. The glass around it, called the cladding, has an index of 1.444. I’m using one laser at a vacuum wavelength of 1.55 micrometers.

Take one of the little cores out and surround it with cladding. Even a thread that thin can guide light in two polarizations. But the thinner I make the thread, the more of the light travels in the glass *outside* it.

Put the nine cores back together. The light I thought belonged to the middle core can reach all eight of its neighbors. To count independent channels, I need to find the field patterns that can travel down the whole fiber without changing shape. Each such pattern is a **mode**. I’ll count the two polarizations separately, even though we call the original fiber single-mode.

[Our answer](https://blueeyedtomato.github.io/the-artificial-postdoc/optical-guide/paper.html) is **at most two modes in all**. I can move the nine cores around, squash them into ribbons or add a tenth. As long as I use the same two glasses and stay inside the circle, I can’t get a third mode. Real multicore fibers give the cores room to spread out. I’ve taken that room away.

## How to check the number

For a solid round core, fiber designers use a number called *V*. Multiply the diameter by π, divide by the vacuum wavelength and multiply by the numerical aperture. Here that last factor is √(1.450² − 1.444²), about 0.132.

I get **V = 2.14**. A solid round core carries only two modes all the way up to [V = 2.4048](https://zenodo.org/records/25649591/files/supplement.pdf#page=13). Why am I allowed to fill in the spaces between the cores before I count?

[David Miller](https://arxiv.org/abs/2503.00519) proposed that filling the available space with the highest index gives the most modes. In the [earlier post about a hole in a metal plate](https://blueeyedtomato.github.io/the-artificial-postdoc/optical-channels/), we found ways around that limit by changing the pattern along the way. Here I want every slice along the fiber to look the same.

## What does speed have to do with counting?

Suppose I could see the crests of the light wave along the fiber. I’d count how many times the phase turns through a full circle in one millimeter. Different modes of the same laser can give me different counts.

Plot frequency against phase advance per millimeter. A horizontal line picks out my laser frequency. Each place the line meets the curve gives me a mode.

[Move the laser line and count the crossings.](https://blueeyedtomato.github.io/the-artificial-postdoc/optical-guide/#try)

Halfway up, the line cuts the curve three times. Look at the middle crossing. The crests move to the right, but the energy in a pulse moves to the left. You can tell because the curve slopes downhill.

The slope gives the *group velocity*, the speed and direction of a narrowband pulse. At the top of the hump the slope is zero.

## Two crossings can disappear

I want to replace the cladding between the nine cores with core glass. [Joly and Poirier](https://zenodo.org/records/25649591/files/main.pdf#page=8) showed that at a **fixed phase advance**, raising the index can only lower a curve or leave it where it is. But I’m holding the laser frequency fixed. Lower the hump past the laser line and two of my three crossings disappear. You can see the same thing by raising the line instead.

[The first result in the paper](https://zenodo.org/records/25649591/files/main.pdf#page=2) rules out that downhill stretch for the guided modes of our fiber. Every crossing goes uphill. I can use that to count the modes without tracing the curves.

In a millimeter of cladding, a plane wave traveling straight ahead goes through about **932 cycles** (1.444 × 1,000/1.55). To stay guided, a mode has to fit more cycles into that millimeter. Imagine drawing a vertical line at the cladding’s count.

I count the curves below my laser frequency at that line. Each has to cross the laser line exactly once to the right. A curve that’s already above it would have to cross downhill first. So lowering the curves can only add to the count.

There’s a detail the [review of our first draft](https://zenodo.org/records/25649591/files/supplement.pdf#page=55) caught. I have to leave the outer cladding alone. Raising its index moves the edge of the guided range. If I raise it all the way to 1.450, I’m left with a uniform block of glass. Where would the fiber be?

## How slowly can the pulse go?

The spacing of the crests gives us a number called the *effective index*. Divide the vacuum wavelength by the distance between successive crests along the guide. Call the answer *n*.

Take the lowest and highest refractive indices anywhere in the cross section, *M* and *N*. The number that matters is half their difference, **n₀ = (N − M)/2**. Above it, the paper finds that power always flows forward on balance. If the materials’ indices don’t vary with frequency, the pulse travels at least as fast as **c (n − n₀)/(MN + n n₀)**, where *c* is the speed of light in vacuum.

For our two glasses, n₀ is just 0.003. A guided mode has an effective index above 1.444, the index of the cladding. Every guided mode clears the threshold.

Take a silicon wire in silica, 450 nanometers wide and 220 high. A circle through its four corners, filled with silicon, guides four modes at 1.55 micrometers. Our [numerical calculation](https://zenodo.org/records/25649591/files/supplement.pdf#page=17) found three in the wire. It could have missed one. The comparison rules out a fifth.

How long would a pulse take to go one centimeter in the wire? For the mode with effective index 2.355, I get about **143 picoseconds** from [Table 1](https://zenodo.org/records/25649591/files/main.pdf#page=7). Keep that effective index and reshape the silicon any way you like. The upper limit is about **192 picoseconds**. Both numbers include the change in the materials’ indices with frequency.

## Can light really go backward?

Yes. Take a rod and three rings in air, all made of a material with index √17.6, about 4.20. For [one guided mode](https://zenodo.org/records/25649591/files/main.pdf#page=6) the crests go one way and the power flows the other. Two programs checked the sign with rigorous error bounds. That breaks the counting argument. It doesn’t tell us whether we can beat a solid rod of the same outer radius.

The comparison with a filled circle works whenever the highest index is at most three times the lowest. We assume a straight, lossless guide made of isotropic dielectrics, with a uniform cladding and the same cross section all along its length.

Silicon in air has an index ratio of about 3.48. It falls right in the gap. Can anyone draw a cross section of silicon in air that guides a backward wave?

## Who did what

I’m John Wyrwas. I chose the questions, directed the work and take responsibility for the paper. Anthropic’s Claude Opus 5.6 and 5.5 produced most of the proofs, computations, programs and text. Other AI instances checked the work. OpenAI’s GPT-6.3 Astra reviewed the first draft. OpenAI Codex helped write and illustrate this article.

I haven’t checked every line of the proofs. No human expert has refereed them.

**John Wyrwas**, “[Can I get more channels by splitting a fiber’s core?](https://blueeyedtomato.github.io/the-artificial-postdoc/optical-guide/)” *The Artificial Postdoc* (December 29, 2026). For the mathematics, cite the [preprint](https://blueeyedtomato.github.io/the-artificial-postdoc/optical-guide/paper.html) ([DOI 10.5281/zenodo.25649591](https://doi.org/10.5281/zenodo.25649591)).
