#!/usr/bin/env perl

# LaTeX
$latex = 'platex -synctex=1 -halt-on-error -file-line-error %O %S';
$max_repeat = 5;

# BibTeX
$bibtex = 'pbibtex %O %S';
$biber = 'biber --bblencoding=utf8 -u -U --output_safechars %O %S';

# index
$makeindex = 'mendex %O -o %D %S';

# DVI / PDF
$dvipdf = 'dvipdfmx %O -o %D %S';
$pdf_mode = 3;

# clean up
$clean_full_ext = "%R.synctex.gz";

my $repo_root = defined $ENV{'REPO_ROOT'} ? $ENV{'REPO_ROOT'} : '/workspaces/CyTeX';
$ENV{'TEXINPUTS'} = "$repo_root/template//:";
$ENV{'BSTINPUTS'} = "$repo_root/template//:";
$ENV{'BIBINPUTS'} = "$repo_root/bib//:";
