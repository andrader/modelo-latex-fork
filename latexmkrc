# Configuration for latexmk - build LaTeX documents
# Updated for reorganized directory structure:
# - src/ contains .tex source files
# - lib/ contains custom .sty, .bbx, .cbx, .dbx, .bst files
# - assets/references/ contains .bib files
# - assets/figuras/ contains figure files
# - assets/logos/ contains logo files

# Use src/tese as default file to build
# When invoked with "cd src && latexmk ... tese", this specifies the file name
@default_files = ('tese');

# TeXLive até 2024 produz PDFs identificados como versão 1.5. Ao incorporar
# arquivos PDF de imagem com versões mais novas, isso faz LaTeX gerar um
# warning. Como na prática isso não causa problemas e não há boas razões
# para manter a versão em 1.5, redefinimos aqui para 1.7.
# TODO: quando a versão mais antiga a que dermos suporte for TeXLive 2025,
#       isto pode ser eliminado, pois essa versão já gera pdfs versão 1.7.

# Compilação forçando a versão do pdf para 1.7 com a package bxpdfver
set_tex_cmds('-synctex=1 -halt-on-error -jobname=%A %O %P');
$pre_tex_code = '\RequirePackage[1.7]{bxpdfver}';

# Include custom packages from lib/ (relative paths from src/)
ensure_path('TEXINPUTS', '../lib//');
ensure_path('BSTINPUTS', '../lib//');
ensure_path('BIBINPUTS', '../assets/references//');

# Use makeindex with custom style from lib/
$makeindex = 'makeindex -s ../lib/mkidxhead.ist -l -c %O -o %D %S';

# PDF output configuration
$pdf_mode = 1;
$postscript_mode = $dvi_mode = 0;

# Silent mode - cleaner output
$silent = 1;
$silence_logfile_warnings = 1;
$rc_report = 0;

# Make latexmk -c/-C clean *all* generated files
$cleanup_includes_generated = 1;
$cleanup_includes_cusdep_generated = 1;
$bibtex_use = 2;

# https://tex.stackexchange.com/a/384153
$ENV{max_print_line} = $log_wrap = 100000;
$ENV{error_line} = 254;
$ENV{half_error_line} = 238;

# END block: Print summary of build messages
END {
  local $?; # do not override previous exit status
  if (-e "$root_filename.blg" and open my $bibfile, '<', "$root_filename.blg") {
      print("**********************\n");
      print("bibtex/biber messages:\n\n");

      my $showed_something = 0;
      while(my $line = <$bibfile>) {
          if ($line =~ /You.ve used/) {
              last;
          } elsif ($line =~ /INFO/) {
              next;
          } else {
              print($line);
              $showed_something = 1;
          };
      };
      close($bibfile);

      if ($showed_something) {
          print("\n");
      } else {
          print("No important messages to show\n\n");
      };
  };

  if (-e "$root_filename.ilg" and open my $indfile, '<', "$root_filename.ilg") {
      print("*************************\n");
      print("makeindex/xindy messages:\n\n");

      my $showed_something = 0;
      while(my $line = <$indfile>) {
          if ($line =~ /This is makeindex, version/
                  or $line =~ /Scanning style file/
                  or $line =~ /Scanning input file/
                  or $line =~ /Sorting entries/
                  or $line =~ /Generating output file/
                  or $line =~ /Output written in/
                  or $line =~ /Transcript written in/
                  or $line =~ /done.*accepted.*rejected/
                  or $line =~ /done.*lines written/
          ) {
              next;
          } else {
              print($line);
              $showed_something = 1;
          };
      };
      close($indfile);

      if ($showed_something) {
          print("\n");
      } else {
          print("No important messages to show\n\n");
      };
  };

  if (-e "$root_filename.log") {
      print("***************\n");
      print("LaTeX messages:\n\n");

      my $cmd = "";
      my $toolpath = File::Spec->catfile('..', 'tools', 'texlogsieve');
      if (-s '../tools/texlogsieve') {
          $cmd = 'texlua ../tools/texlogsieve';
      } elsif (-s $toolpath) {
          $cmd = 'texlua' . ' ' . $toolpath;
      } else {
          my $nothing = `texlogsieve -h 2>&1`;
          if ($? == 0) {
              $cmd = 'texlogsieve';
          };
      };

      my $showed_something = 0;
      if ($cmd ne "") {
          my $conffile = File::Spec->catfile('..', 'tools', 'texlogsieverc');
          if (-e $conffile) { $cmd = $cmd . ' -c ' . $conffile; };
          Run_subst($cmd . ' %R.log');
          $showed_something = 1;
      } elsif (open my $logfile, '<', "$root_filename.log") {
          while (my $line = <$logfile>) {
              print($line);
              $showed_something = 1;
          };
          close($logfile);
      };

      if ($showed_something) {
          print("\n");
      } else {
          print("No important messages to show\n\n");
      }
  };
};
