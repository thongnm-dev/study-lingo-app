package modules_test

import (
	"go/parser"
	"go/token"
	"io/fs"
	"path/filepath"
	"slices"
	"strconv"
	"strings"
	"testing"
)

const root = "github.com/thongnm-dev/study-lingo-app/langloop/src/apps/api/internal/modules/"

// allowed là chiều phụ thuộc giữa các module, theo mục 5 của docs/06-architecture/system-architecture.md.
var allowed = map[string][]string{
	"identity": nil, "content": nil, "gamification": nil, "notification": nil,
	"learning": {"content", "identity"}, "exam": {"content", "identity"},
	"langen": {"content", "learning", "identity"},
	"langja": {"content", "learning", "identity"},
	"langzh": {"content", "learning", "identity"},
}

// violation trả lý do nếu tệp thuộc module from không được nhập path.
func violation(from, path string) string {
	rest, ok := strings.CutPrefix(path, root)
	if !ok {
		return ""
	}
	to, inner, nested := strings.Cut(rest, "/")
	deps, known := allowed[from]
	switch {
	case from == to:
		return ""
	case !known:
		return "module chưa có trong bảng ranh giới"
	case !slices.Contains(deps, to):
		return "sai chiều phụ thuộc"
	case nested:
		return "chỉ được nhập gói gốc của module, không nhập " + inner
	}
	return ""
}

func TestModules_Boundaries(t *testing.T) {
	err := filepath.WalkDir(".", func(path string, d fs.DirEntry, err error) error {
		if err != nil || d.IsDir() || !strings.HasSuffix(path, ".go") || !strings.Contains(path, string(filepath.Separator)) {
			return err
		}
		file, err := parser.ParseFile(token.NewFileSet(), path, nil, parser.ImportsOnly)
		if err != nil {
			return err
		}
		from, _, _ := strings.Cut(filepath.ToSlash(path), "/")
		for _, imp := range file.Imports {
			target, err := strconv.Unquote(imp.Path.Value)
			if err != nil {
				return err
			}
			if why := violation(from, target); why != "" {
				t.Errorf("%s nhập %s: %s", path, target, why)
			}
		}
		return nil
	})
	if err != nil {
		t.Fatal(err)
	}
}

func TestViolation(t *testing.T) {
	tests := []struct {
		from, to string
		bad      bool
	}{
		{"langja", "learning", false}, {"langja", "langja/service", false}, {"langja", "langzh", true},
		{"langja", "learning/repository", true}, {"gamification", "learning", true}, {"moi", "content", true},
	}
	for _, tt := range tests {
		if got := violation(tt.from, root+tt.to); (got != "") != tt.bad {
			t.Errorf("%s -> %s: %q", tt.from, tt.to, got)
		}
	}
}
