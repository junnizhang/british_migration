# Fetch figures and tables from the analysis, and check the paper builds.
#
#   make          copy figures and tables that are missing or out of date
#   make check    fetch, then compile the paper locally and fail on
#                 missing files or undefined references or citations
#   make unused   list files in figures/ and tables/ that main.tex does not use
#
# The paper is written in Overleaf, which syncs with this repo through
# GitHub. Pull before running make, and commit and push the results after.
#
# The files to fetch are read from main.tex (\includegraphics{figures/...}
# and \input{tables/...}, ignoring commented-out lines), so adding a figure
# in Overleaf needs no change here. This Makefile does not rerun the
# analysis: run make in the analysis folder first.

analysis := ../england-migration
build := build

# main.tex with comments removed
uncommented := sed -e 's/^%.*//' -e 's/\([^\\]\)%.*/\1/' main.tex

figures := $(shell $(uncommented) \
  | grep -o '\\includegraphics *\(\[[^]]*\]\)\? *{figures/[^}]*}' \
  | sed 's/.*{\(.*\)}/\1/')
figures := $(addsuffix .pdf,$(figures:.pdf=))

tables := $(shell $(uncommented) \
  | grep -o '\\input *{tables/[^}]*}' \
  | sed 's/.*{\(.*\)}/\1/')
tables := $(addsuffix .tex,$(tables:.tex=))


.PHONY: all
all: $(figures) $(tables)

figures/%.pdf: $(analysis)/out/%.pdf
	cp $< $@

tables/%.tex: $(analysis)/out/%.tex
	cp $< $@


.PHONY: check
check: all
	latexmk -pdf -outdir=$(build) -interaction=nonstopmode -halt-on-error -quiet main.tex
	@if grep -E 'undefined|Undefined' $(build)/main.log; then \
	  echo "Undefined references or citations: see above."; exit 1; \
	else \
	  echo "Paper compiles, with all $(words $(figures)) figures and $(words $(tables)) tables."; \
	fi


.PHONY: unused
unused:
	@for f in figures/* tables/*; do \
	  case " $(figures) $(tables) " in \
	    *" $$f "*) ;; \
	    *) echo "$$f" ;; \
	  esac; \
	done


.PHONY: clean
clean:
	rm -rf $(build)
