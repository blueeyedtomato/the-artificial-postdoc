# How much heat can light carry across a vacuum?

*The Artificial Postdoc* · John Wyrwas · December 29, 2026 · Updated December 31, 2026 · Candidate results, not peer reviewed

If the vacuum keeps my coffee hot, why bother to silver the glass?

An old-fashioned vacuum flask has two glass walls. Pump out the air between them and there’s very little gas left to carry heat from one wall to the other. The hot wall can still radiate infrared light across the vacuum. Silvering the glass cuts down on how much the hot wall emits and how much the cold one absorbs.

Suppose I make the space between the walls half as wide. I’d expect very little change in the heat getting across. After all, practically every ray that leaves the inner wall already hits the outer one.

How many times can I halve the distance and get away with that argument?

## Light that never gets away

The electric charges in warm glass jiggle about. Imagine taking a snapshot and picking out one pattern, a set of alternating stripes of positive and negative charge a few tens of nanometers apart.

Just outside the glass the electric field follows the stripes. A little farther out, the fields from neighboring stripes nearly cancel. At the infrared wavelengths my coffee flask gives off, a wave with such fine stripes can’t travel across the room. Its field falls off exponentially with distance from the glass. It’s called an *evanescent wave*.

Bring the second wall close enough and that field can shake charges in it and heat it up. The same thing happens in the other direction. On balance the warmer wall loses heat.

## Five sheets of graphene

