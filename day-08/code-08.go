package main

import (
	"bufio"
	"fmt"
	"math"
	"os"
	"regexp"
	"strconv"
)

const offset int64 = 100000000000000

var (
	seedRE   = regexp.MustCompile(`Seed:\s+([a-z]+)`)
	startRE  = regexp.MustCompile(`Password start:\s+(\d+)`)
	lengthRE = regexp.MustCompile(`Password length:\s+(\d+)`)
)

var seed string
var pwStart, pwLength int64

func appendReversedSlice(dst *[]byte, src []byte, lo, hi int64) {
	for i := hi; i >= lo; i-- {
		idx := i
		if idx < 0 {
			idx += int64(len(src))
		}
		if idx >= 0 && idx < int64(len(src)) {
			*dst = append(*dst, src[idx])
		} else {
			*dst = append(*dst, 0)
		}
	}
}

func perlSliceString(src []byte, lo, hi int64) string {
	var result []byte
	for i := lo; i <= hi; i++ {
		idx := i
		if idx < 0 {
			idx += int64(len(src))
		}
		if idx >= 0 && idx < int64(len(src)) && src[idx] != 0 {
			result = append(result, src[idx])
		}
	}
	return string(result)
}

func readInput() error {
	scanner := bufio.NewScanner(os.Stdin)
	for scanner.Scan() {
		line := scanner.Text()
		if m := seedRE.FindStringSubmatch(line); m != nil {
			seed = m[1]
		} else if m := startRE.FindStringSubmatch(line); m != nil {
			value, err := strconv.ParseInt(m[1], 10, 64)
			if err != nil {
				return err
			}
			pwStart = value
		} else if m := lengthRE.FindStringSubmatch(line); m != nil {
			value, err := strconv.ParseInt(m[1], 10, 64)
			if err != nil {
				return err
			}
			pwLength = value
		}
	}
	if err := scanner.Err(); err != nil {
		return err
	}
	if len(seed) < 2 {
		return fmt.Errorf("Invalid input")
	}
	return nil
}

func crackPassword(pwStart int64) error {
	src := []byte(seed)
	var dst []byte
	var i int64
	virtualLen := int64(len(src))
	targetLen := pwStart + pwLength - 1
	for {
		i++
		virtualLen += i
		if float64(virtualLen) < 4*math.Sqrt(float64(targetLen)) {
			appendReversedSlice(&src, src, i-1, 2*i-2)
		}
		if virtualLen >= targetLen {
			appendReversedSlice(&dst, src, i-2, 2*i-4)
			appendReversedSlice(&dst, src, i-1, 2*i-2)
			break
		}
	}
	start := pwStart + int64(len(dst)) - virtualLen - 1
	password := perlSliceString(dst, start, start+pwLength-1)
	fmt.Printf("password(%s,%d,%d): %s\n", seed, pwStart, pwLength, password)
	return nil
}

func main() {
	if err := readInput(); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	crackPassword(pwStart)
	crackPassword(pwStart + offset)
}
