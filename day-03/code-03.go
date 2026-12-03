package main

import (
	"bufio"
	"fmt"
	"os"
)

var grid [][]rune
var size int

func tree(i, j int) bool {
	if (i < 0) || (i >= size) || (j < 0) || (j >= size) {
		return false
	}
	return grid[i][j] == '#'
}

func main() {
	input := bufio.NewScanner(os.Stdin)
	for input.Scan() {
		grid = append(grid, []rune(input.Text()))
	}
	if input.Err() != nil {
		os.Exit(1)
	}
	size = len(grid)

	for rotate := range 2 {
		squares := 0
		for i := range size {
			for j := range size {
				if !tree(i, j) { // top-left (stays fixed)
					continue
				}
				// Check for squares to the right and down with trees s steps apart
				for s := 1; (i+s < size) || (j+s < size); s++ {
					for a := 0; (a < 1) || ((rotate > 0) && (a < s)); a++ {
						// Part 1: s == a + b with a == 0 and b == s (angle == 0)
						// Part 2: s == a + b with a >= 0 and b > 0  (0 <= angle < 90)
						b := s - a
						if !tree(i+a, j+b) { // top-right (rotated)
							continue
						}
						if !tree(i+b, j-a) { // bottom-left (rotated)
							continue
						}
						if !tree(i+a+b, j-a+b) { // bottom-right (rotated)
							continue
						}
						squares++
					}
				}
			}
		}
		fmt.Println(squares)
	}
}