In 2021, [Shi and colleagues](https://doi.org/10.1002/adma.202106097) put five sheets of graphene on each of two plates and left about **55 nanometers** of vacuum between them.

For comparison, take two perfectly black plates of the same area at the same temperatures. A black plate absorbs every ray that hits it. Leave a wide enough gap for the evanescent fields to die away.

At the highest point in [Shi’s data](https://blueeyedtomato.github.io/the-artificial-postdoc/vacuum-gap/limits-across-a-gap-paper.pdf#page=4) I get about **1,100 times as much heat transfer per degree** for the graphene plates as for the black ones.

Suppose you let me pick the material and thickness of every layer. How much better could I do if you made me leave the plates 55 nanometers apart?

## How much room is left?

Take a square millimeter of each plate. Divide the heat flow by the difference in temperature. For the graphene experiment, near 309 K, I get about **7.6 milliwatts per degree** from the published heat flux.

The [preprint](https://blueeyedtomato.github.io/the-artificial-postdoc/vacuum-gap/paper.html) puts an upper bound of about **17 milliwatts per degree** on what I can get with flat layers under those conditions. Shi and colleagues were already at about 45% of that bound. I don’t know whether any stack can reach it.

For the next calculation start both plates at 300 K, about 27 °C. As much power goes one way as the other. Now warm one plate a little. How much extra power gets across per degree?

[Change the gap between the plates.](https://blueeyedtomato.github.io/the-artificial-postdoc/vacuum-gap/#try)

At 100 nanometers the bound for layered plates is 4.92 milliwatts per degree. At 10 nanometers it’s 490. Where did that factor of nearly a hundred come from?

Make the stripes on the glass ten times finer and bring the other wall ten times closer. The field loses the same fraction of its strength on the way across. I can fit ten times as many variations along the length of the plate and ten times as many across its width.

## Two ways across the gap

For two thick plates of silicon carbide 10 nanometers apart, the waves I’ve just described carry [99.6% of the heat](https://blueeyedtomato.github.io/the-artificial-postdoc/vacuum-gap/limits-across-a-gap-paper.pdf#page=6) in our calculation. Change both plates to gold and the same waves carry **less than 1%**. A current in one gold plate sets up a magnetic field that induces a current in the other. These two ways across the gap correspond to the two polarizations of light.

I’d be inclined to put a thin film of gold on the silicon carbide. How much of the electric coupling would I lose before I picked up much magnetic coupling?

However I stack the films, the two effects have to share the smaller bound. I can use as many flat layers as I like. Each material responds to the field right there and has the same properties in every direction.

For the larger bound the two plates may have patterns that repeat on a common grid. The field at one point can also affect the material some distance along the plate. A plate can then respond differently to stripes ten and twenty nanometers wide at the same frequency. In the small-gap limit each polarization can contribute as much as the other, nearly doubling the bound.

In both calculations I ignore edges and assume nonmagnetic materials with a linear response that stays the same over time. They can’t supply power of their own or respond before the field arrives.

## A little less than perfect transmission

Each independent pattern gives me a channel. As in the [hole in a metal plate](https://blueeyedtomato.github.io/the-artificial-postdoc/optical-channels/), I can get as many channels as I like at one frequency if I’m free to choose the materials. My coffee flask radiates over a whole band. A sharp resonance can miss most of it.

Take one pattern between identical flat plates. I’ll use the electrostatic model, which leaves out the magnetic near field. Plot the fraction of power transmitted against frequency, giving each octave the same width. I want the largest area under the curve.

[Compare two transmission bands.](https://blueeyedtomato.github.io/the-artificial-postdoc/vacuum-gap/#phase)

The [paper uses causality](https://blueeyedtomato.github.io/the-artificial-postdoc/vacuum-gap/limits-across-a-gap-paper.pdf#page=4) to limit the area under a second curve, the phase of the response seen from halfway across the gap. For a rectangle I can halve the phase and double the width.

Try going from 90° to 45°. The fraction transmitted is the sine of the angle, squared. I’ve gone from all the power to half of it and come out exactly even.

At about 67° I get 84.5% of the power over a band 35% wider. Multiply the two and I get **14% more area** than at 90°. A channel transmitting half the power counts as half a channel here, however many bits I can send through it. For heat I have to weight each frequency according to the two temperatures.

## Back to the flask

Suppose I engrave a fine pattern in the silver. For reciprocal materials that respond locally along the surface, [our small-gap result](https://blueeyedtomato.github.io/the-artificial-postdoc/vacuum-gap/limits-across-a-gap-paper.pdf#page=2) gives the same leading upper bound with or without the engraving. The electric and magnetic fields have to share it.

We don’t know how small the gap has to be for that result to help.

Start with a millimeter between the walls of my flask. Fourteen halvings leave 61 nanometers, about the spacing in the graphene experiment. If I’d stuck to counting rays, I’d have given you practically the same answer all fourteen times.

## Make the cold wall a solar cell

*Added December 31, 2026*

[Mittapally and colleagues](https://doi.org/10.1038/s41467-021-24587-7) did a version of this experiment in 2021. They put a solar cell opposite a piece of silicon heated to 1050 K. The cell stayed near room temperature.

With seven micrometers of vacuum between the two, they got about 7 microwatts of electrical power. At 90 nanometers they got [**41 microwatts**](https://www.nature.com/articles/s41467-021-24587-7#Fig3) from the same cell at the same temperatures.

I like the way they got the two surfaces parallel. They brought them together until they touched, backed off ten micrometers, tipped the silicon a little and tried again. They judged the alignment by how much power they got just before contact.

If I use surplus electricity at noon to heat a block of graphite, I can get some of it back after dark by running a *thermophotovoltaic* cell on the infrared light from the graphite. The more power I get per square centimeter, the less cell area I have to buy.

### Which side would you work on?

When they heated the silicon to 1270 K, about 1,000 °C, they got 140 microwatts at a gap of about 100 nanometers. The cell was only 190 micrometers in diameter. Divide by the area of that little circle and you get **4.9 milliwatts per square millimeter**.

Once I’ve bought the cells, how much more power can I get by working on the hot side? I can put films on the silicon, cut grooves in it or replace it altogether. I’ll leave the temperatures and the spacing alone.

Their cell was a micron thick and had a mirror on the back. I’ll start with a thick slab of the same semiconductor, indium gallium arsenide, and leave out the electrical losses. For the second calculation I’ll also leave out the gallium.

**Electrical power per square millimeter of ideal cell**

| Cell | Hot silicon | Estimated upper bound |
| --- | ---: | ---: |
| Indium gallium arsenide | 25.8 mW | 61.7 mW |
| Indium arsenide | 200 mW | 364 mW |

[Calculations](https://blueeyedtomato.github.io/the-artificial-postdoc/heat-to-power/heat-to-power-across-a-gap-paper.pdf#page=2) for a 100 nm gap, a hot surface at 1270 K and a cell at 300 K. In the last column I can change the hot surface.

Take a photon with half an electron volt of energy. It falls short of the 0.74 electron volts needed to produce current in the first cell. The second needs only 0.354. In the [new paper](https://blueeyedtomato.github.io/the-artificial-postdoc/heat-to-power/paper.html) we add up what each wave can contribute over the frequencies the cell can use.

For a square millimeter of indium arsenide I’d need 400 milliwatts to double what I get with hot silicon. Our upper estimate is 364. We got to [346 milliwatts](https://blueeyedtomato.github.io/the-artificial-postdoc/heat-to-power/heat-to-power-across-a-gap-paper.pdf#page=2) on paper by letting the hot material respond differently to stripes of different widths at the same frequency. For ordinary materials that respond only to the field right there, [the limit is lower](https://blueeyedtomato.github.io/the-artificial-postdoc/heat-to-power/heat-to-power-across-a-gap-paper.pdf#page=3).

Suppose my square millimeter of indium arsenide has the [resistance–area product](https://blueeyedtomato.github.io/the-artificial-postdoc/heat-to-power/heat-to-power-across-a-gap-paper.pdf#page=7) measured for the indium gallium arsenide cell, 0.024 Ω cm². That puts 2.4 ohms in series with it.

Even if I could get the full 0.354 volts out of the junction, I’d do best with another 2.4 ohms for a load. Half the voltage would appear across the load. Square 0.177 volts and divide by 2.4 ohms and I get **13 milliwatts**.

With that much resistance I wouldn’t bother to improve the hot silicon.

## Who did what

I chose the questions, directed the work and take responsibility for both papers. Anthropic’s Claude Opus 5.6 did most of the proofs, code and writing, with Opus 5.5 on the [first paper](https://blueeyedtomato.github.io/the-artificial-postdoc/vacuum-gap/limits-across-a-gap-paper.pdf#page=7). Google’s Gemini 4 Carbon proposed the original question and the graphene coating.

OpenAI’s GPT-6.3 Astra reviewed drafts and caught two numerical claims we hadn’t proved in the [second paper](https://blueeyedtomato.github.io/the-artificial-postdoc/heat-to-power/heat-to-power-across-a-gap-paper.pdf#page=8). The coated cell came later. Meta’s Muse Wonder 1.0 searched the literature. OpenAI Codex helped write and illustrate this article. I haven’t checked every line of the proofs. No human expert has refereed either paper.

## The two preprints

- [Limits on light channels and radiative heat across a vacuum gap](https://blueeyedtomato.github.io/the-artificial-postdoc/vacuum-gap/paper.html) · [PDF](https://blueeyedtomato.github.io/the-artificial-postdoc/vacuum-gap/limits-across-a-gap-paper.pdf) · [DOI 10.5281/zenodo.25769024](https://doi.org/10.5281/zenodo.25769024)
- [How much electrical power can heat give across a vacuum gap?](https://blueeyedtomato.github.io/the-artificial-postdoc/heat-to-power/paper.html) · [PDF](https://blueeyedtomato.github.io/the-artificial-postdoc/heat-to-power/heat-to-power-across-a-gap-paper.pdf) · [DOI 10.5281/zenodo.25821696](https://doi.org/10.5281/zenodo.25821696)

**John Wyrwas**, “[How much heat can light carry across a vacuum?](https://blueeyedtomato.github.io/the-artificial-postdoc/vacuum-gap/)” *The Artificial Postdoc* (December 29, 2026, updated December 31, 2026).
