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

### Code: [`code-07-gen1.pl`](./day-07/code-07-gen1.pl)
> [!NOTE]
> My *naive* (`code-07-gen1.pl`) solution solves **Part 1** but fails miserably on **Part 2**.
> Looks like I actually need to solve a system of linear equations ...

### Output:
```text
SHOVEL --> [17179,18476]
X      --> [?????,?????]
```

---

![aoc2026](./img/aoc2026.png)
