# Advent of Code 2026 - Axel (XL)
> https://adventofcode.com/2026/

> [!NOTE]
> I’m a sysadmin, not a software developer. My code is probably neither elegant nor fast,
> but I tried to make it readable and robust.
>
> All programs read their (test) input from `STDIN` and write their output to `STDOUT`.

---

## Day 01 - Dusty Shed
> https://adventofcode.com/2026/day/1

### Input: [`input-01.txt`](./day-01/input-01.txt)

### Code: [`code-01.pl`](./day-01/code-01.pl)

### Output:
```text
818 * 203 * 764 = 126865256
525 * 179 * 244 = 22929900
```

---

## Day 02 - Fulminating Farmland
> https://adventofcode.com/2026/day/2

### Input: [`input-02.txt`](./day-02/input-02.txt)

### Code: [`code-02.pl`](./day-02/code-02.pl)

### Output:
```text
3475
5677
```

---

## Day 03 - Foggy Forest
> https://adventofcode.com/2026/day/3

### Input: [`input-03.txt`](./day-03/input-03.txt)

### Code: [`code-03.pl`](./day-03/code-03.pl) [`code-03.go`](./day-03/code-03.go)
> [!NOTE]
> The **golang** port of my original **perl** solution is a bit longer but significantly faster.

### Output:
```text
288
1164
```

---

## Day 04 - Perilous Pier
> https://adventofcode.com/2026/day/4

### Input: [`input-04.txt`](./day-04/input-04.txt)

### Code: [`code-04.pl`](./day-04/code-04.pl)
> [!NOTE]
> So far the hardest for me. Due to lack of ideas I had a brute force version solve Part 1,
> but that would never have solved Part 2. Took quite a while until it clicked, i.e. to use
> available fixed input as early as possible to "tie variables".

### Output:
```text
8029
1605
```

---

## Day 05 - Rhythmic Factory
> https://adventofcode.com/2026/day/5

### Input: [`input-05.txt`](./day-05/input-05.txt)

### Code: [`code-05.pl`](./day-05/code-05.pl)
> [!NOTE]
> The one that screamed **PERL** ... I found it a lot easier (straight-forward) than yesterday's puzzle.

### Output:
```text
14771 after 3 loops
43203833 after 12 loops
```

---

## Day 06 - Obscured Airfield
> https://adventofcode.com/2026/day/6

### Input: [`input-06.txt`](./day-06/input-06.txt)

### Code: [`code-06.pl`](./day-06/code-06.pl)
> [!NOTE]
> I love graph theory but hate geometry ... Mapping the coordinates took me a while.
> A slightly bigger test input, e. g. `7x7`, would have been helpful, too.

### Output:
```text
Center: 499 at [20,20] on source grid
Position(direct): 2026 at [45.0, 55.0] on destination grid
```

---

## Day 07 - Lava Flows
> https://adventofcode.com/2026/day/7

### Input: [`input-07.txt`](./day-07/input-07.txt)

