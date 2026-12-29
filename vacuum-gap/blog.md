# Can you ruin a vacuum flask without letting air in?

*The Artificial Postdoc* · John Wyrwas · December 29, 2026 · Candidate results, not peer reviewed

I can think of an easy way to spoil a vacuum flask. Push the two walls together until they touch. Heat can get out of my coffee through the spot where they meet.

What if I stop just short?

There’s still a vacuum between the walls. No air to carry heat from one to the other. But the hot wall gives off infrared light, and the cold wall can absorb it. That’s one reason the insides of vacuum flasks are shiny.

If I bring the walls close enough, the cold wall can pick up something else.

## Light that never gets away

The electric charges in a warm surface jiggle. Imagine freezing the motion for an instant. Among all the patterns of charge, pick out one with alternating positive and negative stripes a few tens of nanometers apart. The electric field just outside the wall follows those stripes.

At the infrared wavelengths I’m interested in, the stripes are much too close together for a wave with that pattern to travel out across the room. Its field fades exponentially with distance from the surface. That’s an *evanescent wave*.

A second wall a few nanometers away can sit right in that field. The field shakes charges in the second wall. If they dissipate energy there, the wall heats up. The cold wall does the same thing in return, but the hot wall sends more.

How much heat can get across while the walls are still **55 nanometers apart**?

## Five sheets of graphene

In 2021, [Shi and colleagues](https://doi.org/10.1002/adma.202106097) put five sheets of graphene on each of two facing plates. I can compare [their measurement](https://blueeyedtomato.github.io/the-artificial-postdoc/vacuum-gap/limits-across-a-gap-paper.pdf#page=4) with a familiar limit.

Take two perfectly black surfaces facing each other across a wide vacuum gap. Bring the graphene plates to the same two temperatures, but leave only 55 nanometers between them. At the highest point in the experiment, I get roughly **1,100 times as much heat transfer per degree** for the graphene plates.

I wanted to know how much better anyone could do. Would another five sheets help? What if I could make the plates out of anything I liked?

## How much room is left?

Near 309 K, the graphene result works out to about **7.6 milliwatts per degree** for each square millimeter of plate. Our [new preprint](https://blueeyedtomato.github.io/the-artificial-postdoc/vacuum-gap/paper.html) puts the upper bound for layered plates at about **17 milliwatts per degree** under those conditions. That one measurement gets about 45% of the way there.

We got that number by converting the published heat flux. Whether a stack of films can reach the bound is still an open question.

Let’s come down to 300 K, about 27 °C. Start with two walls at the same temperature. Each is radiating, but the net heat flow is zero. Warm one a little. How fast does the net power rise for every degree of temperature difference?

[Change the gap between the plates.](https://blueeyedtomato.github.io/the-artificial-postdoc/vacuum-gap/#try)

At 100 nanometers the bound for layered plates is 4.92 milliwatts per degree. At 10 nanometers it’s 490. Make the gap ten times smaller and the ceiling goes up almost a hundredfold. The actual heat flow depends on what I put on the two sides.

The finer the stripes of charge, the faster their field dies away. At a tenth the distance, stripes a tenth as wide have the same decay across the gap. I can fit ten times as many variations across the plate in each of two directions. That’s where the factor of a hundred comes from.

## Why are there two bounds?

In the first, I can stack flat films of different materials, including metals. Each layer has the same properties in every direction and responds to the field right there.

In the second, I can also cut grooves, grow little towers or let a field at one point affect the material some distance along the surface. The patterns on the two sides repeat on a common grid. I’m counting a square millimeter of a much larger surface, ignoring edges. In both cases the materials are nonmagnetic. Their response is linear and fixed in time. They can’t supply power of their own or respond before the field arrives.

Both bounds include electric and magnetic fields. At 10 nanometers the usual electric near-field waves carry [99.6% of the heat](https://blueeyedtomato.github.io/the-artificial-postdoc/vacuum-gap/limits-across-a-gap-paper.pdf#page=6) in the calculation for two thick silicon carbide plates. For two thick gold plates they carry **less than 1%**. Currents along the gold surfaces can exchange energy through their magnetic fields.

In the most general case, each field can contribute as much as the other to the small-gap limit. The two bounds differ by nearly a factor of two at 10 nanometers. To approach the larger limit the paper proposes a special kind of plate. It can respond differently to a stripe ten nanometers wide and a stripe twenty nanometers wide, even at the same frequency.

## Why would I turn down a perfect transmitter?

Each independent pattern gives me a channel. I can tune the plates to overcome the decay of even the finest patterns at one frequency. Why can’t I open as many channels as I like?

A warm wall emits over a whole band. A sharp resonance may miss most of it.

Take one pattern between identical flat plates in the electrostatic model. We’ve set aside the magnetic near field. Plot the fraction of power transmitted against frequency, giving each octave the same width. I want the biggest area under the curve.

[Compare two transmission bands.](https://blueeyedtomato.github.io/the-artificial-postdoc/vacuum-gap/#phase)

Seen from halfway across the gap, each plate responds to a wave with a phase shift. The [paper uses causality](https://blueeyedtomato.github.io/the-artificial-postdoc/vacuum-gap/limits-across-a-gap-paper.pdf#page=4) to limit the area under the phase curve. For these rectangles I hold phase times width fixed. The fraction transmitted is the sine of the phase, squared.

At 90° transmission is perfect. At about 67° I still get 84.5%, and I can afford about 35% more width. I come out **14% ahead**.

That optimizes the channel count. A channel carrying a tenth of the power counts as a tenth, regardless of bit rate. For heat, temperature sets the weight of each frequency.

## Back to the flask

Could I do better by engraving the shiny walls? For ordinary reciprocal materials that respond locally along the surface, [our small-gap result](https://blueeyedtomato.github.io/the-artificial-postdoc/vacuum-gap/limits-across-a-gap-paper.pdf#page=2) gives the same leading upper bound with or without engraving. The electric and magnetic fields have to share it. We don’t know how small the gap has to be.

So, yes, I can spoil the flask without spoiling the vacuum. I’d put the graphene stacks on the walls, 55 nanometers apart. The hard part would be keeping them from touching.

## Who did what

I’m John Wyrwas. I chose the questions, directed the work and take responsibility for the paper. Google’s Gemini 4 Carbon suggested the starting question and the factor of two in the general bound. Anthropic’s Claude Opus 5.6 and 5.5 produced most of the proofs, calculations, code and text. OpenAI’s GPT-6.3 Astra reviewed drafts and contributed arguments and a four-film design. The graphene comparison came later.

Meta’s Muse Wonder 1.0 searched the literature. OpenAI Codex helped write and illustrate this article. [Section 6](https://blueeyedtomato.github.io/the-artificial-postdoc/vacuum-gap/limits-across-a-gap-paper.pdf#page=7) gives the details. I haven’t checked every line. No human expert has refereed the paper.

**John Wyrwas**, “[Can you ruin a vacuum flask without letting air in?](https://blueeyedtomato.github.io/the-artificial-postdoc/vacuum-gap/)” *The Artificial Postdoc* (December 29, 2026). For the mathematics, cite the [preprint](https://blueeyedtomato.github.io/the-artificial-postdoc/vacuum-gap/paper.html) ([DOI 10.5281/zenodo.25769024](https://doi.org/10.5281/zenodo.25769024)).
