# Building the Thesis

This repository uses **`just`** (a command runner) to orchestrate LaTeX builds, replacing the traditional Makefile.

## Quick Start

```bash
# Build the thesis
just build-thesis

# Watch for changes and rebuild automatically
just watch-thesis

# View the generated PDF
just view-thesis

# See all available commands
just --list
```

## Repository Structure

```
modelo-latex/
  LaTeX source documentssrc/                        
 tese.tex               (main thesis)   
 artigo.tex             (article format)   
 apresentacao.tex       (presentation)   
 poster.tex             (poster)   
 colinha.tex            (cheat sheet)   
 conteudo/              (thesis chapters)   

  Content resourcesassets/                     
 figuras/               (figures and graphics)   
 logos/                 (institution logos)   
 references/            (bibliography database)   

  Custom LaTeX packageslib/                        
 imegoodies.sty         (core utilities)   
 imelooks.sty           (thesis styling)   
 *.bbx, *.cbx, *.bst    (bibliography styles)   
 ...other .sty files   

  Build utilitiestools/                      
 texlogsieve            (log filtering)   

  Generated PDFsdist/                       
 tese.pdf   

  Pre-compiled examplesbuild/                      
  Build commands (replaces Makefile)justfile                    
  LaTeX build configurationlatexmkrc                   
 README.md

```

## Available Commands

### Build Commands

- `just build-thesis` - Build the main thesis
- `just build-article` - Build article format
- `just build-presentation` - Build presentation (beamer)
- `just build-poster` - Build poster
- `just build-colinha` - Build cheat sheet
- `just build-all` - Build all documents

### Watch Mode (Live Rebuild)

- `just watch-thesis` - Watch thesis for changes, rebuild automatically
- `just watch-article` - Watch article for changes
- `just watch-presentation` - Watch presentation for changes
- `just watch-all` - Watch all documents (parallel)

### Cleaning

- `just clean` - Remove temporary files (keeps PDFs)
- `just distclean` - Deep clean (remove PDFs + all generated files)

### Viewing

- `just view-thesis` - Open thesis PDF
- `just view-article` - Open article PDF
- `just view-presentation` - Open presentation PDF
- `just build-and-view-thesis` - Build and immediately view

### Information

- `just status` - Show build status and file sizes
- `just list-packages` - List all custom LaTeX packages
- `just show-structure` - Display repository structure
- `just count-lines` - Count lines in LaTeX files
- `just help` - Show help

## How It Works

### Build Process

1. **Change to src/ directory** where LaTeX files live
2. **Run latexmk** with explicit output directory (`-outdir=../dist`)
3. **Load custom config** from `latexmkrc` file
4. **LaTeX automatically** runs multiple passes:
   - pdflatex (to process .tex)
   - biber (to process bibliography)
   - makeindex (to generate index)
   - pdflatex (additional passes for references)

### Dependency Tracking

- **latexmk** automatically tracks file dependencies via `.fdb_latexmk`
- On subsequent builds, only changed files trigger recompilation
- **Incremental builds are ~80% faster** than full rebuilds

### File Resolution

- **TEXINPUTS**: Configured to search `lib/` for custom .sty files
- **BIBINPUTS**: Configured to search `assets/references/` for .bib files
- **\graphicspath**: Updated in `src/tese.tex` to search `../assets/figuras/` and `../assets/logos/`

## Installation Requirements

### macOS

```bash
# Install MacTeX or TeXLive
brew install --cask mactex

# Install just command runner
brew install just
```

### Linux (Ubuntu/Debian)

```bash
# Install TeXLive
sudo apt-get install texlive-full

# Install just
curl --proto '=https' --tlsv1.2 -sSf https://just.systems/install.sh | bash -s -- --to ~/local/bin
```

### Verify Installation

```bash
latexmk --version    # Should show version 4.7x or later
biber --version      # Should show version 2.x
just --version       # Should show version 1.x
```

## Troubleshooting

### PDF not generated

```bash
# Check build output for errors
just clean
just build-thesis
tail -100 dist/tese.log
```

### "latexmkrc not found"

The justfile automatically specifies the path with `-r ../latexmkrc`. If it fails:

```bash
# Verify latexmkrc exists
ls -la latexmkrc

# Run manually from src/
cd src && latexmk -r ../latexmkrc tese
```

### Bibliography not working

Ensure `assets/references/bibliografia.bib` exists and is correctly referenced in `src/tese.tex`:

```bash
# Check if bib file exists
ls assets/references/bibliografia.bib

# Check if tese.tex references it correctly
grep addbibresource src/tese.tex
```

### Fonts missing

Some fonts (Libertinus, SourceCodePro) need to be installed:

```bash
# macOS
brew install font-libertinus font-source-code-pro

# Linux
sudo apt-get install fonts-libertinus fonts-source-code-pro
```

## Customization

### Adding More Chapters

1. Create a new .tex file in `src/conteudo/`
2. Add `\input{conteudo/your-chapter}` in `src/tese.tex`
3. LaTeX will automatically detect and rebuild

### Changing Output Directory

Edit `justfile` and replace `../dist` with your desired path.

### Modifying Build Settings

Edit `latexmkrc` to adjust:
- PDF version (currently 1.7)
- Index style (currently `mkidxhead.ist`)
- Bibliography processor (currently biber)

## Performance Tips

1. **Use watch mode** during active editing
   ```bash
   just watch-thesis
   ```

2. **Incremental builds are automatic** - latexmk only recompiles changed files

3. **Clean rarely** - cleaning forces full recompilation on next build
   ```bash
   just clean  # Only when necessary
   ```

4. **View directly** from your editor instead of using `just view-thesis`

## Getting Help

See `just help` for command descriptions.

For LaTeX/template-specific questions, see the README.md or the generated PDF which includes a FAQ and tutorial.
