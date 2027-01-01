# -*- mode: tcl ; fill-column: 80 -*-
##############################################################################
#  Author        : Dr. Detlef Groth
#  Created       : Fri Nov 15 10:20:22 2019
#  Last Modified : <261123.1620>
#
#  Description	 : Command line utility and package to extract Markdown documentation 
#                  from programming code if embedded as after comment sequence #' 
#                  manual pages and installation of Tcl files as Tcl modules.
#                  Copy and adaptation of dgw/dgwutils.tcl
#
#  History       : 2019-11-08 version 0.1
#                  2019-11-28 version 0.2
#                  2020-02-26 version 0.3
#                  2020-11-10 Release 0.4
#                  2020-12-30 Release 0.5 (rox2md)
#                  2022-02-09 Release 0.6
#                  2022-04-XX Release 0.7 (minimal)
#                  2023-09-07 Release 0.7.1 (img tag fix)
#                  2023-11-18 Release 0.8.0 
#                  2024-11-16 Release 0.9.0 Mathjax support
#                  2024-11-21 Release 0.10.0 auto refresh support
#                  2024-11-28 Release 0.10.1 minor documentation fix
#                  2024-12-24 Release 0.10.2 amp-amp fix for source code blocks
#                  2025-01-04 Release 0.11.0 Tcl 9 support
#                  2025-01-18 Release 0.11.2 Fix multiple images include on same line
#                  2025-01-26 Release 0.11.3 Fix invalid argument crash, uneven length option list
#                  2025-10-16 Release 0.13.0 Renamed to mndoc to avoid name class with Tcllib package
#	           2025-10-23 Release 0.14.0 conversion of html to html with image and stylesheet embedding
#                                            adding option --bodyonly to omit HTML header and footer section without body tag
#                                            support for style section in YAML header 
#                                            support for simple todo lists
#                                            support for image attributes like width
#                  2025-10-26 Release 0.14.1 fix for multiple users running the application on the same machine
#                  2025-10-26 Release 0.14.2 mathjax mode with dollar as inline configuration avoiding backspace issues.
#                  2025-11-21 Release 0.15.0 adding support for ^"""#' start and ^""" end of Markdown documentation
#                                            for instance to support Julia or Python language
#                  2025-12-01 Release 0.15.1 fix for non-existing files like mndoc.css or tmdoc.css taking them from the 
#                                            package folder
#                  2025-12-12 Release 0.15.2 also files with extension .Rmd, .rmd, .Pmd, .pmd, .Tmd and .tmd
#                                            are taken as Markdown input
#                                            support for br-tags in yaml title section
#                  2026-01-20 Release 0.15.3 fixing pipes in backticks creating tables
#                  2026-01-28 Release 0.15.4 fixing fixing LICENSE issues stating mixes of BSD/MIT, LICENSE should be BSD3, more pipe fixes
#                  2026-10-27 Release 0.15.5 fix YAML date handling for non-ISO date formats
#                  2026-10-31 Release 0.16.0 book.css stylesheet for a traditional book layout, standalone images are
#                                            marked as figures (data-figure), explicit image sizes are honored as inline
#                                            styles, reading measure widened to 1000px, --css embedding resolves
#                                            relative to the document path rather than the working directory
#                  2026-11-02 Release 0.17.0 flexible command line option order, .pdf output via headless
#                                            chrome/chromium or weasyprint, shared print fit and locale paper
#                                            size, mndoc --upgrade checks GitHub for and installs a newer release
#                  2026-11-23 Release 0.17.1 fix MathJax equation parsing, fenced code blocks and
#                                            single-backslash plus legacy double-backslash equation delimiters
##############################################################################
#
# Copyright (c) 2019-2026  Detlef Groth, E-mail: dgroth((at)uni-potsdam(dot)de
# License: BSD-3-Clause see FILE LICENSE
# 
##############################################################################
#' ---
#' title: mndoc::mndoc 0.17.1
#' author: Detlef Groth, University of Potsdam, Germany
#' date: 2026-11-23
#' css: mndoc.css
#' style: |
#'    @import url('https://fonts.bunny.net/css?family=Andika&display=swap'); 
#'    @import url('https://fonts.bunny.net/css?family=Ubuntu+Mono&display=swap');
#'    body { font-family: Andika, sans-serif ; }
#'    pre, code { font-family: "Ubuntu Mono", monospaced ; }
#' ---
#' 
#' ## NAME
#'
#' **mndoc::mndoc**  - Tcl package and command line application to convert Markdown
#' files to HTML files and to extract and format embedded programming documentation
#' from source code files written in Markdown or doctools format. Local images and
#' stylesheets can be embedded into the output document as base64 data. The **mndoc**
#' tool supports standard Markdown with a few extensions which are
#' explained below.
#'
#' ## USE CASES
#'
#' - simple install with small file size < 150kb
#' - convert Markdown files to HTML
#' - extract in source code embedded Markdown documentation
#' - embed local images into HTML files
#' - use provided extensions for better display experiences
#'
#' ## <a name='toc'></a>TABLE OF CONTENTS
#' 
#'  - [SYNOPSIS](#synopsis)
#'  - [DESCRIPTION](#description)
#'  - [COMMAND](#command)
#'  - [EXAMPLE](#example)
#'  - [FORMATTING](#format)
#'     - [Title, Author, Date](#title)
#'     - [Styling with CSS](#styling)
#'     - [Headers](#headers)
#'     - [Lists](#lists)
#'     - [Hyperlinks](#hyperlinks)
#'     - [Indentations](#indentations)
#'     - [Font styles](#fontstyles)
#'     - [Images](#images)
#'     - [Code Blocks](#code-blocks)
#'     - [Equations](#equations)
#'     - [Includes](#includes)
#'  - [INSTALLATION](#install)
#'  - [SEE ALSO](#see)
#'  - [CHANGES](#changes)
#'  - [TODO](#todo)
#'  - [AUTHOR](#authors)
#'  - [LICENSE AND COPYRIGHT](#license)
#'
#' ## <a name='synopsis'>SYNOPSIS</a>
#' 
#' Usage as package:
#'
#' ```
#' package require mndoc::mndoc
#' mndoc::mndoc inputfile outputfile ?--css file1.css,file2.css? \
#'    ?--header header.html? ?--footer footer.html? ?--base64 true? ?--bodyonly false?\
#'    ?--javascript highlightjs|file1.js,file2.js? ?--mathjax true? ?--refresh 10?
#' ```
#'
#' Usage as command line application for conversion of Markdown to HTML:
#'
#' ```
#' mndoc inputfile.md outputfile.html ?--css file.css,file2.css --header header.html \
#'   --footer footer.html --javascript highlightjs|filename1,filename2  --mathjax true \
#'   --refresh 10 --base64 true --bodyonly false?  
#' ```
#'
#' Usage as command line application for conversion of Markdown to PDF:
#'
#' ```
#' mndoc inputfile.md outputfile.pdf ?options?
#' ```
#'
#' This first writes the matching `outputfile.html` and then prints it to PDF
#' with headless chrome/chromium, or with weasyprint if no browser is
#' installed. Without either of those tools the application refuses to run,
#' because then only HTML documents can be produced. The paper size follows
#' the `LC_PAPER` locale (A4 by default, US Letter for locales such as
#' `en_US`) and can be overridden with the environment variable `PAPER`,
#' for instance `PAPER=Letter`.
#'
#' The only exception is an input file which already is the HTML document
#' behind that PDF, that is when *infile* and *outfile* share their base
#' name, for example `mndoc chapter.html chapter.pdf`. The input file must
#' not be overwritten, so no separate HTML file is written then, the PDF is
#' printed from a temporary inlined copy of the input instead.
#'
#' The options may be placed before, between or after the two file arguments,
#' each option directly followed by its value, for example
#' `mndoc --css file.css --bodyonly false inputfile.md outputfile.html`.
#'
#' Usage as command line application for extraction of Markdown comments prefixed with `#'`:
#'
#' ```
#' mndoc inputcodefile outputfile.md ?options?
#' ```
#'
#' Usage as command line application to check for and install a newer release:
#'
#' ```
#' mndoc --upgrade
#' ```
#'
#' The running version is compared with the release tag GitHub serves for
#' `releases/latest` (an HTTP redirect to `releases/tag/vX.Y.Z`). If a newer
#' release exists, the official `install-mndoc.sh` installer is downloaded and
#' run again, which refreshes the standalone binary in `~/.local/bin`. The
#' check needs `curl` or `wget` and network access, the installation runs
#' without asking questions, and a source checkout of the mndoc repository is
#' not touched - use `git pull` there.
#'
#' ## <a name='description'>DESCRIPTION</a>
#' 
#' **mndoc::mndoc**  converts Markdown files to HTML files and extracts embedded
#' Markdown or doctools documentation from source code files.
#' The documentation inside the source code must be prefixed with the `#'` character sequence.
#' The file extension of the output file determines the output format. 
#' File extensions can bei either `.md` for Markdown output, `.man` for doctools output or `.html` for html output.
#' The latter requires the tcllib Markdown or the doctools extensions to be installed.
#' If the file extension of the inputfile is *.md* and file extension of the output files is *.html* 
#' there will be simply a conversion from a Markdown to a HTML file.
#' The command line application additionally accepts a *.pdf* output file:
#' it writes the matching HTML file and prints it to PDF, see the SYNOPSIS
#' section above for the details and the requirements on chrome/chromium or
#' weasyprint.
#'
#' The file `mndoc.tcl` can be as well directly used as a console application. 
#' An explanation on how to do this, is given in the section [Installation](#install).
#'
#' ## <a name='command'>COMMAND</a>
#'
#'  <a name="mndoc"> </a>
#' **mndoc::mndoc** *infile outfile ?--css file.css --header header.html --footer footer.html --mathjax true --refresh 10? *
#' 
#' > Extracts the documentation in Markdown format from *infile* and writes the documentation 
#'    to *outfile* either in Markdown, Doctools  or HTML format. 
#' 
#' > - *infile* - file with embedded markdown documentation
#'   - *outfile* -  name of output file extension
#'   - *--base64 false|true* should local images and CSS files be embedded as base64 data, default: true
#'   - *--css cssfile* if outfile is an HTML file use the given *cssfile*, one of the bundled stylesheets
#'      'mndoc.css', 'tmdoc.css' or the flat, greyish book layout 'book.css', as well as any other local or remote stylesheet.
#'      Local stylesheets are resolved relative to the document being converted rather than the current working directory:
#'      with *--base64 true* (default) they are inlined as base64 data, with *--base64 false* a stylesheet bundled with mndoc
#'      is copied next to the output file so that the relative link stays valid
#'   - *--footer footer.html* if outfile is an HTML file add this footer before the closing body tag
#'   - *--header header.html* if outfile is an HTML file add this header after  the opening body tag
#'   - *--javascript highlightjs|filename1,filename2* if outfile is an HTML file embeds either the highlight.js Javascript highlighter or the given local javascript filename(s) 
#'   - *--mathjax false|true* should there be the MathJax library included, default: false
#'   - *--refresh 0|10* should there be the autorefresh header included only values above 9 are considered, default: 0
#'   - *--bodyonly false|true* should only the part within the body tags be saved to the new file, default: false
#' 
#' > If the file extension of the outfile is either html or htm a HTML file is created. If the output
#'   file has other file extension the documentation after _#'_ comments is simply extracted and stored
#'   in the given _outfile_, *-mode* flag  (one of -html, -md, -pandoc) is not given, the output format
#'   is taken from the file extension of the output file, either *.html* for HTML or *.md* for Markdown format.
#'   This deduction from the filetype can be overwritten giving either `-html` or `-md` as command line flags.
#'   If as mode `-pandoc` is given, the Markdown markup code as well contains the YAML header.
#'   If infile has the extension .md (Markdown) or -man (Doctools) than conversion to html will be performed,
#'   the outfile file extension In this case must be .html.
#'   If output is html a *--css* flag can be given to use the given stylesheet file instead of the default
#'   style sheet embedded within the mndoc code. As well since version 0.8.0 a --header and --footer option
#'   is available to add HTML code at the beginning and at the end of the document.
#'  
#' ## <a name='example'>EXAMPLE</a>
#'
#' ```
#' package require mndoc::mndoc
#' mndoc::mndoc mndoc.tcl mndoc.html                  ## simple HTML page
#' mndoc::mndoc mndoc.tcl mndoc.md                    ## just output a Markdown page
#' mndoc::mndoc mndoc.tcl mndoc.html --refresh 20     ## reload HTML page every
#'                                                    ## twenty seconds
#' mndoc::mndoc mndoc.tcl mndoc.html --mathjax true   ## parse inline equations
#'                                                    ## using mathjax library
#' mndoc::mndoc sample.html sample-out.html           ## inline images and stylesheets
#'                                                    ## into sample-out.html
#' mndoc::mndoc header.md header.html --bodyonly true ## no HTML header, no HTML footer
#' ```

