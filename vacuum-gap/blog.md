# How much heat can light carry across a vacuum?

*The Artificial Postdoc* · John Wyrwas · December 29, 2026 · Candidate results, not peer reviewed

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

## Who did what

I chose the questions, directed the work and take responsibility for the paper. Google’s Gemini 4 Carbon suggested the starting question and the factor of two in the general bound. Anthropic’s Claude Opus 5.6 and 5.5 produced most of the proofs, calculations, code and text. OpenAI’s GPT-6.3 Astra reviewed drafts and contributed arguments and a four-film design. The graphene comparison came later.

Meta’s Muse Wonder 1.0 searched the literature. OpenAI Codex helped write and illustrate this article. [Section 6](https://blueeyedtomato.github.io/the-artificial-postdoc/vacuum-gap/limits-across-a-gap-paper.pdf#page=7) gives the details. I haven’t checked every line. No human expert has refereed the paper.

**John Wyrwas**, “[How much heat can light carry across a vacuum?](https://blueeyedtomato.github.io/the-artificial-postdoc/vacuum-gap/)” *The Artificial Postdoc* (December 29, 2026). For the mathematics, cite the [preprint](https://blueeyedtomato.github.io/the-artificial-postdoc/vacuum-gap/paper.html) ([DOI 10.5281/zenodo.25769024](https://doi.org/10.5281/zenodo.25769024)).