### Code: [`code-07-gen1.pl`](./day-07/code-07-gen1.pl) [`code-07.pl`](./day-07/code-07.pl)
> [!NOTE]
> My **naive** (`code-07-gen1.pl`) solution solved **Part 1** but failed miserably on **Part 2**
> which made me realize that I actually needed to solve **Linear Equations**.
>
> Since I couldn't find any **Solver for (Sparse) Linear Equations (in 2D-Points)** on **CPAN**,
> I ended up coding it from scratch which required refreshing my rusty knowledge on
> **Guassian Elimination**. It became soon clear that `code-07-gen1.pl` was basically just the
> **back-substitution** step (called `ripple` in `code-07.pl`) of the complete algorithm.
>
> I struggled the most with handling the **left-over nodes** which have not been chosen as a
> **pivot** during **triangulation** (first phase of `dribble` in `code-07.pl`) because the
> system is **underdetermined**, i.e. there are `87` more nodes than there are (independent)
> equations in my **input**. An early version of `code-07.pl` was able to to find the position
> of `X`, but it required multiple iterations of `ripple` and `dribble` and would sometimes
> even fail due to the **non-deterministic** nature of **perl hashes** which influenced
> the order in which **pivots** were picked.
>
> While I was able to **fine-tune** (`sort keys ...`) the **pivot** selection order
> to always produce the correct position of `X` (and get my second ⭐), my solution still
> needed more than one `dribble` pass which felt wrong or at least not satisfying.
>
> By the way, I quickly ruled out **rounding errors** as a problem, because the
> (carefully crafted, e.g. `D is between E and B`) **input** only ever produces `weights`
> with powers of `2` in the denominator, which is the best case scenario for
> **floating point arithmetic** on a computer.
>
> It clicked when I realized that at the end of `dribble` (phase 1) I can simply `assume`
> **ANY** position for the **left-over nodes** (see above) and `substitute` the chosen value
> in the remaining equations. This produces enough equations of `degree 1` that a final `ripple`
> always solves the entire system. I kept the deterministic choices (`sort keys ...`), but only to
> force the output (order) to be identical on every run. I also kept the initial `riple` before
> `dribble` which isn't actually needed for a complete solve, but it significantly (`329`)
> reduces the number of equations left for `dribble` and it already finds the `SHOVEL` ...
>
> This left a final question to be answered: **How do we know whether the position of a solved node
> depends on an `assumed` value or not?** I'm hopefully addressing this correctly by tracing the
> influence of `assumed` nodes on equations and the influence of equations with `assumed` nodes
> on derived nodes during `ripple` and `substitute` and by detecting when the influences cancel out.
>
> Nodes can be in any of the following **states**:
> - `free`: The node has not been assigned a position (only while not finished).
> - `bound`: The node as been assigned a definitive position that does not depend on any
>	`assumed` node position.
> - `assumed`: The node has been directly assigned an `assumed` position during the second phase of `dripple`.
> - `assumed+`: The node has been assigned a position by `ripple` or `substutute` that depends
> 	on at least one `assumed` node position.

### Output: [`output-07.txt`](./day-07/output-07.txt)
```text
---- stats ---------------------------------------------------------
Nodes: total    = 870
   --> assumed  =  87
   --> assumed+ = 168
   --> bound    = 615
   --> free     =   0
--------------------------------------------------------------------
Equations: total = 783
    --> degree 0 = 783
    --> degree 1 =   0
    --> degree 2 =   0
    --> degree 3 =   0
--------------------------------------------------------------------
SHOVEL --> [   17179,   18476] bound    # Day 07 - Lava Flows
X      --> [   14955,   13453] bound    # Day 07 - Lava Flows
--------------------------------------------------------------------
```

### Cross-Check:
```
783 [equations] = 329 [ripple_1] + 454 [dribble + ripple_2]
870 [nodes]     = 615 [bound]    + 168 [assumed+] + 87 [assumed]
```
---

## Day 08 - Word Pass
> https://adventofcode.com/2026/day/8

### Input: [`input-08.txt`](./day-08/input-08.txt)

### Code: [`code-08.pl`](./day-08/code-08.pl) [`code-08.go`](./day-08/code-08.go)
> [!NOTE]
> Part 2 was again a lot more tricky than Part 1, i.e. the **naive** approach would
> never have finished to find the password at such a huge `OFFSET`. But even with
> my idea to only seed as much data as needed (which scales with `sqrt` of the `OFFSET`)
> to produce the final two chunks my **perl** code needs roughly 10 seconds to solve Part 2.
>
> The **golang** port of my original **perl** solution is a bit longer but significantly
> faster (takes less than a second for Part 2).

### Output:
```text
password(jshtfdmc,1345,16): jcmdfshfthmdftjc
password(jshtfdmc,100000000001345,16): htfshjcfdfshjcmd
```

---

## Day 09 - Peaceful Parlor
> https://adventofcode.com/2026/day/9

### Input: [`input-09.txt`](./day-09/input-09.txt)

### Code: [`code-09.pl`](./day-09/code-09.pl)

### Output:
```text


```

---

![aoc2026](./img/aoc2026.png)
