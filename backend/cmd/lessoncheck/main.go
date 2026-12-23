// Lệnh lessoncheck kiểm tra tệp bài học trước khi nhập.
//
//	go run ./cmd/lessoncheck tệp.yaml [tệp.yaml ...]
package main

import (
	"fmt"
	"os"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/lessonfile"
)

func main() {
	if len(os.Args) < 2 {
		fmt.Fprintln(os.Stderr, "cách dùng: lessoncheck tệp.yaml [tệp.yaml ...]")
		os.Exit(2)
	}
	failed := false
	for _, path := range os.Args[1:] {
		data, err := os.ReadFile(path)
		if err != nil {
			fmt.Fprintln(os.Stderr, err)
			failed = true
			continue
		}
		problems := lessonfile.Check(data)
		for _, p := range problems {
			fmt.Printf("%s: %s\n", path, p)
		}
		if len(problems) > 0 {
			failed = true
			continue
		}
		fmt.Printf("%s: hợp lệ\n", path)
	}
	if failed {
		os.Exit(1)
	}
}
