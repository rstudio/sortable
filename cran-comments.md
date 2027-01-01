## Minor release

This release has one breaking change: support for shiny modules is now on by
default. This changes the HTML ids of the containers of lists, e.g. from
`rank-list-myid` to `myid-rank-list`. Users can keep the old ids by calling
`enable_modules(FALSE)`. The change is described in NEWS and in a vignette, and
is announced when the package is attached.

## Test environments

* local Windows 11 install, R 4.6.2
* TODO before submission: GitHub Actions (Ubuntu, macOS and Windows), for version 0.7.0
* TODO before submission: win-builder (R-devel)

## R CMD check results

0 errors | 0 warnings | 1 note

* checking for non-standard things in the check directory ... NOTE
  Found the following files/directories: 'NULL'

  This occurs only on my local Windows machine. It is not caused by this package:
  an empty package that imports cli gives the same note.

## Reverse dependencies

I compared R CMD check results for the CRAN version (0.6.0) and this version, on
Windows with R 4.5.2.

* All 28 CRAN packages were checked. I found no new problems.
* 2 of the 6 Bioconductor packages were checked, with no new problems. I could not
  check the other 4 (bettr, carnation, musicatk and spatialHeatmap), because they
  or their dependencies could not be installed. I searched their source code, and
  none of them use the ids that have changed.