package require Tcl 8.6-

package require yaml
package require Markdown

package provide mndoc 0.17.1
package provide mndoc::mndoc 0.17.1
namespace eval ::mndoc {
    variable deindent [list \n\t \n "\n    " \n]
    variable scriptfile [info script]
    variable htmltemplate [string map $deindent {
	<!DOCTYPE html>
	<html>
	<head>
	<meta charset="utf-8">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<meta name="title" content="$document(title)">
	<meta name="author" content="$document(author)">
        $document(refresh)
	<title>$document(title)</title>
        $document(javascript)
        $document(mathjax)
	$style
        $stylejs
	</head>
	<body>
        $document(header)
    }]
    variable footer [string map $deindent {
    $document(footer)
</body>
</html>
}]
variable htmlstart [string map $deindent {
        <div class="document-header">
	<h1 class="title">$document(htitle)</h1>
	<h2 class="author">$document(author)</h2>
	<h2 class="date">$document(date)</h2>
        </div>
    }]

    variable mndocstyle [string map $deindent {
        body {
            padding: 30px;
            max-width: 1000px;
            margin: 0 auto;
	}
        div.document-header {
            max-width: 1000px;
            text-align: center;
        }
        hr { max-width: 1000px; }
        p, ul { max-width: 1000px; }        
        img { margin-left: 25px; }

        h1.title, p.author, p.date, h2.author, h2.date {
            text-align: center;
        }
        a { text-decoration: none ; }
        pre {
            padding: 10px ;
            border-top: 2px solid #CCCCCC;
            border-bottom: 2px solid #CCCCCC; 
            font-family: monospace;
            margin-left: 30px;
            max-width: 1000px;
        }
        code { font-size: 80% ;}
        pre:has(code) {
            background: #efefef;
        }
        pre:has(code.tclcode) {
            background: cornsilk;   
        }
        
        pre:has(code.tclout) {    
            background: #CCEEFF;
        }
        pre:has(code.tclerr) {    
            background: #FFCCCC;
        }
        pre:has(code.error) {    
            background: #FFCCCC;
        }
        
        table {    
            border-collapse: collapse;
            border-bottom: 2px solid;
            border-spacing: 5px;
            min-width: 500px;
            margin-left: 25px;
        }
        table thead tr th { 
            background-color: #fde9d9;
            text-align: left; 
            padding: 5px;
            border-top: 2px solid;
            border-bottom: 2px solid;
        }
        table tr td { 
            background-color: #f6f6f6;
            text-align: left; 
            padding: 5px;
        }      
    }]
} 

proc ::mndoc::normalize-date {value} {
    # Normalize ISO dates to YYYY-MM-DD.  All other values are returned
    # unchanged, so that dates like the German "28.10.2026" are displayed
    # exactly as written and unknown formats never stop the conversion.
    set original $value
    set value [string trim $value]
    if {$value eq ""} {
        return ""
    }
    if {[regexp {^[0-9]{9,13}$} $value]} {
        # Treat plausible epoch values as timestamps.  Eight-digit values such
        # as 20261028 are YYYYMMDD dates and must be preserved.
        set timestamp $value
        if {[string length $value] == 13} {
            set timestamp [expr {$timestamp / 1000}]
        }
        if {$timestamp >= 0 && $timestamp <= 4102444800} {
            if {![catch {clock format $timestamp -format "%Y-%m-%d"} result]} {
                return $result
            }
        }
        return $original
    }
    set formats [list \
        "%Y-%m-%d" \
        "%Y-%m-%d %H:%M" \
        "%Y-%m-%d %H:%M:%S" \
        "%Y-%m-%dT%H:%M" \
        "%Y-%m-%dT%H:%M:%S" \
        "%Y-%m-%dT%H:%M:%S%z" \
        "%Y-%m-%d %H:%M:%S %z" \
    ]
    foreach fmt $formats {
        if {![catch {clock scan $value -format $fmt} timestamp]} {
            return [clock format $timestamp -format "%Y-%m-%d"]
        }
    }
    return $original
}

proc ::mndoc::img-replace {line filename} {
    #set line [regsub {<img src="((data:|https?:))} $line "<imgsrc=\"\\1"]
    set imgname [regsub {.*?<img src="([^"]+)".+$} $line "\\1"] ;# "
    if {![regexp {^http} $imgname] && ![regexp {^data:} $imgname]} {
        set ext [regsub {.+\.([a-zA-Z]{2,4})$} $imgname "\\1"]
        set imgname [file normalize [file join [file dirname $filename] $imgname]]
        set mode rb

        if {$ext eq "svg"} {
            set mode r
            set ext "svg+xml"
        }
        if { [catch { set infhi [open $imgname $mode] }] } {
            set line "$line\n\nError: Cannot open '$imgname'!\n\n"
        } else {
            set imgdata [binary encode base64 [read $infhi]]
            close $infhi
            set line [regsub {(.*?)<img src="([^"]+)"} $line "\\1<imgXXXXsrc=\"data:image/$ext;base64, $imgdata\""] ;# "C
        }
    } 
    return $line
}

# Restate an explicit image size as an inline style.
#
# The markdown image syntax lets an author suggest a size, as in
# ![dot](dot.png){width="800"}. A unitless value means pixels, but the
# width and height *attributes* are only presentational hints: weasyprint
# ignores them altogether and any stylesheet rule outranks them, so the
# requested size would silently be lost. Restating the size as an inline
# style keeps the attribute -- normalised to the unitless integer the HTML
# spec requires, since width="800px" is not valid and would be dropped by
# browsers -- and adds the declaration that every renderer honours, which
# is also what makes the author's suggestion win over stylesheet defaults.
proc ::mndoc::img-size {line} {
    set pos 0
    set out ""
    while {[regexp -indices -start $pos {<img [^>]*>} $line match]} {
        lassign $match s e
        append out [string range $line $pos [expr {$s - 1}]]
        append out [::mndoc::img-size-tag [string range $line $s $e]]
        set pos [expr {$e + 1}]
    }
    append out [string range $line $pos end]
    return $out
}

