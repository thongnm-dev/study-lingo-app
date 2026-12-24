// Package lessonimport nhập tệp bài học của ba ngôn ngữ vào cơ sở dữ liệu.
package lessonimport

import (
	"context"
	"crypto/sha256"
	"encoding/hex"
	"errors"
	"fmt"
	"io/fs"
	"os"
	"path/filepath"
	"strings"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/lessonfile"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content"
	langen "github.com/thongnm-dev/study-lingo-app/backend/internal/modules/langen/service"
	langja "github.com/thongnm-dev/study-lingo-app/backend/internal/modules/langja/service"
	langzh "github.com/thongnm-dev/study-lingo-app/backend/internal/modules/langzh/service"
)

// Importer nhập bài học. MediaDir là nơi chép bản thu vào.
type Importer struct {
	Pool     *pgxpool.Pool
	Catalog  *content.Module
	MediaDir string
	// Report nhận từng dòng thông báo cho người chạy lệnh.
	Report func(string)
}

// file là một tệp đã đọc và kiểm tra.
type file struct {
	path string
	doc  lessonfile.Document
}

func (f file) header() lessonfile.Header {
	switch {
	case f.doc.English != nil:
		return f.doc.English.Header
	case f.doc.Japanese != nil:
		return f.doc.Japanese.Header
	case f.doc.Chinese != nil:
		return f.doc.Chinese.Header
	}
	o := f.doc.Outline
	return lessonfile.Header{Language: o.Language, Level: o.Level, Status: o.Status, Author: o.Author, Reviewer: o.Reviewer}
}

// Run nhập các tệp và thư mục. Một tệp sai thì không tệp nào được ghi.
func (im *Importer) Run(ctx context.Context, paths []string) error {
	files, err := im.read(paths)
	if err != nil {
		return err
	}
	levels, err := im.levels(ctx)
	if err != nil {
		return err
	}
	// Chép bản thu trước giao dịch. Khóa tính từ nội dung nên chép thừa không gây hại.
	sounds := make([]map[string]content.Asset, len(files))
	for i, f := range files {
		if sounds[i], err = im.copyAudio(f); err != nil {
			return fmt.Errorf("%s: %w", f.path, err)
		}
	}
	return pgx.BeginFunc(ctx, im.Pool, func(tx pgx.Tx) error {
		type saved struct {
			file
			unit   uuid.UUID
			writer *content.Writer
		}
		var lessons []saved
		for i, f := range files {
			h := f.header()
			level, ok := levels[levelKey(h.Language, h.Level)]
			if !ok {
				return fmt.Errorf("%s: không có cấp %q của ngôn ngữ %s", f.path, h.Level, h.Language)
			}
			w, err := content.NewWriter(ctx, tx, h, level, sounds[i])
			if err != nil {
				return fmt.Errorf("%s: %w", f.path, err)
			}
			unit, err := write(ctx, tx, w, f.doc)
			if err != nil {
				return fmt.Errorf("%s: %w", f.path, err)
			}
			if f.doc.Outline == nil {
				lessons = append(lessons, saved{file: f, unit: unit, writer: w})
			}
			im.Report(fmt.Sprintf("%s: đã ghi (%s)", f.path, h.Status))
		}
		// Điều kiện học ghi sau cùng, để các tệp trong một lần nhập trỏ được tới nhau.
		for _, l := range lessons {
			if err := im.require(ctx, l.writer, l.header(), l.unit, l.path); err != nil {
				return fmt.Errorf("%s: %w", l.path, err)
			}
		}
		return nil
	})
}

// read đọc và kiểm tra mọi tệp. Danh sách chương đứng trước bài.
func (im *Importer) read(paths []string) ([]file, error) {
	var names []string
	for _, p := range paths {
		err := filepath.WalkDir(p, func(path string, d fs.DirEntry, err error) error {
			if err == nil && !d.IsDir() && (path == p || filepath.Ext(path) == ".yaml") {
				names = append(names, path)
			}
			return err
		})
		if err != nil {
			return nil, fmt.Errorf("find lesson files: %w", err)
		}
	}
	var outlines, lessons []file
	failed := false
	for _, name := range names {
		data, err := os.ReadFile(name) //nolint:gosec // người chạy lệnh chọn tệp
		if err != nil {
			return nil, fmt.Errorf("read lesson file: %w", err)
		}
		doc, problems := lessonfile.Parse(data)
		for _, p := range problems {
			im.Report(fmt.Sprintf("%s: %s", name, p))
			failed = true
		}
		if doc.Outline != nil {
			outlines = append(outlines, file{name, doc})
		} else {
			lessons = append(lessons, file{name, doc})
		}
	}
	if failed {
		return nil, errors.New("có tệp chưa hợp lệ, chưa ghi gì vào cơ sở dữ liệu")
	}
	if len(names) == 0 {
		return nil, errors.New("không tìm thấy tệp .yaml nào")
	}
	return append(outlines, lessons...), nil
}

