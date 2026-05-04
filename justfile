# Justfile for LaTeX thesis build automation

set shell := ["bash", "-c"]

default:
    @just --list

# Internal helper recipes (not user-facing, prefixed with @)

@thesis:
    cd src && latexmk -r ../latexmkrc -outdir=../dist -auxdir=../dist tese

@article:
    cd src && latexmk -r ../latexmkrc -outdir=../dist -auxdir=../dist artigo

@presentation:
    cd src && latexmk -r ../latexmkrc -outdir=../dist -auxdir=../dist apresentacao

@poster:
    cd src && latexmk -r ../latexmkrc -outdir=../dist -auxdir=../dist poster

@colinha:
    cd src && latexmk -r ../latexmkrc -outdir=../dist -auxdir=../dist colinha

# Build commands

build-thesis:
    @echo "🔨 Building thesis..."
    @just thesis
    @echo "✓ Thesis built: dist/tese.pdf"

build-article:
    @echo "🔨 Building article..."
    @just article
    @echo "✓ Article built: dist/artigo.pdf"

build-presentation:
    @echo "🔨 Building presentation..."
    @just presentation
    @echo "✓ Presentation built: dist/apresentacao.pdf"

build-poster:
    @echo "🔨 Building poster..."
    @just poster
    @echo "✓ Poster built: dist/poster.pdf"

build-colinha:
    @echo "🔨 Building cheat sheet..."
    @just colinha
    @echo "✓ Cheat sheet built: dist/colinha.pdf"

build-all: build-thesis build-article build-presentation build-poster build-colinha
    @echo ""
    @echo "✓✓✓ All documents built successfully ✓✓✓"

# Watch mode commands

watch-thesis:
    @echo "👁️  Watching thesis for changes..."
    cd src && latexmk -r ../latexmkrc -pvc -outdir=../dist -auxdir=../dist tese

watch-article:
    @echo "👁️  Watching article for changes..."
    cd src && latexmk -r ../latexmkrc -pvc -outdir=../dist -auxdir=../dist artigo

watch-presentation:
    @echo "👁️  Watching presentation for changes..."
    cd src && latexmk -r ../latexmkrc -pvc -outdir=../dist -auxdir=../dist apresentacao

# Clean commands

clean:
    @echo "🧹 Cleaning temporary files..."
    cd src && latexmk -r ../latexmkrc -c -outdir=../dist -auxdir=../dist tese artigo apresentacao poster colinha
    @echo "✓ Clean complete"

distclean:
    @echo "🗑️  Deep cleaning..."
    cd src && latexmk -r ../latexmkrc -C -outdir=../dist -auxdir=../dist tese artigo apresentacao poster colinha
    rm -rf dist/*.pdf dist/*.synctex.gz
    @echo "✓ Deep clean complete"

# View commands

view-thesis:
    @if [ -f dist/tese.pdf ]; then open dist/tese.pdf; else echo "❌ dist/tese.pdf not found. Run: just build-thesis"; fi

view-article:
    @if [ -f dist/artigo.pdf ]; then open dist/artigo.pdf; else echo "❌ dist/artigo.pdf not found. Run: just build-article"; fi

view-presentation:
    @if [ -f dist/apresentacao.pdf ]; then open dist/apresentacao.pdf; else echo "❌ dist/apresentacao.pdf not found. Run: just build-presentation"; fi

# Info commands

status:
    @echo "=== Build Status ==="
    @echo ""
    @echo "📄 Thesis:"
    @[ -f dist/tese.log ] && echo "  ✓ Built" || echo "  ○ Not built yet"
    @[ -f dist/tese.pdf ] && ls -lh dist/tese.pdf | awk '{print "  ✓ PDF: " $9 " (" $5 ")"}' || echo "  ○ PDF not found"
    @echo ""
    @echo "📄 Article:"
    @[ -f dist/artigo.log ] && echo "  ✓ Built" || echo "  ○ Not built yet"
    @[ -f dist/artigo.pdf ] && ls -lh dist/artigo.pdf | awk '{print "  ✓ PDF: " $9 " (" $5 ")"}' || echo "  ○ PDF not found"
    @echo ""
    @echo "📄 Presentation:"
    @[ -f dist/apresentacao.log ] && echo "  ✓ Built" || echo "  ○ Not built yet"
    @[ -f dist/apresentacao.pdf ] && ls -lh dist/apresentacao.pdf | awk '{print "  ✓ PDF: " $9 " (" $5 ")"}' || echo "  ○ PDF not found"
    @echo ""

list-packages:
    @echo "=== Custom LaTeX Packages in lib/ ==="
    @ls -1 lib/*.sty lib/*.bbx lib/*.cbx lib/*.bst lib/*.ist 2>/dev/null | xargs -I {} basename {} | sort

show-structure:
    @echo "=== Repository Structure ==="
    @tree -L 2 -I '.git' || find . -maxdepth 2 -type d | grep -v ".git" | sort

count-lines:
    @echo "=== Line Counts ==="
    @wc -l src/*.tex src/conteudo/*.tex 2>/dev/null | tail -1 | awk '{print "Total LaTeX lines: " $1}'
    @wc -l assets/references/*.bib 2>/dev/null | tail -1 | awk '{print "Total BibTeX lines: " $1}'

help:
    @echo "=== Thesis Build System ==="
    @echo ""
    @echo "📚 QUICK START:"
    @echo "  just build-thesis          - Build thesis PDF"
    @echo "  just watch-thesis          - Auto-rebuild on changes"
    @echo "  just view-thesis           - View thesis PDF"
    @echo ""
    @echo "📦 ALL FORMATS:"
    @echo "  just build-all             - Build all documents"
    @echo ""
    @echo "🧹 CLEANING:"
    @echo "  just clean                 - Remove temp files"
    @echo "  just distclean             - Remove all generated files"
    @echo ""
    @echo "💡 INFO:"
    @echo "  just status                - Show build status"
    @echo "  just list-packages         - List custom packages"
    @echo "  just show-structure        - Show directory structure"
    @echo "  just count-lines           - Count LaTeX lines"
    @echo ""
    @echo "Available documents:"
    @echo "  thesis, article, presentation, poster, colinha"