proc ::mndoc::img-size-tag {tag} {
    set decl {}
    # plain numbers and 'px' both mean pixels
    foreach {prop re} {
        width  {width[ \t]*=[ \t]*"([0-9]+(?:\.[0-9]+)?)(px)?"}
        height {height[ \t]*=[ \t]*"([0-9]+(?:\.[0-9]+)?)(px)?"}
    } {
        if {[regexp -nocase $re $tag -> num unit]} {
            lappend decl "$prop:${num}px"
            set tag [regsub -nocase $re $tag "$prop=\"$num\""]
        }
    }
    # a percentage cannot be carried by the HTML attribute at all
    foreach {prop re} {
        width  {width[ \t]*=[ \t]*"([0-9]+(?:\.[0-9]+)?)%"}
        height {height[ \t]*=[ \t]*"([0-9]+(?:\.[0-9]+)?)%"}
    } {
        if {[regexp -nocase $re $tag -> num]} {
            lappend decl "$prop:${num}%"
            set tag [regsub -nocase $re $tag ""]
        }
    }
    if {[llength $decl]} {
        set css [join $decl ";"]
        if {[regexp {style[ \t]*=[ \t]*"([^"]*)"} $tag -> have]} {
            set tag [regsub {style[ \t]*=[ \t]*"[^"]*"} $tag "style=\"$have;$css\""]
        } else {
            set tag [regsub {>$} $tag " style=\"$css\">"]
        }
    }
    return $tag
}

# Put the data-figure marker at the end of an <img> opening tag, just before
# the bracket -- and before a trailing slash too, so a self-closing tag stays
# well formed. A tag that already carries the marker is left alone.
proc ::mndoc::mark-img {img} {
    if {[regexp {data-figure} $img] || ![regexp -indices {<img [^>]*>} $img span]} {
        return $img
    }
    lassign $span start end
    set tag [string range $img $start $end]
    set tag [string range $tag 0 end-1]             ;# strip the closing bracket
    if {[string match "*/" $tag]} {
        set tag "[string trimright [string range $tag 0 end-1]] data-figure/>"
    } else {
        set tag "[string trimright $tag] data-figure>"
    }
    return [string replace $img $start $end $tag]
}

# Mark every image that is the only content of its paragraph or list item.
#
# Markdown has no notion of "this image stands alone", and CSS cannot recover
# it either: text nodes cannot be selected, so a plate sitting on a line of
# its own and one buried mid-sentence look identical to a selector. mndoc can
# see both, so it tags the lone ones with data-figure and book.css keys its
# figure layout off that marker instead of guessing. Nothing else interprets
# it, so it is inert in every other stylesheet.
#
# The decision is taken on the converted HTML, not on the markdown line: a
# text line and an image line without a blank between them are one paragraph,
# and that image is still an inline one. tcllib markdown wraps even a lone
# raw <img> in <p>, so paragraph (and list item) content is the reliable test.
proc ::mndoc::mark-figures {html} {
    set re {(<(?:p|li)(?:\s[^>]*)?>)([ \t\r\n]*)(<img [^>]*>(?:</img>)?)([ \t\r\n]*)(</(?:p|li)>)}
    set pos 0
    set out ""
    while {[regexp -indices -start $pos $re $html whole tagopen ws1 img ws2 tagclose]} {
        lassign $tagopen o1 o2
        lassign $ws1 w1 w2
        lassign $img i1 i2
        lassign $ws2 x1 x2
        lassign $tagclose c1 c2
        append out [string range $html $pos [expr {$o1 - 1}]]
        append out [string range $html $o1 $o2]                       ;# <p> or <li>
        append out [string range $html $w1 $w2]                       ;# whitespace
        append out [mark-img [string range $html $i1 $i2]]
        append out [string range $html $x1 $x2]                       ;# whitespace
        append out [string range $html $c1 $c2]                       ;# </p> or </li>
        set pos [expr {[lindex $whole 1] + 1}]
    }
    append out [string range $html $pos end]
    return $out
}

# The same for raw HTML input, which never sees markdown: an <img> alone on
# its line (optionally inside a blockquote) is a figure.
proc ::mndoc::mark-figures-html {html} {
    set out {}
    foreach line [split $html "\n"] {
        if {[regexp {^[ \t]*(?:>[ \t]*)*<img [^>]*>[ \t]*$} $line]} {
            set line [mark-img $line]
        }
        lappend out $line
    }
    return [join $out \n]
}

