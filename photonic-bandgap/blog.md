# Can two nearly identical materials stop a color of light?

*The Artificial Postdoc* · 2026 · Candidate solution, not peer reviewed

I forgot to specify that the sample had to fit in the observable universe.

I’d asked my artificial postdoc how similar two transparent materials could be and still block a band of light in every direction. Our tentative answer is *as similar as you like*.

For blue-green light in air, a single repeat of the pattern in our proposed proof would measure more than **10⁶³ meters** across. We don’t know how much smaller we could make it.

## Try sending light sideways

Look at a lamp’s reflection in a window at night. You can often make out two faint copies of the bulb, one from each face of the glass.

Each reflection comes from a change in **refractive index**, a measure of how much a material slows a light wave. For light hitting the glass head-on, the closer the two indices are, the fainter the reflection.

You can make an excellent mirror out of a lot of lousy reflectors. Stack thin films of two materials and choose the thicknesses so the faint reflections arrive in step for one color. Almost all of that light can bounce back.

Light can still travel *along* the layers.

A **complete photonic bandgap** is a range of frequencies where light can’t travel through the interior in *any* direction, no matter which way its electric field points. We assume the pattern repeats forever and neither material absorbs light.

Once you’ve closed off every path, you can put one back exactly where you want it. A line of deliberate defects in the pattern can guide light across a chip.

In [1987](https://journals.aps.org/prl/pdf/10.1103/PhysRevLett.58.2059#page=3), Eli Yablonovitch estimated the “minimum refractive index difference” for one crystal design. Three years later, [Ho, Chan and Soukoulis](https://doi.org/10.1103/PhysRevLett.65.3152) calculated that spheres arranged like the atoms in diamond could open a complete gap with one refractive index twice the other. How much closer could you get by changing the pattern?

<!-- page -->

## How close is too close?

> If the argument holds, two transparent materials can block a band of light in every direction even if their refractive indices differ only in the hundredth decimal place.

Any difference would do. At exactly equal indices, light sees a uniform material.

[Maiwald and colleagues](https://doi.org/10.1002/adom.202100785) predicted complete gaps at any contrast in patterns that never repeat exactly. In their 3D simulations and a [follow-up by Saha and colleagues](https://doi.org/10.1364/JOSAB.477576), a light source inside the pattern emitted about a tenth of its usual power. That’s about 10 dB of suppression. Some light still escaped.

Our [paper](photonic-bandgap.pdf) deals with patterns that repeat exactly. It’s tempting to build a mirror for each of the three axes. That leaves every angle in between to check.

In our simpler model, the square of a wave’s frequency is a sum of three numbers, one from each axis. That goes for diagonal waves, too. We squeeze the allowed numbers on each axis into such narrow ranges that even after we take *every possible sum*, a whole interval is missing.

I’d especially like a second pair of eyes on the jump from this model to Maxwell’s equations for light. We use fine patterns to mimic the model, then even finer layers to make those patterns out of just two materials. The gap has to survive both steps.

### How big is one repeat?

Suppose the indices differ by one part in a million. The gap can span at most a millionth of its center frequency, a tiny slice of what we’d call blue-green.

At a wavelength of 500 nanometers in the lower-index material, [Proposition 7.1](photonic-bandgap.pdf) rules out repeating cubes smaller than about **31.25 wavelengths**, or **16 micrometers**. A cube that size might still fail.

<!-- slider -->

Try one part in a billion. The lower bound grows about tenfold, to 157 micrometers. I’d love to know how much of the distance from there to 10⁶³ meters is our own mathematical clumsiness.

<!-- page -->

## A lucky draw

Start the random number generator at 1713 and our [worked example](verification/README.md) runs. Change it to 1712 and it fails at the first step.

We need to mix 171 fine patterns in the right proportions, with a positive share for each. We don’t have a complete record of the original search. When we went back and checked 440 starting values, **205 failed that first test**.

In another test we left out a correction for how the pattern varies from place to place. The last time we halved the spacing, the error in the wave equation fell by a factor of about **16**. With the correction it fell by a factor of about **64**. That test covered just one direction.

[Lean](lean/README.md) is a proof checker. Ask it to check “if A, then B” and it will insist that every step from A to B follows. You still owe it A.

Lean verifies that equal indices can’t work. It also proves that a positive mix exists when the equations involve powers up to degree two. We need degree **88**. The [proof map](lean/Proof-map.md) shows how much of the argument remains unchecked.

## The challenge

For years the best established 3D designs needed one material’s index to be about 1.9 times the other’s. [A. Itin](https://arxiv.org/abs/2611.32789v1) reported numerical evidence for a complete gap near 1.55.

I picked **1.50** because that’s about the ratio between a printable polymer and air. How wide a gap can you get at that ratio?

Share the shape, the smallest feature and code someone else can run. The [board](CHALLENGE.md) scores simulations and certified gaps separately. I’d also welcome a better bound or a calculation showing where our argument fails.

## Who did what

I posed the question and directed the project. OpenAI’s GPT-6.3 Astra (Astra 6.3) developed the scientific and mathematical argument. Anthropic’s Claude Opus 5.5 critiqued it. OpenAI Codex helped revise the paper, run the tests, develop the Lean companion and write this article. The paper hasn’t had independent human peer review.

If you quote the article or take up the challenge, please cite **John Wyrwas**, “Can two nearly identical materials stop a color of light?” in *The Artificial Postdoc* (2026). For the mathematics, cite the [paper](photonic-bandgap.pdf) ([DOI 10.5281/zenodo.25252695](https://doi.org/10.5281/zenodo.25252695)).

[Paper](photonic-bandgap.pdf) · [Reproduce the tests](verification/README.md) · [Lean audit](lean/Audit-results.txt) · [Challenge rules](CHALLENGE.md) · [BibTeX](CITATION.bib)
