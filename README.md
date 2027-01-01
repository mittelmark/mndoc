# mndoc

[![license](https://img.shields.io/badge/license-BSD-lightgray.svg)](https://opensource.org/license/bsd)
[![Release](https://img.shields.io/github/v/release/mittelmark/mndoc.svg?label=current+release)](https://github.com/mittelmark/mndoc/releases)
![Downloads](https://img.shields.io/github/downloads/mittelmark/mndoc/total)
![Commits](https://img.shields.io/github/commits-since/mittelmark/mndoc/latest)
[![DocuHTML](https://img.shields.io/badge/DocuHTML-blue)](http://htmlpreview.github.io/?https://github.com/mittelmark/mndoc/blob/main/mndoc/mndoc.html)
[![DocuPDF](https://img.shields.io/badge/DocuPDF-blue)](https://github.com/mittelmark/mndoc/releases/latest/download/mndoc.pdf)

Markdown to HTML converter and source code documentation tool using embedded Markdown for programming
languages supporting either multiline comments or at least the # character for comments.

* Extended version of the Tcllib package mkdoc
* Tcl application for document conversion from Markdown to HTML
* Tcl application to extract Markdown documentation from source code tools
* Tcl library for  programmers to accomplish both things above from within the
  Tcl programming language
* Features added to mndoc in comparison to mkdoc
    * stand-alone simplified installation using shell script
    * file size for install less than 150kb
    * support for Syntax highlighting using Javascript highlighters
    * support for embedded LaTeX equations using mathjax
    * header, footer support
    * base64 encoding of local images and stylesheets for 
      creating standalone applications during conversion from Markdown
      or in already existing HTML files
    * support for image attributes like width
    * support for styling via YAML header
    * book.css, a flat, greyish stylesheet for traditional book style
      documents, marking standalone images as figures and honoring
      explicit image sizes
    * omission of HTML header and footer if requested
    * PDF output: an output file with .pdf extension writes the matching
      .html file and prints it to PDF with headless chrome/chromium or,
      failing that, with weasyprint - without either tool mndoc refuses,
      as then only HTML documents can be produced
    * self-update: `mndoc --upgrade` checks GitHub for a newer release and
      runs the install script again if there is one
    * refresh option for development  

So the mndoc package/application can be as well  used to  convert  Markdown  code into HTML  optionally  adding
header, footer, stylesheets and Javascript code. The latter can be used to add
syntax   highlighting   for   instance   using   the [Highlight.js syntax   highlighter](https://github.com/highlightjs).
Since version 0.9.0 it as well supports embedding LaTeX equations using the
[MathJax Javascript library](https://www.mathjax.org/): inline equations
with `\( ... \)` or `$ ... $`, block equations with `\[ ... \]` or
`$$ ... $$`, and legacy double-backslash forms `\\( ... \\)` and
`\\[ ... \\]` for backward compatibility. Underscores inside equation bodies
are preserved instead of being interpreted as Markdown emphasis. The equations
are typeset in the browser from the equation source in your own document - no
external equation service (like CodeCogs) is involved.

* current code and manuals:  [mndoc.zip](https://github.com/mittelmark/mndoc/archive/refs/heads/main.zip)
* Manual page [mndoc.html](http://htmlpreview.github.io/?https://github.com/mittelmark/mndoc/blob/main/mndoc/mndoc.html)
* Manual page as PDF [mndoc.pdf](https://github.com/mittelmark/mndoc/releases/latest/download/mndoc.pdf)
* Manual page rendered with the book stylesheet:
  [manual-book.html](http://htmlpreview.github.io/?https://github.com/mittelmark/mndoc/blob/main/examples/manual-book.html),
  [manual-book-chromium.pdf](https://github.com/mittelmark/mndoc/raw/main/examples/manual-book-chromium.pdf),
  [manual-book-weasyprint.pdf](https://github.com/mittelmark/mndoc/raw/main/examples/manual-book-weasyprint.pdf)

Please note that MathJax and highlight.js only work in the HTML page and in the
PDFs rendered by a browser (`manual-book-chromium.pdf`), not in the PDFs
rendered by WeasyPrint, which has no Javascript engine.

Here an example of an embedded mndoc comment for a Python script:

```python
#!/usr/bin/env python3
#' **hw()**
#'  
#' > Function prints "Hello World!" to the terminal!"
#'  
#' > Arguments: 
#'  
#' > - _n_ - how often the string "Hello World!" should be printed, default: 3 
#'  
#' > Returns: None
#'  
#' > Example:
#'  
#' ```
#' hw(5)
#' ```
#'   
def hw(n=3):
    for i in range(0,n):  
       print("Hello World!")
    
```

Markdown documentation comments for programming languages which have not the
hash character as a comment character can be embedded using multiline
comments. Here an example for a C or C++ program:

```c
/*
#' **void hw(int n);**
#' ...
*/
void hw(int n) {
    int i = 0;
    for (i = 0 ; i < n; i=i+1) {
        printf("Hello World!\n");
    }
}
```   

A more extended example can be seen within the script
[mndoc/mndoc.tcl](https://github.com/mittelmark/mndoc/blob/main/mndoc/mndoc.tcl)
itself. 

These comments are used to create the manual which can be seen here: 
[mndoc.html](http://htmlpreview.github.io/?https://github.com/mittelmark/mndoc/blob/main/mndoc/mndoc.html).

An example using syntax highlighting can be seen here (seems not to work in preview mode):

* [hilight.md](https://github.com/mittelmark/mndoc/blob/main/examples/hilight.md)
* [hilight.html](http://htmlpreview.github.io/?https://github.com/mittelmark/mndoc/blob/main/examples/hilight.html).

For offline Python and R highlighting, keep [mndoc-lite.js](examples/mndoc-lite.js)
beside the output HTML and use the existing JavaScript option:

    mndoc examples/lite.md examples/lite.html --javascript mndoc-lite.js

This optional script colors keywords, strings, comments and common numbers in
marked code fences. It leaves plain blocks and other languages alone. It is a
small lexer, not a parser: Python f-strings are colored as a single string.
The script path is relative to the HTML page. Include the script when sharing
the page. Browser printing supports the colors; WeasyPrint does not run scripts.

An example using equation embedding can be seen here (seems not to work in preview mode):

* [equations.md](https://github.com/mittelmark/mndoc/blob/main/examples/equations.md)
* [equations.html](http://htmlpreview.github.io/?https://github.com/mittelmark/mndoc/blob/main/examples/equations.html).

An example using the bundled book stylesheet book.css, showing a traditional
book layout with a standing figure, an explicitly sized plate and an inline
ornament, can be seen here:

* [chapter.md](https://github.com/mittelmark/mndoc/blob/main/examples/chapter.md)
* [chapter.html](http://htmlpreview.github.io/?https://github.com/mittelmark/mndoc/blob/main/examples/chapter.html).
* [chapter.pdf](https://github.com/mittelmark/mndoc/raw/main/examples/chapter.pdf)

It was rendered from the Markdown source with
`mndoc chapter.md chapter.html --css book.css`. Options may be placed before,
between or after the two file arguments, each option directly followed by its
value, so `mndoc --css book.css chapter.md chapter.html` is equivalent.
`mndoc chapter.md chapter.pdf --css book.css` creates both files at once: the
HTML document and a PDF printed from it with headless chrome/chromium or
weasyprint (whichever is installed), refusing with a clear message if neither
of them is available.

## Installation

On Linux, MacOS or Windows  with  installed  Msys2, Cygwin or WSL   download the
latest  _mndoc-VERSION.bin_ file  (about 135kb in size), rename the bin file to
_mndoc_  and  copy  the  file  to a  folder  belonging  to your  _PATH_  variable.
Thereafter make the file executable and check that it is correctly  installed.

There is as well an install script which installs _mndoc_ 
into `~/.local/bin`. You can execute it like this:

```
bash -c "$(curl -fsSL https://github.com/mittelmark/mndoc/releases/latest/download/install-mndoc.sh)"
```

This downloads the latest `mndoc-<version>.bin` release asset, places it as
`~/.local/bin/mndoc`, and offers to add `~/.local/bin` to your `PATH`
(`.bashrc`/`.zshrc`). If Tcl is not installed on the machine, just use the
resulting `mndoc` command (or add `~/.local/bin` to your `PATH`).

Later on you can check for and install a newer release with:

```
mndoc --upgrade
```

The running version is compared with the release tag behind the GitHub
`releases/latest` redirect; if a newer release exists, the official
`install-mndoc.sh` installer is downloaded and run again to refresh
`~/.local/bin/mndoc`. The check needs `curl` (or `wget`) plus network access,
the installation runs without asking questions (a PATH hint is printed
instead), and a source checkout of this repository is not touched.

The installer is verified on every release by the `installer` GitHub Action,
which runs it in a clean Linux environment and checks the installed binary.

## Changes in Comparison to the Tcllib mkdoc Package

- adding header and footer support
- flexible command line option order: options may be given before or after the
  file arguments, for example `mndoc --css book.css chapter.md chapter.html`
- adding PDF output as a command line format (`mndoc input.md output.pdf`),
  rendered by headless chrome/chromium or weasyprint
- adding `mndoc --upgrade` to check GitHub for a newer release and install it
  through the official install script
- adding javascript (single and multiple file support)
- adding code highlight support [highlight.js](https://highlightjs.org/)
- adding equation support using [MathJax](https://www.mathjax.org/)
- adding css support for multiple files
- adding standalone  binary  mndoc.bin  with  embedded  Tcllib  packages  for
  document conversion
- adding support for embedding local images,  stylesheet and Javascript  code
  using base64 encoding
- adding support for refresh option  
- adding support for inlining local images and stylesheets into existing HTML files  
- adding support for TODO lists
- adding support for YAML headers and styles
- adding support for image attributes
- adding  book.css, a flat, greyish stylesheet in the style of a
  traditional book, including figure and image size handling

## ChangeLog

- 2026-11-23 Release 0.17.1
    - fixed single-backslash `\( ... \)` and `\[ ... \]` LaTeX equations
    - fixed multiline `$$ ... $$` equations containing underscores
    - preserved legacy double-backslash `\\( ... \\)` and `\\[ ... \\]`
      delimiters
    - fixed plain triple-backtick fenced code blocks with MathJax enabled

- 2026-11-02 Release 0.17.0
    - flexible command line option order: options may be placed before,
      between or after the two file arguments, each directly followed by
      its value
    - new .pdf output: an OUTFILE with the .pdf extension first writes the
      matching HTML file and prints it to PDF with headless chrome/chromium
      or weasyprint; without either tool mndoc refuses, as then only HTML
      documents can be produced
    - shared print fit in the stylesheets (@media print) and the paper size
      now follows the locale: A4 by default, US Letter for locales such as
      en_US, overridable with PAPER=...
    - mndoc --upgrade checks GitHub for a newer release (the tag behind the
      releases/latest redirect) and, if one exists, runs the install script
      again to refresh the standalone binary in ~/.local/bin
    - -h alias for --help; help page repositioned with Markdown to HTML
      conversion first
- 2026-10-31 Release 0.16.0
    - new book.css stylesheet: a flat, greyish layout in the style of a
      traditional book, self-contained without remote font imports
    - images that are the only content of their paragraph are marked with
      data-figure so book.css can tell a figure from an inline ornament
    - explicit image sizes are honored ({width="800"} is restated as an
      inline style, the width/height attributes are normalized), the reading
      measure is widened from 800px to 1000px
    - fix --css embedding to resolve relative to the document rather than
      the current working directory
    - declare the output charset so UTF-8 text renders correctly
- 2026-10-27 Release 0.15.5
    - fix YAML date handling for non-ISO date formats; unknown dates are kept
      as written instead of aborting the conversion
- 2026-01-28 Release 0.15.4
    - fixing LICENSE hints, extending pipe fix
- 2026-01-20 Release 0.15.3
    - fixing issues with pipes in normal text
- 2025-12-12 Release 0.15.2
    - also files with extension .Rmd, .rmd, .Pmd, .pmd, .Tmd and .tmd are taken as Markdown input
    - support for br-tags in yaml title section
- 2025-12-01 Release 0.15.1
    - fix for non-existing stylesheet files like mndoc.css or tmdoc.css taking them from the 
      package folder
- 2025-11-21 Release 0.15.0
    - support for """#' and /**#' to start Markdown blocks and """ or `*/` to end Markdown blocks
       to document for example the Julia language
- 2025-10-30 Release 0.14.2
    - mathjax inline equations with $ equation $ to avoid backslash issues
- 2025-10-26 Release 0.14.1
    - file application cache file right fix for multiple users on the same machine try to run mndoc
- 2025-10-23 Release 0.14.0
    - adding support for inlining local images and stylesheets into existing
       HTML files
    - adding option --bodyonly to omit HTML header and footer as well as body tag
    - support for style section in YAML header for instance to install and use Bunny fonts
    - support for simple todo lists
    - support for image attributes like width
- 2025-10-16 Release 0.13.0
    - renamed to mndoc with version 0.13.0 to avoid name collisions with
       mkdoc package in tcllib
- 2025-01-26 Release 0.11.3
    - fixing wrong command line argument crash
    - fixing uneven length option list
- 2025-01-18 Release 0.11.2
    - fixing inline multiple images on the same line
- 2025-01-04 Release 0.11.1
    - fixing outfile ending with Tmd, Rmd etc seen as HTML files
- 2025-01-04 Release 0.11.0
    - Tcl 9 support
- 2024-12-24 Release 0.10.2
    - amp-amp fix for source code blocks
- 2024-11-28 Release 0.10.1
    - minor documentation fix
- 2024-11-28 Release 0.10.0
    - support for refresh option to autorefresh a HTML page 
    - removed run support, use pantcl instead
    - fixing issues with greater, lower and quote signs in code fragments
    - removing inlining external javascript files into HTML output
    - adding --base64 option to inline local images and css files
- 2024-11-16 Release 0.9.0
     - support for mathjax
- 2023-11-17 Release 0.8.0 
    - removed hook package, sorry do not understand what it is doing
       and what is the benefit and I could not extend my code with this 
    - adding --header and --footer options
    - adding --javascript option, single oder multiple files
    - extending --css option, single or multiple files
    - support for syntax highlighting using highlight.js Javascript
    - fixing issues with triple backtick codes, by fixing markdown package
       (issue is done on tcllib)
    - adding example file in examples to show syntax highlighting
    - adding Makefile to build standalone application using tpack (80kb)
- 2023-09-07 Release 0.7.1 - image tag fix 
- 2022-04-01 Release 0.7.0
    - removing features to simplify the code, so removed plugin support, underline placeholder and sorting facilities to reduce code size
    - creating tcllib compatible manual page
    - aku changes and fixes to include mndoc into tcllib's infrastructure
    - splitting of command line app to the apps folder
    - adding hook package requirement (benefit?)
    - changing license to BSD
- 2022-02-11 Release 0.6.0 
    - parsing yaml header
    - workaround for images
    - making standalone using tpack.tcl [mkdoc-0.6.bin](https://github.com/mittelmark/DGTcl/blob/master/bin/mkdoc-0.6.bin)
    - terminal help update and cleanup
    - moved to Github in Wiki
    - code cleanup
- 2020-12-30 Release 0.5 (rox2md @section support with preformatted, emph and strong/bold)
- 2020-11-11 command line option  --run with seconds
- 2020-11-10 Release 0.4
- 2020-11-09 argument --run support
- 2020-09-01 Roxygen2 plugin
- 2020-02-27 support for \_\_DATE\_\_, \_\_PKGNAME\_\_, \_\_PKGVERSION\_\_ macros  in Tcl code based on package provide line
- 2020-02-26 Release 0.3 to fossil
- 2020-02-26 Making standalone file using pkgDeps and mk_tm
- 2020-02-26 Adding stylesheet option --css 
- 2020-02-26 Adding files pandoc.css and dgw.css
- 2020-02-02 Adding include syntax
- 2020-01-05 Documentation fixes and version information
- 2019-12-06 Partial R-Roxygen/Markdown support
- 2019-11-28 Release 0.2 to fossil
- 2019-11-28 Kit version
- 2019-11-27 Documentation fixes
- 2019-11-22 Adding direct conversion from Markdown files to HTML files.
- 2019-11-19 Release 0.1

## TODO's

- [ ] conversion of HTML to HTML with embedding as base 64 data local
    - [x] images (v0.14.0)
    - [x] css files (v.0.14.0)
    - [ ] javascript files
- [x] allow linking of https://european-alternatives.eu/de/produkt/bunny-fonts  (v0.14.0)  
- [ ] provide a very minimal highlighter for standard keywords, comments and
      strings at least for Python and R based on this article [How to Create and Use a Syntax Highlighter using JavaScript?](https://www.geeksforgeeks.org/javascript/how-to-create-and-use-a-syntax-highlighter-using-javascript/)

## Author

@ 2019-2026 - Detlef  Groth,  University  of  Potsdam,  Germany  -
  dgroth(at)uni(minus)potsdam(dot)de

## Contributors

- Detlef Groth (@mittelmark) - author and maintainer
- MiMo-V2.6-Flash - AI coding assistant (via OpenCode) which contributed
  the book.css stylesheet with figure marking and image size handling
  (0.16.0) and the PDF output path with shared print fit and locale paper
  size, the .pdf CLI output format, mndoc --upgrade and the help page
  repositioning (0.17.0). AI-assisted commits carry a
  `Co-authored-by: MiMo-V2.6-Flash` trailer in the git history.

## License


```
BSD 3-Clause License

Copyright (c) 2019-2026, Detlef Groth, University of Potsdam, Germany

All rights reserved.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions are met:

1. Redistributions of source code must retain the above copyright notice, this
   list of conditions and the following disclaimer.

2. Redistributions in binary form must reproduce the above copyright notice,
   this list of conditions and the following disclaimer in the documentation
   and/or other materials provided with the distribution.

3. Neither the name of the copyright holder nor the names of its
   contributors may be used to endorse or promote products derived from
   this software without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE
FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
```


  