proc ::mndoc::inline-assets {filename html} {
    set htm ""
    foreach line [split $html "\n"] {
        if {[regexp {<img src="(.+?)"} $line]} {
            while {true} {
                if {![regexp {<img src="(.+?)"} $line]} {
                    break
                }
                set nline [img-replace $line $filename]
                if {$nline eq $line || [regexp {Error:} $nline]} {
                    set line $nline
                    break
                } else {
                    set line $nline
                }
            }
            set line [regsub -all {imgXXXXsrc} $line {img src}]
        } elseif {[regexp -nocase {<link +rel="stylesheet" +href="(.+?\.css)">} $line match cssfile]} {
            if {![regexp {^(https?:)?//} $cssfile]} {
                set fname [file normalize [file join [file dirname $filename] $cssfile]]
                if {[file exists $fname]} {
                    if [catch {open $fname} infhc] {
                        error "Cannot open $fname: $infhc"
                    } else {
                        set css [binary encode base64 [read $infhc]]
                        close $infhc
                        set line "\n<style>\n@import url(\"data:text/css;base64,$css\");\n</style>\n"
                    }
                }
            }
        }
        append htm "$line\n"
    }
    return $htm
}

proc ::mndoc::protect-equations {markdown} {
    set equations [list]
    set lines [list]
    set block ""
    set inblock false
    foreach line [split $markdown "\n"] {
        if {[regexp {^[ \t]*\$\$[ \t]*$} $line]} {
            if {!$inblock} {
                set block "$line\n"
                set inblock true
                continue
            }
            append block "$line\n"
            set placeholder "MNDOCMATH[llength $equations]Z"
            lappend equations [list $placeholder [string trimright $block] 1]
            lappend lines $placeholder
            set block ""
            set inblock false
            continue
        }
        if {$inblock} {
            append block "$line\n"
        } else {
            lappend lines $line
        }
    }
    if {$inblock} {
        lappend lines [string trimright $block]
    }
    set markdown [join $lines "\n"]

    set patterns [list \
        {\$\$[^$\r\n]+\$\$} \
        {(?s)\\\\\[.*?\\\\\]} \
        {(?s)\\\\\(.*?\\\\\)} \
        {(?s)\\\[.*?\\\]} \
        {(?s)\\\(.*?\\\)} \
        {\$[^$\r\n]+\$}]

    foreach re $patterns {
        set pos 0
        set out ""
        set found false
        while {[regexp -start $pos -indices $re $markdown span]} {
            set found true
            lassign $span start end
            append out [string range $markdown $pos [expr {$start - 1}]]
            set equation [string range $markdown $start $end]
            set placeholder "MNDOCMATH[llength $equations]Z"
            lappend equations [list $placeholder $equation 1]
            append out $placeholder
            set pos [expr {$end + 1}]
        }
        if {$found} {
            append out [string range $markdown $pos end]
            set markdown $out
        }
    }
    return [list $markdown $equations]
}

proc ::mndoc::restore-equations {html equations} {
    foreach pair $equations {
        lassign $pair placeholder equation normalize
        if {$normalize} {
            set equation [string map [list {\\(} {\(} {\\)} {\)} {\\[} {\[} {\\]} {\]}] $equation]
        }
        set html [string map [list $placeholder $equation] $html]
    }
    return $html
}

proc ::mndoc::mndoc {filename outfile args} {
    variable deindent [list \n\t \n "\n    " \n]    
    variable htmltemplate
    variable footer
    variable htmlstart
    variable mndocstyle
    variable scriptfile
    array set document [list title "" author "" css mndoc.css footer "" header "" javascript ""] 
    array set arg [list --css "" --footer "" --header "" --javascript "" \
                   --mathjax false --refresh 0 --base64 true --bodyonly false]
    if {! [expr {[llength $args] % 2 == 0}]} {
        return -code error "List must have an even length of type '--option value'!"
    }
    array set arg $args
    if {[file extension $filename] eq [file extension $outfile] && $filename ne "-"} {

        if {[file extension $filename] in [list .html .htm]} {
            if {$filename eq $outfile} {
                return -code error "Error: infile and outfile can't be the same file!"
            }
            ## just inlineing images and stylesheets
            if [catch {open $filename r} infh] {
                return -code error "Cannot open $filename: $infh"
            } else {
                set html [read $infh]
                # Mark standalone images here too: the marker is about layout
                # (book.css), not about embedding, so it does not depend on
                # --base64.
                set html [mark-figures-html $html]
                set html [mark-figures $html]
                if {$arg(--base64)} {
                    set html [inline-assets $filename $html]
                }
                set out [open $outfile w 0600]
                puts $out "$html"
                close $out
                return 0
            }
            
        } else {
            return -code error "Error: infile and outfile must have different file extensions!"
        }
    }
    set outmode html
    if {[regexp -nocase {(md|nw)$} [file extension $outfile]]} {
        set outmode markup
    }
    set inmode  code
    if {[file extension $filename] in [list .Rmd .rmd .Tmd .tmd .Pmd .pmd .md .man] || $filename eq "-"} {
        set inmode markup
    }
    
    set markdown ""
    if {$filename eq "-"} {
        set infh stdin
    } else {
        if [catch {
            open $filename r
        } infh] {
                return -code error "Cannot open $filename: $infh"
            }
    }
    set flag false
    while {[gets $infh line] >= 0} {
        if {[regexp {^\s*#' +#include +"(.*)"} $line -> include]} {
            if [catch {
                open $include r
            } iinfh] {
                return -code error "Cannot open include file $include: $iinfh"
            } else {
                #set ilines [read $iinfh]
                while {[gets $iinfh iline] >= 0} {
                    # Process line
                    append markdown "$iline\n"
                }
                close $iinfh
            }
        } elseif {$inmode eq "code" && [regexp {^\s*#' ?(.*)} $line -> md]} {
            append markdown "$md\n"
        } elseif {$inmode eq "code" && ([regexp "^\"\"\"#'" $line] || [regexp "^/\\*\\*?#'" $line])} { 
            set flag true
        } elseif {$inmode eq "code" && ([regexp "^\"\"\"" $line] || [regexp "^\\*/" $line])} {
            set flag false
        } elseif {$flag} {
            append markdown "$line\n"
        } elseif {$inmode eq "markup"} {
            append markdown "$line\n"
        }
    }
    if {$filename ne "-"} {
        close $infh
    }
    set yamldict \
        [dict create \
         title  "Documentation [file tail [file rootname $filename]]" \
         author NN \
         date   [clock format [clock seconds] -format "%Y-%m-%d"] \
         css    mndoc.css \
         footer   "" \
         header   "" \
         javascript "" \
         mathjax   "" \
         refresh   "" \
         style ""
         ]

    set mdhtml ""
    set yamlflag false
    set yamltext ""
    set hasyaml false
    set indent ""
    set header $htmltemplate
    set lnr 0
    set pre false
    foreach line [split $markdown "\n"] {
        incr lnr 
        if {$lnr < 5 && !$yamlflag && [regexp {^--- *$} $line]} {
            set yamlflag true
        } elseif {$yamlflag && [regexp {^--- *$} $line]} {
            set hasyaml true
            set yamldict [dict merge $yamldict [yaml::yaml2dict $yamltext]]
            set yamlflag false
        } elseif {$yamlflag} {
            append yamltext "$line\n"
        } else {
            if {[regexp {^>? ?```} $line]} {
                if {$pre} { 
                    set pre false 
                } else {
                    set pre true
                }
            }
            if {!$pre} {
                set line [regsub -all {!\[(.+?)\]\((.+?)\)\{(.+?)\}} $line "<img src=\"\\2\" alt=\"\\1\" \\3></img>"]
                set line [regsub -all {!\[\]\((.+?)\)\{(.+?)\}} $line "<img src=\"\\1\" \\2></img>"]            
                set line [regsub -all {!\[\]\((.+?)\)} $line "<img src=\"\\1\"></img>"]
                set line [::mndoc::img-size $line]
                set line [regsub {^- \[ \]} $line "- AMPERSAND#9744" ] 
                set line [regsub {^- \[x\]} $line "- AMPERSAND#9745"]
            }
            append mdhtml "$indent$line\n"
        }
    }
    if {$arg(--css) ne ""} {
        set css ""
        set docdir [file dirname $filename]
        foreach cs [split $arg(--css) ","] {
            set href $cs
            set bundle [file join [file dirname $scriptfile] $cs]
            if {$arg(--base64)} {
                # Embedding (inline-assets) resolves local stylesheets relative
                # to the document path, not the current working directory. To
                # make embedding independent of where the process was started,
                # resolve a local stylesheet to an absolute path here; the
                # base64 data replaces the <link> and the path never survives
                # into the output.
                foreach cand [list [file join $docdir $cs] [file normalize $cs] $bundle] {
                    if {![regexp {^(https?:)?//} $cand] && [file exists $cand]} {
                        set href [file normalize $cand]
                        break
                    }
                }
            } else {
                # External-link mode: keep a relative href that stays valid
                # next to the output file. Fall back to the stylesheet bundled
                # with mndoc by copying it next to the output (never into the
                # current working directory).
                if {![file exists [file join $docdir $cs]] && ![file exists $cs] && [file exists $bundle]} {
                    set outdir [file dirname $outfile]
                    if {$outfile eq "-" || $outfile eq ""} {set outdir "."}
                    file copy $bundle [file join $outdir $cs]
                }
            }
            append css   "\n<link rel=\"stylesheet\" href=\"$href\">\n"
        }
        dict set yamldict css $css
    }
    set stylejs ""
    if {$arg(--javascript) ne ""} {
        if {$arg(--javascript) eq "highlightjs"} {
            dict set yamldict javascript [string map $deindent {
                                          <link rel="stylesheet" href="https://unpkg.com/@highlightjs/cdn-assets@11.9.0/styles/atom-one-light.min.css">
                                          <script src="https://unpkg.com/@highlightjs/cdn-assets@11.9.0/highlight.min.js"></script>
                                          <!-- tcl must be loaded extra -->
                                          <script src="https://unpkg.com/@highlightjs/cdn-assets@11.9.0/languages/tcl.min.js"></script>
                                          <!-- Initialize highlight.js -->
                                          <script>hljs.highlightAll();</script>
           }]
           set stylejs {<style>
           pre, blockquote pre { background: #fafafa !important; }
           </style>
           }
        } else {
           set jscode ""
           foreach js [split $arg(--javascript) ","] {
               append jscode "<script src=\"$js\"> </script>"
           }
           dict set yamldict javascript $jscode
        }
    }
    if {$arg(--mathjax)} {
        set document(mathjax) {<script>window.MathJax = { tex: { inlineMath: [['$', '$'], ['\\(', '\\)']], displayMath: [['$$', '$$'], ['\\[', '\\]']] } }; </script>}
        append document(mathjax) {<script id="MathJax-script" async src="https://cdn.jsdelivr.net/npm/mathjax@3/es5/tex-mml-chtml.js"></script>}
    } else {
        set document(mathjax) ""
    }
    if {$arg(--refresh) > 9} {
        set document(refresh) "<meta http-equiv=\"refresh\" content=\"$arg(--refresh)\" />"
    } else {
        set document(refresh) ""
    }
    if {$arg(--header) ne ""} {
        if {[file exists $arg(--header)]} {
            set infh [open $arg(--header) r]
            dict set yamldict header [read $infh]
            close $infh
        }
    }
    if {$arg(--footer) ne ""} {
        if {[file exists $arg(--footer)]} {
            set infh [open $arg(--footer) r]
            dict set yamldict footer [read $infh]
            close $infh
        }
    }
    # Regenerate yamltext from the final dict (to report the final CSS reference)
    set yamltext "---\n"
    foreach k [lsort -dict [dict keys $yamldict]] {
        if {[dict get $yamldict $k] ne ""} {
            append yamltext "${k}: [dict get $yamldict $k]\n"
        }
    }
    append yamltext "---\n"
    
    set style <style>$mndocstyle</style>
    append style "\n<style>\n[dict get $yamldict style]</style>"

    if {$outmode eq "html"} {
        if {[dict get $yamldict css] ne "mndoc.css"} {
            # Switch from embedded style to external link
            set style [dict get $yamldict css]
            append style "\n<style>\n[dict get $yamldict style]</style>"
        }
        set equations [list]
        set mdforhtml $mdhtml
        if {$arg(--mathjax)} {
            lassign [protect-equations $mdforhtml] mdforhtml equations
        }
        set html [Markdown::convert $mdforhtml]
        if {$arg(--mathjax)} {
            set html [restore-equations $html $equations]
        }
        set html [mndoc::mark-figures $html]
        if {$arg(--base64)} {
            set html [mndoc::inline-assets $filename $html]
        }
        ## issue in Markdown package?
        set html [string map {&amp;amp; &amp; &amp;lt; &lt;  &amp;gt; &gt; &amp;quot; &quot; AMPERSAND &} $html]  
        ## fixing curly brace issues in backtick code chunk
        set html [regsub -all "code class='\{" $html {code class='}] 
        set html [regsub -all "code class='(\[^'\]+)\}'" $html {code class='\1'}]
        foreach key [dict keys $yamldict] {
            if {$key eq "date"} {
                set document($key) [normalize-date [dict get $yamldict $key]]
            } elseif {![info exists document($key)] || $document($key) eq ""} {
                if {$key eq "title"} {
                    set document(htitle) [dict get $yamldict $key]
                    set document(title) [regsub {<br.+>} [dict get $yamldict $key] ""]
                } else {
                    set document($key) [dict get $yamldict $key]
                }
            }
        }
        if {![dict exists $yamldict date]} {
            dict set yamldict date [clock format [clock seconds] -format "%Y-%m-%d"]
        } 
        set header [subst -nobackslashes -nocommands $header]
        set head ""
        if {$arg(--base64)} {
            set header [mndoc::inline-assets $filename $header]
        }
        set out [open $outfile w 0644]
        if {!$arg(--bodyonly)} {
            puts $out $header
            if {$hasyaml} {
                set start [subst -nobackslashes -nocommands $htmlstart]            
                puts $out $start
            }
        }
        puts $out $html
        if {!$arg(--bodyonly)} {
            set footer [subst -nobackslashes -nocommands $footer]
            puts $out $footer
        }
        close $out
    } else {
        if {$outfile ne "-"} {
            set out [open $outfile w 0644]
            puts $out $yamltext
            puts $out $mdhtml
            close $out
        } else {
            puts $yamltext
            puts $mdhtml
        }
    }
}

## look for a PDF renderer: a Chromium based browser first, because it runs
## MathJax and highlight.js while WeasyPrint cannot, then WeasyPrint.
## Returns a two element list {kind executable}, or an empty list if neither
## tool is installed. The CHROME environment variable can name a specific
## browser binary.
proc ::mndoc::pdf-engine {} {
    set candidates [list]
    if {[info exists ::env(CHROME)] && $::env(CHROME) ne ""} {
        lappend candidates $::env(CHROME)
    }
    lappend candidates chromium-browser chromium google-chrome google-chrome-stable chrome
    foreach bin $candidates {
        if {[auto_execok $bin] ne ""} {
            return [list chrome $bin]
        }
    }
    if {[auto_execok weasyprint] ne ""} {
        return [list weasyprint weasyprint]
    }
    return [list]
}
## the @page paper size rule for a throwaway print copy of a document: the
## PAPER environment variable overrides, otherwise the paper follows the
## LC_PAPER locale category (which falls back to LANG), where width 216 or
## 215.9 is US Letter and every other width, including the C/POSIX locale,
## is A4 - the same rule the Makefile uses for its PDF targets.
proc ::mndoc::paper-style {} {
    set paper ""
    if {[info exists ::env(PAPER)] && $::env(PAPER) ne ""} {
        set paper $::env(PAPER)
    } else {
        set width ""
        if {![catch {exec locale -k LC_PAPER} out]} {
            regexp {width=([0-9.]+)} $out -> width
        }
        if {$width in {216 215.9}} {
            set paper Letter
        } else {
            set paper A4
        }
    }
    return "<style>@page { size: $paper; }</style>"
}
## write the paper size rule into an existing HTML file: before the closing
## head tag if the document has one, else after the opening body tag, else
## at the very beginning (a bodyonly fragment)
proc ::mndoc::paper-inject {htmlfile style} {
    if {$style eq ""} {
        return
    }
    set in [open $htmlfile r]
    set html [read $in]
    close $in
    set idx [string first "</head>" $html]
    if {$idx >= 0} {
        set html "[string range $html 0 [expr {$idx - 1}]]$style\n[string range $html $idx end]"
    } else {
        regexp {<body[^>]*>} $html -> tag
        if {[info exists tag] && $tag ne ""} {
            regsub -- $tag $html "$style\n$tag" html
        } else {
            set html "$style\n$html"
        }
    }
    set out [open $htmlfile w 0644]
    puts -nonewline $out $html
    close $out
}
## command line helper for an OUTFILE with the extension .pdf: make sure a
## renderer is installed before anything is written, then create the
## matching .html file and print that to the PDF file. Chrome and WeasyPrint
## are tried in this order, CHROME points to a specific browser binary. If
## neither tool is installed the conversion is refused, because without
## chrome/chromium or weasyprint only HTML documents can be produced.
proc ::mndoc::pdf-output {filename outfile args} {
    set engine [pdf-engine]
    if {[llength $engine] == 0} {
        return -code error "Error: PDF output needs chrome/chromium or weasyprint - without installing one of them only HTML documents can be produced!\n       Write the HTML document instead: '[file rootname $outfile].html'"
    }
    lassign $engine kind bin
    set root [file rootname $outfile]
    set htmlfile "$root.html"
    set printhtml "$root.print.html"
    set printcopy false
    if {[file normalize $htmlfile] eq [file normalize $filename] } {
        ## converting an HTML file whose own name would be the output: keep
        ## the input untouched and print a temporary inlined copy of it
        set htmlfile $printhtml
        set printcopy true
    }
    if {[catch {mndoc $filename $htmlfile {*}$args} err]} {
        file delete -force $printhtml
        return -code error $err
    }
    if {!$printcopy} {
        file copy -force $htmlfile $printhtml
    }
    paper-inject $printhtml [paper-style]
    if {$kind eq "chrome"} {
        set cmd [list {*}[auto_execok $bin] --headless=new --disable-gpu \
                 --no-pdf-header-footer --virtual-time-budget=15000 \
                 --print-to-pdf=[file normalize $outfile] \
                 "file://[file normalize $printhtml]"]
    } else {
        set cmd [list {*}[auto_execok $bin] [file normalize $printhtml] \
                 [file normalize $outfile]]
    }
    set status [catch {exec {*}$cmd 2>@1} out]
    file delete -force $printhtml
    if {$status} {
        return -code error "Error: PDF conversion with '$bin' failed!\n$out"
    }
    return $outfile
}

## the version of the latest release on GitHub: the releases/latest URL
## redirects (HTTP 302) to .../releases/tag/vX.Y.Z, which is exactly the
## check the install-mndoc.sh script performs. curl is preferred, since the
## installer needs it anyway, wget is the fallback.
proc ::mndoc::latest-version {} {
    set url "https://github.com/mittelmark/mndoc/releases/latest/"
    set out ""
    if {[auto_execok curl] ne ""} {
        if {[catch {exec curl -isS $url 2>@1} out]} {
            return -code error "Error: checking GitHub for the latest mndoc release failed: $out"
        }
        # note: greedy '.*' - a non-greedy '.*?' before /tag/v shortens the
        # whole match in Tcl's AREs and would truncate the version capture
        if {![regexp -nocase -line {^location:.*/tag/v([0-9][0-9.]*)} $out -> version]} {
            return -code error "Error: unexpected answer from GitHub while checking the latest mndoc release!"
        }
    } elseif {[auto_execok wget] ne ""} {
        catch {exec wget -S --spider $url 2>@1} out
        if {![regexp -nocase {location:.*/tag/v([0-9][0-9.]*)} $out -> version]} {
            return -code error "Error: could not read the latest mndoc release tag from GitHub!"
        }
    } else {
        return -code error "Error: 'mndoc --upgrade' needs curl or wget to check GitHub for a newer release!"
    }
    return $version
}
## is version a strictly newer than version b? compared numerically
## component by component, leading digits only, missing parts count as 0
proc ::mndoc::version-newer {a b} {
    set va [split $a .]
    set vb [split $b .]
    while {[llength $va] < [llength $vb]} { lappend va 0 }
    while {[llength $vb] < [llength $va]} { lappend vb 0 }
    foreach x $va y $vb {
        set xa 0
        set ya 0
        regexp {^[0-9]+} $x xa
        regexp {^[0-9]+} $y ya
        if {$xa > $ya} { return 1 }
        if {$xa < $ya} { return 0 }
    }
    return 0
}
## download url into the file outfile, with curl or wget
proc ::mndoc::fetch {url outfile} {
    if {[auto_execok curl] ne ""} {
        set cmd [list {*}[auto_execok curl] -fsSL $url --output $outfile]
    } elseif {[auto_execok wget] ne ""} {
        set cmd [list {*}[auto_execok wget] -q -O $outfile $url]
    } else {
        return -code error "Error: downloading '$url' needs curl or wget!"
    }
    if {[catch {exec {*}$cmd 2>@1} out]} {
        file delete -force $outfile
        return -code error "Error: downloading '$url' failed: $out"
    }
}
## 'mndoc --upgrade': check GitHub for a newer release and, if there is one,
## download and run the official install-mndoc.sh installer again, which
## refreshes the standalone binary in ~/.local/bin (a checkout of the source
## repository is not touched). The installer asks interactively whether to
## add ~/.local/bin to the PATH, so that directory is prepended to the PATH
## of the installer process - --upgrade stays non-interactive and prints a
## PATH hint itself afterwards.
proc ::mndoc::upgrade {} {
    set current [package provide mndoc]
    set latest [latest-version]
    if {![version-newer $latest $current]} {
        puts "mndoc $current is already the latest release (GitHub: v$latest)."
        return
    }
    puts "A newer mndoc release is available: GitHub v$latest, local version: $current"
    set url "https://github.com/mittelmark/mndoc/releases/latest/download/install-mndoc.sh"
    set bindir ""
    set envargs [list env]
    if {[info exists ::env(HOME)]} {
        set bindir [file join $::env(HOME) .local bin]
        set path ""
        if {[info exists ::env(PATH)]} {
            set path $::env(PATH)
        }
        lappend envargs "PATH=$bindir:$path"
    }
    set fh [file tempfile script mndoc-install-]
    close $fh
    set cmd [list {*}$envargs {*}[auto_execok bash] $script]
    if {[catch {
        fetch $url $script
        exec {*}$cmd 2>@1
    } out]} {
        file delete -force $script
        return -code error "Error: running the mndoc install script failed!\n$out"
    }
    file delete -force $script
    puts $out
    puts "mndoc was upgraded to the latest release."
    if {$bindir ne "" && (![info exists ::env(PATH)] || \
            [lsearch -exact [split $::env(PATH) ":"] $bindir] == -1)} {
        puts "Note: $bindir is not in your PATH yet, add it for example with:"
        puts "  echo \$PATH | grep -q /.local/bin || export PATH=\$HOME/.local/bin:\$PATH"
    }
}

proc ::mndoc::main {argv} {
    global argv0
    set valid_args [list --help -h --version --license --css --header --footer --mathjax \
                    --javascript --refresh --base64 --bodyonly]
    set APP $argv0
    if {[regexp {tclmain} $APP]} {
        set APP "tclmain -m mndoc"
    }
set USAGE [string map [list "\n    " "\n"] {
    Usage: __APP__ ?options? INFILE OUTFILE
           __APP__ INFILE OUTFILE ?options?

           options: ?--css file.css? ?--header header.html? ?--footer footer.html?
                    ?--mathjax true? ?--javascript JSLIB|JSFile? ?--refresh 10?
                    ?--base64 true? ?--bodyonly false?

           OUTFILE extension: .html or .htm for HTML, .md for Markdown,
                              .pdf for a PDF document printed with
                              chrome/chromium or weasyprint (refused if
                              neither of them is installed)

    Info:   __APP__ ?-h|--help? | ?--version? | ?--license? | ?--upgrade?
}]
set HELP [string map [list "\n    " "\n"] {
    mndoc __VERSION__ - Markdown to HTML converter and source code documentation tool

        converts Markdown files to HTML (optionally with syntax highlighting,
        LaTeX formulas, custom stylesheets, header and footer) and extracts
        embedded documentation written after "#'" comments from source code.

    Positional arguments (required):
    
        INFILE  - input file with:
                - pure Markdown code (file.md, .Rmd, .tmd, ...)
                - embedded Markdown comments: #' Markdown markup
                - an existing HTML file (assets are inlined into it)
                - if INFILE is given as - input is taken from STDIN

        OUTFILE - output file usually HTML or Markdown file
                - file format is deduced on file extension .html, .md or .pdf,
                - if OUTFILE is the `-` sign output is written to STDOUT
                - if INFILE and OUTFILE are HTML files just embedding of
                  local images and stylesheets is performed
                - a .pdf output first writes the matching .html file and
                  then prints it with headless chrome/chromium or, if no
                  browser is installed, with weasyprint; without either
                  tool the conversion is refused, because only HTML
                  documents can be produced
                - exception: if INFILE is already the HTML file a .pdf
                  OUTFILE would be built from (same base name, e.g.
                  sample.html -> sample.pdf), only the PDF is written,
                  because the input file must not be overwritten

    Optional arguments:

        --help, -h         - display this help page, and exit
        --version          - display version number, and exit
        --license          - display license information, and exit
        --upgrade          - check GitHub for a newer mndoc release and, if
                             there is one, run the official install script
                             again to update the standalone binary in
                             ~/.local/bin; needs curl or wget and network
                             access, the source checkout is not touched
        --css CSSFILE      - use the specified CSSFILE instead of internal default 
                             mndoc.css
        --header HTMLFILE  - file with HTML code to be included after the body tag
        --footer HTMLFILE  - file with HTML code to be included before the closing
                             body tag
        --base64     BOOL  - embed local images and CSS files as base64 data, default: true
        --javascript JSLIB - highlightjs|file1,file2,... use these Javascript libs / files, default: NULL
        --mathjax    BOOL  - Embed the Mathjax Javascript library to add LaTeX formulas, default: false
        --refresh    INT   - Create a HTML page which does automatic refreshing after N seconds, default: 0
        --bodyonly   BOOL  - omit the HTML header and footer, keeping only the body content, default: false

    Examples:

        # convert a Markdown file to HTML
        __APP__ sample.md sample.html
        
        # options may also be given before the file names
        __APP__ --css my.css --bodyonly true sample.md sample.html
        
        # convert a Markdown file to HTML with own css, header and foot
        __APP__ sample.md sample.html --css my.css --footer foot.html --header head.html
        
        # convert a Markdown file to HTML with highlight.js syntax highlighting
        __APP__ sample.md sample.html --javascript highlightjs
        
        # convert a Markdown file to HTML parsing embedded Latex Formula
        # using \\( inline formula \\) or \\[ block formula syntax \\]
        
        __APP__ sample.md sample.html --mathjax true 
        
        # convert a Markdown file to HTML without HTML header and footer
        # useful for inclusion into other documents
        
        __APP__ sample.md sample.html --bodyonly true
        
        # convert a Markdown file to PDF, which creates sample.html and
        # sample.pdf, needs chrome/chromium or weasyprint to be installed
        
        __APP__ sample.md sample.pdf --mathjax true
        
        # print an existing HTML file to PDF, sample.html stays untouched
        # and no second HTML file is written
        
        __APP__ sample.html sample.pdf
        
        # inline all local images and stylesheets into an HTML file
        __APP__ sample.html sample-out.html
        
        # create the manual page for mndoc.tcl itself from its #' comments
        __APP__ mndoc.tcl mndoc.html
        
        # extract the documentation of a CPP file as simple Markdown
        # ready to be processed further with pandoc
        __APP__ sample.cpp sample.md 

        # create a manual page for a CPP file using a custom style sheet
        __APP__ sample.cpp sample.html --css manual.css

        # check GitHub for a newer mndoc release and install it if there is
        # one (updates the standalone binary in ~/.local/bin)
        
        __APP__ --upgrade

    Author: @ Detlef Groth, University of Potsdam, Germany 2019-2026

    License: BSD-3-Clause
}]

    
    if {[lsearch -exact $argv {--version}] > -1} {
        puts "[package provide mndoc]"
    } elseif {[lsearch -exact $argv {--license}] > -1} {
        puts "BSD License - see manual page"
    } elseif {[lsearch -exact $argv {--help}] > -1 || [lsearch -exact $argv {-h}] > -1} {
        set usage [regsub -all {__VERSION__} [regsub -all {__APP__} $USAGE $APP] [package provide mndoc]]
        puts $usage
        set help [regsub -all {__VERSION__} [regsub -all {__APP__} $HELP $APP] [package provide mndoc]]
        puts $help
        exit 0
    } elseif {[lsearch -exact $argv {--upgrade}] > -1} {
        # '--upgrade' must not return to the script: the installer may just
        # have replaced the very file this interpreter is executing (an
        # installed mndoc-*.bin), so no further top-level commands of
        # [info script] may be read - exit right after the upgrade instead
        if {[catch {upgrade} err]} {
            puts $err
            exit 1
        }
        exit 0
    } else {
        # options may be given before, between or after the file names,
        # every option consumes the argument right behind it as its value
        set files [list]
        set options [list]
        set err ""
        set max [llength $argv]
        for {set i 0} {$i < $max} {incr i} {
            set opt [lindex $argv $i]
            if {[regexp {^-.+} $opt]} {
                if {$opt ni $valid_args} {
                    set err "Error: The argument '$opt' is not valid!"
                    break
                }
                incr i
                if {$i >= $max || [lindex $argv $i] in $valid_args} {
                    set err "Error: the option '$opt' needs a value!"
                    break
                }
                lappend options $opt [lindex $argv $i]
            } else {
                lappend files $opt
            }
        }
        set usage [regsub -all {__VERSION__} [regsub -all {__APP__} $USAGE $APP] [package provide mndoc]]
        if {$err ne ""} {
            puts $err
            puts $usage
            exit 0
        } elseif {[llength $files] < 2} {
            puts $usage
        } elseif {[llength $files] > 2} {
            puts "Error: expected INFILE OUTFILE, got: [join $files { }]"
            puts $usage
            exit 0
        } else {
            set outfile [lindex $files 1]
            if {[string tolower [file extension $outfile]] eq ".pdf"} {
                if {[catch {pdf-output {*}$files {*}$options} err]} {
                    puts $err
                    exit 1
                }
            } else {
                mndoc::mndoc {*}[lrange $files 0 1] {*}$options
            }
        }
    }
}
#'
#' ## <a name='format'>FORMATTING</a>
#' 
#' For a complete list of Markdown formatting commands consult the basic Markdown syntax at [https://daringfireball.net](https://daringfireball.net/projects/markdown/syntax). 
#' Here just the most basic essentials  to create documentation are described.
#' Please note, that formatting blocks in Markdown are separated by an empty line, and empty line in this documenting mode is a line prefixed with the `#'` and nothing thereafter. 
#'
#' <a name="title"> **Title, Author and Date**</a>
#' 
#' Title, author and date can be set at the beginning of the documentation in a so called YAML header. 
#' This header will be as well used by the document converter [pandoc](https://pandoc.org)  to handle various options for later processing if you extract not HTML but Markdown code from your documentation.
#'
#' A YAML header starts and ends with three hyphens. Here is the YAML header of this document:
#' 
#' ```
#' #' ---
#' #' title: mndoc - Markdown extractor and formatter
#' #' author: Dr. Detlef Groth, Schwielowsee, Germany
#' #' date: 2025-01-04
#' #' ---
#' ```
#' 
#' Those five lines produce the three lines on top of this document. You can extend the header if you would like to process your document after extracting the Markdown with other tools, for instance with Pandoc.
#'
#' The date value is normalized to `YYYY-MM-DD` if it is an ISO date such as
#' `2026-10-28` or `2026-10-28T07:33:23`; time and timezone information are
#' dropped. Unix timestamps in seconds or milliseconds are converted as well.
#' All other values, for example `28.10.2026`, are kept exactly as written.
#' This avoids stopping the conversion because of an unusual date format.
#' 
#' <a name="styling">**CSS Styles**</a>
#'
#' You can as well specify an other style sheet, than the default by adding
#' the following style information:
#'
#' ```
#' #' ---
#' #' title: mndoc - Markdown extractor and formatter
#' #' author: Dr. Detlef Groth, Schwielowsee, Germany
#' #' date: 2024-11-21
#' #' css: tufte.css
#' #' ---
#' ```
#' 
#' If you like to change the default font it is recommended to place this informaton 
#' either in the css file, or if you like you can add as well a style section to the YAML
#' either like in this example:
#'
#'
#' ```
#' #' ---
#' #' title: mndoc::mndoc 0.17.1
#' #' author: Detlef Groth, University of Potsdam, Germany
#' #' date: 2026-11-23
#' #' css: mndoc.css
#' #' style: |
#' #'   @import url('https://fonts.bunny.net/css?family=Andika&display=swap'); 
#' #'   @import url('https://fonts.bunny.net/css?family=Ubuntu+Mono&display=swap');
#' #'   body { font-family: Andika, sans-serif ; }
#' #'   pre, code { font-family: "Ubuntu Mono", monospaced ; }
#' #' ---
#' ```
#' The use of the fonts provided by [https://fonts.bunny.net](https://fonts.bunny.net)
#' is recommended if you are living in a member state of the European Union.
#'
#' <a name="headers">**Headers**</a>
#'
#' Headers are prefixed with the hash symbol, single hash stands for level 1 heading, double hashes for level 2 heading, etc.
#' Please note, that the embedded style sheet centers level 1 and level 3 headers, there are intended to be used
#' for the page title (h1), author (h3) and date information (h3) on top of the page.
#' 
#' ```
#'   #'  ## <a name="sectionname">Section title</a>
#'   #'    
#'   #'  Some free text that follows after the required empty 
#'   #'  line above ...
#' ```
#'
#' This produces a level 2 header. Please note, if you have a section name `synopsis` the code fragments thereafter will be highlighted differently than the other code fragments. You should only use level 2 and 3 headers for the documentation. Level 1 header are reserved for the title.
#' 
#' <a name="lists">**Lists**</a>
#'
#' Lists can be given either using hyphens or stars at the beginning of a line.
#'
#' ```
#' #' - item 1
#' #' - item 2
#' #' - item 3
#' ```
#' 
#' Here the output:
#'
#' - item 1
#' - item 2
#' - item 3
#' 
#' A special list on top of the help page could be the table of contents list. Here is an example:
#'
#' ```
#' #' ## Table of Contents
#' #'
#' #' - [Synopsis](#synopsis)
#' #' - [Description](#description)
#' #' - [Command](#command)
#' #' - [Example](#example)
#' #' - [Authors](#author)
#' ```
#'
#' This will produce in HTML mode a clickable hyperlink list. You should however create
#' the name targets using html code like so:
#'
#'
#'      <a name='synopsis'>Synopsis2</a> 
#'
#'
#' Another type of lists are TODO lists. mndoc has limited support for it. They are simple unnested lists starting at the beginning
#' of a line with a minus sign folled by either `[ ]` for a TODO item or a `[x]` 
#' indicator for a done item. Here an example:
#'
#' ```
#'  - [ ] Todo item 1
#'  - [ ] TODO item 2
#'  - [x] DONE item 1
#'  - [x] another item which was done already
#' ```
#'
#' Here the output:
#'
#' - [ ] Todo item 1
#' - [ ] TODO item 2
#' - [x] DONE item 1
#' - [x] another item which was done already
#'
#' <a name="hyperlinks">**Hyperlinks**</a>
#'
#' Hyperlinks are written with the following markup code:
#'
#' ```
#' [Link text](URL)
#' ```
#' 
#' Let's link to the Tcler's Wiki:
#' 
#' ```
#' [Tcler's Wiki](https://wiki.tcl-lang.org/)
#' ```
#' 
#' produces: [Tcler's Wiki](https://wiki.tcl-lang.org/)
#'
#' <a name="indentations">**Indentations**</a>
#'
#' Indentations are achieved using the greater sign:
#' 
#' ```
#' #' Some text before
#' #'
#' #' > this will be indented
#' #'
#' #' This will be not indented again
#' ```
#' 
#' Here the output:
#'
#' Some text before
#' 
#' > this will be indented
#' 
#' This will be not indented again
#'
#' Also lists can be indented:
#' 
#' ```
#' > - item 1
#'   - item 2
#'   - item 3
#' ```
#'
#' produces:
#'
#' > - item 1
#'   - item 2
#'   - item 3
#'
#' <a name="fontstyles">**Font Styles**</a>
#' 
#' Italic font style can be requested by using single stars or underlines at the beginning 
#' and at the end of the text. Bold is achieved by dublicating those symbols:
#' Monospace font appears within backticks.
#' Here an example:
#' 
#' ```
#' #' > I am _italic_ and I am __bold__! But I am programming code: `ls -l`
#' ```
#'
#' > I am _italic_ and I am __bold__! But I am programming code: `ls -l`
#' 
#' <a name="images">**Images**</a>
#'
#' If you insist on images in your documentation, images can be embedded in Markdown with a syntax close to links.
#' The links here however start with an exclamation mark:
#' 
#' ```
#' #' ![image caption](filename.png)
#' ```
#' 
#' Image attributes like width can be given after the image code like this 
#' (ignore the space after the closing parenthesis):
#' 
#' ```
#' ![dot image](../examples/dot.png){width="150px"}
#' ```
#'
#' A unitless value means pixels as well, so *width="150"* and *width="150px"*
#' are the same suggestion, and a percentage like *width="50%"* is accepted too.
#' mndoc restates the size as an inline style, because the width and height
#' *attributes* on their own are only presentational hints: PDF renderers such
#' as weasyprint ignore them completely and any stylesheet rule outranks them.
#' The author's size is thus taken as the default, while a stylesheet may still
#' apply a ceiling of its own, for instance *max-width: 100%*.
#'
#' An image that is the only content of its paragraph or list item, one that
#' stands alone, is additionally marked with a *data-figure* attribute in the
#' output. CSS cannot make that distinction itself: text nodes cannot be
#' selected, so an image sitting mid-sentence looks exactly like a lone one to
#' a selector. The bundled *book.css* uses the marker to set such a plate on
#' its own line; the marker is inert in any other stylesheet.
#'
#' Here the output:
#'
#' ![](../examples/dot.png){width="150px"}
#'
#' The source code of mndoc.tcl is a good example for usage of this source code 
#' annotation tool. Don't overuse the possibilities of Markdown, sometimes less is more. 
#' Write clear and concise, don't use fancy visual effects.
#' 
#' <a name="code-blocks">**Code blocks**</a>
#'
#' Code blocks can be started using either three or more spaces after the #' sequence 
#' or by embracing the code block with triple backticks on top and on bottom. Here an example:
#' 
#' ```
#' #' ```
#' #' puts "Hello World!"
#' #' ```
#' ```
#'
#' Here the output:
#'
#' ```
#' puts "Hello World!"
#' ```
#'
#' Since version 0.8.0 mndoc as well included the inclusion of Javascript files or libraries like the library 
#' [highlight.js](https://highlightjs.org/). Just use the command line or mndoc function argument `--javascript highlightjs`
#' and you get syntax highlighting for code blocks. Here an example:
#' 
#' ```
#' #' ```{r} 
#' #' test <- function () {
#' #'   print("testig2")
#' #' test();
#' #' ```
#' ```
#'
#' Output:
#' 
#' ```{r} 
#' test <- function () {
#'   print("testig2")
#' test();
#' ```
#' 
#' For offline highlighting of Python and R fences, copy `examples/mndoc-lite.js`
#' beside the output HTML and pass `--javascript mndoc-lite.js`. Keep the two
#' files together. The browser colors keywords, strings, comments and numbers.
#' Other languages and unmarked code blocks are left alone.
#'
#' <a name="equations">**Equations**</a>
#'
#' Since version 0.9.0 as well LaTeX equations can be embedded into Markdown
#' documents and are rendered using the [MathJax](https://www.mathjax.org/)
#' library. The equation source stays in your own document: MathJax typesets
#' it in the browser, so the rendering does not depend on an external
#' equation service (like CodeCogs, where equations are images fetched from a
#' third party domain that may disappear).
#'
#' Use the option `--mathjax true` during document conversion. You can then
#' write inline equations using `\( ... \)` or `$ ... $`, and block equations
#' using `\[ ... \]` or `$$ ... $$`. Legacy doubled-backslash forms
#' `\\( ... \\)` and `\\[ ... \\]` remain accepted for existing documents.
#' Equation bodies are protected from Markdown emphasis parsing, so
#' underscores such as `x_i` remain LaTeX instead of becoming italics.
#'
#' Here an inline example:
#'
#' ```
#' The famous Einstein equation \( E = mc^2 \) is probably the most known
#' equation world wide.
#' ```
#' 
#' And here the output (will not work on http://htmlpreview.github.io/):
#' 
#' The famous Einstein equation \( E = mc^2 \) is probably the most known
#' equation world wide. 
#' 
#' The dollar form is shorter for inline equations:
#'
#' ```
#' The relation $E = mc^2$ is a famous example.
#' ```
#'
#' And here the bracket `\[ ... \]` approach for a block equation:
#'
#' ```
#' \[ \sum_{i=0}^n i^2 = \frac{(n^2+n)(2n+1)}{6} \]
#' ```
#'
#' The output (will as well not work in Github Preview Mode):
#'
#' \[ \sum_{i=0}^n i^2 = \frac{(n^2+n)(2n+1)}{6} \]
#'
#' Multiline display equations and subscripts use the Pandoc-style `$$` form:
#'
#' ```
#' $$
#' \left(\prod_{i=1}^{n} x_i\right)^{1/n}
#' $$
#' ```
#'
#' Here the inline and block double-backslash forms remain accepted for
#' backward compatibility:
#'
#' ```
#' \\(E = mc^2\\)
#'
#' \\[
#' E = mc^2
#' \\]
#' ```
#'
#' Block equations should be usually aligned left, like in the
#' following examples:
#'
#' ```
#' <div style="display: flex;">
#' 
#' $$ \sum_{i=0}^n i^2 = \frac{(n^2+n)(2n+1)}{6} \tag{1} $$
#' 
#' </div>
#' ```
#'
#' And here the output (please note that this **does not work in Github Preview Mode**):
#' 
#' <div style="display: flex;">
#'
#' $$ \sum_{i=0}^n i^2 = \frac{(n^2+n)(2n+1)}{6} \tag{1} $$
#'
#' </div>
#'
#'
#' <a name="includes">**Includes**</a>
#' 
#' mndoc in contrast to standard markdown as well support includes. Using the 
#' 
#' `#' #include "filename.md"`
#'
#' syntax it is possible to include other markdown files. 
#' This might be useful for instance to include the same 
#' header or a footer in a set of related files.
#'
#' ## <a name='install'>INSTALLATION</a>
#' 
#' The mndoc::mndoc package can be installed either as command line application or as a Tcl module. 
#' It requires the markdown, cmdline, yaml and textutil packages from tcllib to be installed.
#' 
#' Installation as command line application is easiest by executing the following shell one liner:
#'
#' ```
#' /bin/bash -c \
#'  "$(curl -fsSL https://github.com/mittelmark/mndoc/releases/latest/download/install-mndoc.sh)"
#' ```
#'
#' Alternatively it can be installed by downloading the file 
#' [mndoc-0.1X.X.bin](https://github.com/mittelmark/mndoc/releases) from the latest release, which
#' contains the main script file and all required libraries, to your local machine. The X stands for the current release number. 
#' Rename this file to mndoc, make it executable and coy it to a folder belonging to your PATH variable.
#' 
#' Installation as command line application can be as well done by copying the `mndoc.tcl` as 
#' `mndoc` to a directory which is in your executable path. You should make this file executable using `chmod`. 
#' 
#' Installation as Tcl package by copying the mndoc folder to a folder 
#' which is in your library path for Tcl. Alternatively you can install it as Tcl modul by copying it 
#' in your module path as `mndoc-0.1X.X.tm` for instance. See the [tm manual page](https://www.tcl.tk/man/tcl8.6/TclCmd/tm.htm)
#'
#' ## <a name='see'>SEE ALSO</a>
#' 
#' - [tmdoc](https://github.com/mittelmark/tmdoc) for an approach to perform literate programming using Tcl
#' - [tcllib](https://core.tcl-lang.org/tcllib/doc/trunk/embedded/index.md) for the original mkdoc package and the 
#'   Markdown as well as the textutil packages
#' - [pandoc](https://pandoc.org) - am universal document converter
#' - [Ruff!](https://github.com/apnadkarni/ruff) Ruff! documentation generator for Tcl using Markdown syntax as well
#' 
#' ## <a name='changes'>CHANGES</a>
#'
#' - 2026-11-23 Release 0.17.1
#'       - fixed single-backslash `\( ... \)` and `\[ ... \]` equations
#'       - fixed multiline `$$ ... $$` equations containing underscores
#'       - preserved legacy double-backslash `\\\( ... \\\)` and `\\\[ ... \\\]`
#'         delimiters
#'       - fixed plain triple-backtick fenced code blocks with MathJax enabled
#' - 2026-11-02 Release 0.17.0
#'       - flexible command line option order: options may be placed before,
#'         between or after the two file arguments, each directly followed
#'         by its value
#'       - new .pdf output: an OUTFILE with the .pdf extension first writes
#'         the matching HTML file and prints it to PDF with headless
#'         chrome/chromium or weasyprint (both engines render MathJax
#'         equations and highlight.js code, WeasyPrint alone cannot);
#'         without either tool mndoc refuses, as then only HTML documents
#'         can be produced
#'       - shared print fit in the stylesheets (@media print) and the paper
#'         size now follows the locale: A4 by default, US Letter for
#'         locales such as en_US, overridable with PAPER=...
#'       - mndoc --upgrade checks GitHub for a newer release (the release
#'         tag behind the releases/latest redirect) and, if one exists,
#'         runs the install-mndoc.sh installer again to refresh the
#'         standalone binary in ~/.local/bin
#'       - -h alias for --help; help page repositioned with Markdown to HTML
#'         conversion first
#' - 2026-10-31 Release 0.16.0
#'       - new book.css stylesheet: a flat, greyish layout in the style of a
#'         traditional book, self-contained without remote font imports
#'       - images that are the only content of their paragraph or list item
#'         are marked with data-figure, which book.css uses to tell a figure
#'         from an inline ornament; CSS alone cannot tell them apart, because
#'         text nodes are invisible to selectors
#'       - explicit image sizes are honored: *width="800"* is restated as an
#'         inline style and the width/height attributes are normalized to the
#'         unitless integers the HTML spec requires, so renderers like
#'         weasyprint no longer drop the author's size; while no size is
#'         given, stylesheet defaults such as the book text-height cap apply
#'       - reading measure widened from 800px to 1000px; mndoc.css is now
#'         centred with a 1000px maximum width
#'       - fix --css embedding to resolve relative to the document rather
#'         than the current working directory
#'       - declare the output charset so UTF-8 text renders correctly
#' - 2026-10-27 Release 0.15.5
#'       - fix YAML date handling for non-ISO date formats; unknown dates are
#'         kept as written instead of aborting the conversion
#' - 2026-01-28 Release 0.15.4
#'       - fixing fixing LICENSE issues stating mixes of BSD/MIT, LICENSE should be BSD3
#'       - fixing more issues with pipes in text
#' - 2026-01-20 Release 0.15.3
#'       - fixing issues with pipes in text, leading to tables, can be avoided by adding backticks around
#'         pipes
#' - 2025-12-12 Release 0.15.2
#'      - also files with extension .Rmd, .rmd, .Pmd, .pmd, .Tmd and .tmd are taken as Markdown input
#'      - support for br-tags in yaml title section
#' - 2025-12-01 Release 0.15.1
#'      - fix for non-existing stylesheet files like mndoc.css or tmdoc.css taking them from the 
#'        package folder
#' - 2025-11-20 Release 0.15.0
#'      - support for """#' and /**#' to start Markdown blocks and """ */ to end Markdown blocks
#'        to document for example the Julia language
#' - 2025-10-30 Release 0.14.2
#'      - mathjax inline equations with $ equation $ to avoid backslash issues
#' - 2025-10-26 Release 0.14.1
#'      - file application cache file right fix for multiple users on the same machine try to run mndoc
#' - 2025-10-23 Release 0.14.0
#'      - adding support for inlining local images and stylesheets into existing
#'        HTML files
#'      - adding option --bodyonly to omit HTML header and footer as well as body tag
#'      - support for style section in YAML header for instance to install and use Bunny fonts
#'      - support for simple todo lists
#'      - support for image attributes like width
#' - 2025-10-16 Release 0.13.0
#'      - renamed to mndoc with version 0.13.0 to avoid name collisions with
#'        mkdoc package in tcllib
#' - 2025-01-26 Release 0.11.3
#'      - fixing wrong command line argument crash
#'      - fixing uneven length option list
#' - 2025-01-18 Release 0.11.2
#'      - fixing inline multiple images on the same line
#' - 2025-01-04 Release 0.11.1
#'      - fixing outfile ending with Tmd, Rmd etc seen as HTML files
#' - 2025-01-04 Release 0.11.0
#'      - Tcl 9 support
#' - 2024-12-24 Release 0.10.2
#'      - amp-amp fix for source code blocks
#' - 2024-11-28 Release 0.10.1
#'      - minor documentation fix
#' - 2024-11-28 Release 0.10.0
#'      - support for refresh option to autorefresh a HTML page 
#'      - removed run support, use pantcl instead
#'      - fixing issues with greater, lower and quote signs in code fragments
#'      - removing inlining external javascript files into HTML output
#'      - adding --base64 option to inline local images and css files
#' - 2024-11-16 Release 0.9.0
#'      - support for mathjax
#' - 2023-11-17 Release 0.8.0 
#'      - removed hook package, sorry do not understand what it is doing
#'        and what is the benefit and I could not extend my code with this 
#'      - adding --header and --footer options
#'      - adding --javascript option, single oder multiple files
#'      - extending --css option, single or multiple files
#'      - support for syntax highlighting using highlight.js Javascript
#'      - fixing issues with triple backtick codes, by fixing markdown package
#'        (issue is done on tcllib)
#'      - adding example file in examples to show syntax highlighting
#'      - adding Makefile to build standalone application using tpack (80kb)
#' - 2023-09-07 Release 0.7.1 - image tag fix 
#' - 2022-04-01 Release 0.7.0
#'      - removing features to simplify the code, so removed plugin support, underline placeholder and sorting facilities to reduce code size
#'      - creating tcllib compatible manual page
#'      - aku changes and fixes to include mndoc into tcllib's infrastructure
#'      - splitting of command line app to the apps folder
#'      - adding hook package requirement (benefit?)
#'      - changing license to BSD
#' - 2022-02-11 Release 0.6.0 
#'      - parsing yaml header
#'      - workaround for images
#'      - making standalone using tpack.tcl [mndoc-0.6.bin](https://github.com/mittelmark/DGTcl/blob/master/bin/mndoc-0.6.bin)
#'      - terminal help update and cleanup
#'      - moved to Github in Wiki
#'      - code cleanup
#' - 2020-12-30 Release 0.5 (rox2md @section support with preformatted, emph and strong/bold)
#' - 2020-11-11 command line option  --run with seconds
#' - 2020-11-10 Release 0.4
#' - 2020-11-09 argument --run support
#' - 2020-09-01 Roxygen2 plugin
#' - 2020-02-27 support for \_\_DATE\_\_, \_\_PKGNAME\_\_, \_\_PKGVERSION\_\_ macros  in Tcl code based on package provide line
#' - 2020-02-26 Release 0.3 to fossil
#' - 2020-02-26 Making standalone file using pkgDeps and mk_tm
#' - 2020-02-26 Adding stylesheet option --css 
#' - 2020-02-26 Adding files pandoc.css and dgw.css
#' - 2020-02-02 Adding include syntax
#' - 2020-01-05 Documentation fixes and version information
#' - 2019-12-06 Partial R-Roxygen/Markdown support
#' - 2019-11-28 Release 0.2 to fossil
#' - 2019-11-28 Kit version
#' - 2019-11-27 Documentation fixes
#' - 2019-11-22 Adding direct conversion from Markdown files to HTML files.
#' - 2019-11-19 Release 0.1
#'
#' ## <a name='todo'>TODO</a>
#'
#' - [x] font embedding using https://european-alternatives.eu/de/produkt/bunny-fonts 
#'   currently Ubuntu Mono and Andika are used from there within the default stylesheet (done)
#' - [ ] dtplite support ?
#' - [ ] inline online images and online stylesheets?
#'
#' ## <a name='authors'>AUTHOR(s)</a>
#'
#' The **mndoc::mndoc** package was written by Detlef Groth, University of Potdam, Germany.
#'
#' ## <a name='license'>LICENSE AND COPYRIGHT</a>
#'
#' 
#' BSD 3-Clause License
#'  
#' Copyright (c) 2019-2026, Detlef Groth
#'  
#' Redistribution and use in source and binary forms, with or without
#' modification, are permitted provided that the following conditions are met:
#' 
#' 1. Redistributions of source code must retain the above copyright notice, this
#'    list of conditions and the following disclaimer.
#' 
#' 2. Redistributions in binary form must reproduce the above copyright notice,
#'    this list of conditions and the following disclaimer in the documentation
#'    and/or other materials provided with the distribution.
#' 
#' 3. Neither the name of the copyright holder nor the names of its
#'    contributors may be used to endorse or promote products derived from
#'    this software without specific prior written permission.
#' 
#' THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
#' AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
#' IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
#' DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE
#' FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
#' DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
#' SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
#' CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
#' OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
#' OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
#' 
