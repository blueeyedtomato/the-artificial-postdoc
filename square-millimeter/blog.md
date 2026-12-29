# How much information can you squeeze through a square millimeter of glass?

*The Artificial Postdoc* · December 24, 2026 · Candidate results, not peer reviewed

I started this project by asking how many independent beams of light could pass through a given area at once. I wanted a limit that would hold no matter how finely you patterned the glass.

Each beam gives you one channel if you can set its brightness and phase independently of the others. To turn that count into bits per second, you’d also need to know how fast you could change those settings and how accurately you could read them.

My guess was that you could beat the usual diffraction count at a single frequency, but you’d pay for the extra channels in bandwidth or delay. In the [previous post](https://blueeyedtomato.github.io/the-artificial-postdoc/optical-channels/) I wrote about what happens when you try to get those extra beams through a small hole in a metal plate.

One reason I cared about the channel count was that I wanted to know how thin we could make an optical device that moves light sideways.

## A plate that reverses an image

Take a piece of glass a millimeter square and ten micrometers thick. Project an F onto the front face. I want the same picture on the back, the same size, flipped left to right. We’ll look at both faces in the same direction.

The upright stroke of the F comes in on the left and goes out on the right. The tip of the top bar goes the other way. I can brighten one end of the bar and dim the other, and the plate has to reproduce both changes.

[David Miller](https://arxiv.org/abs/2209.03552) suggested counting the independent signals that have to cross a line drawn down the middle of the picture. Imagine cutting the glass along that line. The cut is a millimeter long and ten micrometers deep. Its area is just one hundredth of a square millimeter.

If the plate stays within the edges of the picture, all the light that changes sides has to cross that cut. A limit on the number of channels per square millimeter would tell us how deep the cut has to be.

## How thin can we make the plate?

I want the same plate to reverse any picture that fits the square, at every vacuum wavelength from 500 to 1,000 nanometers. The designer can arrange the material inside the square as finely as they like.

For a picture one millimeter square, our [computer-assisted calculation](../broadband-thickness/broadband-thickness.pdf#page=7) gives a thickness of **at least 29.2 micrometers**. A wider plate gives light room to go around the ends of the cut. In that case the lower bound drops to **13.7 micrometers**. We don’t know how close a working design can come to either number.

The plate sits in vacuum. It’s lossless and nonmagnetic, with refractive indices between 1 and 2 that stay constant across the band. Empty space between the faces counts toward thickness.

We test both polarizations and every beam that fits the square to the paper’s tolerance, up to a numerical aperture of 0.9. We allow 10% error in the outgoing field amplitude, measured over all directions, and one common phase shift at each frequency.

| Square side (mm) | Trimmed to fit | Any plate width |
| --- | --- | --- |
| 0.1 | — | — |
| 0.5 | 11.3 µm | 4.8 µm |
| 1 | 29.2 µm | 13.7 µm |
| 2 | 65.1 µm | 31.5 µm |

Lower bounds on thickness from Table 2, rounded down. A dash means this calculation gives no positive bound.

## Why the bandwidth matters

Double the side of the picture at the same resolution and you can vary about four times as many spots independently. Almost all of them have to change sides. If the thickness stays the same, the area of the cut only doubles.

I’d expect to need twice the thickness. But that assumes a limit on how many channels can cross each square millimeter. In the [first paper](../optical-channels/paper.html) we found ways to exceed the usual limit at one frequency.

With enough independent beams, I can mix them to cancel the parts of the field that vary slowly across the cut. What’s left varies so rapidly that it takes a lot of energy near the cut to carry power across.

A resonance can store that much energy at one frequency. Over a band, Maxwell’s equations limit the energy stored near the cut, summed over independent one-watt inputs and averaged over frequency. [Qingyun Qian](https://github.com/OpenRSI-Foundation/physics-commons/issues/3000) showed how to count both directions together using reciprocity.

We get a version of [Miller’s proposed limit](https://arxiv.org/abs/2503.00519) averaged over a band. It applies when a substantial share of the available channels must cross nearly intact. For a large square, our [lower bound on thickness](../broadband-thickness/paper.html) grows in proportion to the side of the picture.

At one laser frequency, if the [light traps in the first paper](../optical-channels/supplement.pdf#page=7) work as claimed, we can design a plate for each sufficiently large square and keep the thickness fixed as the square grows. That thickness may be enormous, and we get no guarantee on bandwidth.

## How many bits can you store in the glass?

In the volume paper we considered using a block of glass as a memory. I write a message by patterning the glass. You read it by measuring how the block scatters light.

Divide a cube into little boxes. Fill each with glass or leave it empty. If I halve the side of each box, I get eight times as many places to write a bit. How many of those bits can you read back?

You can illuminate the cube from every direction, in both polarizations. From far away you measure the amplitude and phase of all the outgoing light. We add up the errors across channels and average over the band.

However small you set the error tolerance, I can make the boxes fine enough that [two patterns differing in at least a quarter of the cube](../device-volume-law/device-volume-law.pdf#page=32) agree within that tolerance.

Every time I double the number of patterns you can tell apart, I can store one more bit.

We let the refractive index vary anywhere between 1 and 2. For a cube at least one wavelength across, the [number of readable bits](../device-volume-law/paper.html) grows like the volume in cubic wavelengths, up to logarithmic factors. This assumes a fixed, sufficiently small error tolerance. We use the shortest vacuum wavelength in the band.

If I leave the glass alone, how many independent signals can it hold at once? I took up that question in [How much space does light need?](../space-for-light/paper.html)

The count of readable bits also limits how many different optical processors we can make in a given volume. Fix **N** input and **N** output beams. Specify how much of each input to send to each output and with what phase. Even if the processor has to preserve power for every mixture of inputs, you have N² real parameters to choose.

Two mixing rules that give sufficiently different results require distinguishable devices. For large N, if you choose a power-preserving rule uniformly at random, the [lower bound on volume](../device-volume-law/device-volume-law.pdf#page=5) for almost every choice grows like **N² cubic wavelengths**, up to logarithmic factors. We count a one-wavelength margin and require fixed relative accuracy and a minimum gain over a fixed fraction of the band.

The plate that reverses an image applies the same rule to every picture. The N² estimate for a random rule says little about that particular choice. The 29.2-micrometer bound comes from counting how many independent beams have to cross the middle of the plate.

## Who did what

I’m John Wyrwas. I chose the questions, directed the work and take responsibility for the papers. Anthropic’s Claude Opus 5.6 and Claude Fable 5.2 produced most of the proofs, computations, programs and text. Separate AI instances looked for errors. OpenAI’s GPT-6.3 Astra reviewed earlier drafts and suggested arguments used in the papers. OpenAI Codex helped write this article.

I haven’t checked every line. No human expert has refereed the papers.

## The three preprints

John Wyrwas · Zenodo · December 24, 2026 · Version 1.0

- [Refractive index alone does not limit the number of optical channels at one frequency, but in crystals and long metal holes a large excess survives only in exponentially narrow bands](../optical-channels/paper.html) · [DOI](https://doi.org/10.5281/zenodo.25579879)
- [Why broadband optics needs thickness: a lower bound from Maxwell's equations](../broadband-thickness/paper.html) · [DOI](https://doi.org/10.5281/zenodo.25605358)
- [A volume law for the number of distinguishable optical devices: covering bounds from Maxwell's equations](../device-volume-law/paper.html) · [DOI](https://doi.org/10.5281/zenodo.25605523)
