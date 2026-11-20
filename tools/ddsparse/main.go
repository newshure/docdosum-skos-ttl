// 독도섬 vocab.Parse 로 읽기 시험 (parse.go 를 복사해 씀, 원본 소스는 고치지 않음)
package main

import (
	"fmt"
	"os"
	"ddsparse/vocab"
)

const skos = "http://www.w3.org/2004/02/skos/core#"

func main() {
	bad := 0
	for _, f := range os.Args[1:] {
		fh, err := os.Open(f)
		if err != nil { fmt.Println("FAIL", f, err); bad++; continue }
		n, concepts, pref := 0, 0, 0
		err = vocab.Parse(fh)(func(t vocab.Triple) error {
			n++
			if t.P == "http://www.w3.org/1999/02/22-rdf-syntax-ns#type" && t.O.Value == skos+"Concept" { concepts++ }
			if t.P == skos+"prefLabel" { pref++ }
			return nil
		})
		fh.Close()
		if err != nil { fmt.Println("FAIL docdosum-parse", f, err); bad++; continue }
		fmt.Printf("ok   docdosum-parse %s triples=%d concepts=%d prefLabels=%d\n", f, n, concepts, pref)
	}
	if bad > 0 { os.Exit(1) }
}