// levelKey bỏ khoảng trắng trong mã cấp: tệp ghi HSK1, danh mục ghi HSK 1.
func levelKey(lang, code string) string { return lang + "/" + strings.ReplaceAll(code, " ", "") }

func (im *Importer) levels(ctx context.Context) (map[string]uuid.UUID, error) {
	languages, err := im.Catalog.Languages(ctx)
	if err != nil {
		return nil, err
	}
	levels := map[string]uuid.UUID{}
	for _, l := range languages {
		for _, level := range l.Levels {
			levels[levelKey(l.Code, level.Code)] = level.ID
		}
	}
	return levels, nil
}

func write(ctx context.Context, tx pgx.Tx, w *content.Writer, doc lessonfile.Document) (uuid.UUID, error) {
	switch {
	case doc.English != nil:
		return langen.ImportLesson(ctx, tx, w, *doc.English)
	case doc.Japanese != nil:
		return langja.ImportLesson(ctx, tx, w, *doc.Japanese)
	case doc.Chinese != nil:
		return langzh.Import(ctx, tx, w, *doc.Chinese)
	case doc.Outline.Language == "en":
		return uuid.Nil, langen.ImportOutline(ctx, tx, w, *doc.Outline)
	default:
		return uuid.Nil, langja.ImportOutline(ctx, tx, w, *doc.Outline)
	}
}

// require nối bài với các bài phải học trước. Bản nháp được phép trỏ tới bài chưa soạn.
func (im *Importer) require(ctx context.Context, w *content.Writer, h lessonfile.Header, unit uuid.UUID, path string) error {
	var ids []uuid.UUID
	for _, slug := range h.Requires {
		target := slug
		if h.Language == "zh" {
			target = langzh.LastStep(slug)
		}
		found, err := w.Find(ctx, target)
		if err != nil {
			return err
		}
		switch {
		case found == nil && h.Status == content.Published:
			return fmt.Errorf("bài %q trong requires chưa được nhập", slug)
		case found == nil:
			im.Report(fmt.Sprintf("%s: bỏ qua điều kiện %q vì bài đó chưa được nhập. Nhập lại tệp này khi đã có", path, slug))
			continue
		case h.Status == content.Published && found.Status != content.Published:
			return fmt.Errorf("bài %q trong requires chưa phát hành", slug)
		}
		ids = append(ids, found.ID)
	}
	return w.SetRequires(ctx, unit, ids)
}

// copyAudio chép các bản thu của một tệp vào kho. Đường dẫn trong tệp tính từ thư mục chứa tệp đó.
func (im *Importer) copyAudio(f file) (map[string]content.Asset, error) {
	assets := map[string]content.Asset{}
	for _, a := range f.header().Audio {
		if a.File == "" {
			continue
		}
		ext := strings.ToLower(filepath.Ext(a.File))
		mime, ok := content.MediaTypes[ext]
		if !ok {
			return nil, fmt.Errorf("âm thanh %q phải là mp3, m4a hoặc wav", a.ID)
		}
		data, err := os.ReadFile(filepath.Join(filepath.Dir(f.path), filepath.FromSlash(a.File))) //nolint:gosec // người chạy lệnh chọn tệp
		if err != nil {
			return nil, fmt.Errorf("âm thanh %q: %w", a.ID, err)
		}
		sum := sha256.Sum256(data)
		checksum := hex.EncodeToString(sum[:])
		key := checksum[:32] + ext
		if err := store(filepath.Join(im.MediaDir, key), data); err != nil {
			return nil, err
		}
		assets[a.ID] = content.Asset{Key: key, Mime: mime, Checksum: checksum, License: a.License}
	}
	return assets, nil
}

// store ghi qua tệp tạm, để máy chủ không bao giờ trả một bản thu mới chép dở.
func store(path string, data []byte) error {
	if _, err := os.Stat(path); err == nil {
		return nil
	}
	dir := filepath.Dir(path)
	if err := os.MkdirAll(dir, 0o755); err != nil { //nolint:gosec // bản thu là nội dung công khai
		return fmt.Errorf("create media directory: %w", err)
	}
	tmp, err := os.CreateTemp(dir, "import-*")
	if err != nil {
		return fmt.Errorf("create media file: %w", err)
	}
	_, err = tmp.Write(data)
	err = errors.Join(err, tmp.Chmod(0o644), tmp.Close())
	if err == nil {
		err = os.Rename(tmp.Name(), path)
	}
	if err != nil {
		return errors.Join(fmt.Errorf("write media file: %w", err), os.Remove(tmp.Name()))
	}
	return nil
}
