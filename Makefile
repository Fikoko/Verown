# Usage: make          build CompCert's Clight files (first time) and Verown
#        make cli      build the command-line tool, build/verown
#        make test     check the tool against Rocq and the expected verdicts
#        make clean    remove build products, keep the fetched CompCert files

ROCQ ?= rocq
OCAMLOPT ?= ocamlopt
FLAGS := $(shell cat _CoqProject)
QUIET := -w -deprecated -w -deprecated-native-compiler-option -native-compiler no

COMPCERT := $(addprefix _compcert/,$(shell cat scripts/compcert-files.txt))
VEROWN := $(wildcard theories/*.v) $(wildcard tests/canon-c/*.v)

all: .depend
	$(MAKE) -f Makefile $(VEROWN:.v=.vo) BUILD=1

# Fetched again whenever the list of files changes.
_compcert/LICENSE: scripts/compcert-files.txt scripts/fetch-compcert.sh
	rm -rf _compcert
	./scripts/fetch-compcert.sh
	touch $@

.depend: $(VEROWN) _compcert/LICENSE
	$(ROCQ) dep $(FLAGS) $(COMPCERT) $(VEROWN) > $@

_compcert/%.vo: _compcert/%.v
	$(ROCQ) c -q $(QUIET) -w none $(FLAGS) $<

theories/%.vo: theories/%.v
	$(ROCQ) c -q $(QUIET) $(FLAGS) $<

tests/%.vo: tests/%.v
	$(ROCQ) c -q $(QUIET) $(FLAGS) $<

# The extracted checker is compiled with warnings off: it is generated.
CLI := clight_file signature_file show dump containers slots guess reading verown

build/core.ml: cli/Extract.v all
	mkdir -p build
	$(ROCQ) c -q $(QUIET) $(FLAGS) $<

build/verown: build/core.ml $(CLI:%=cli/%.ml)
	cp $(CLI:%=cli/%.ml) build/
	cd build && $(OCAMLOPT) -w -a -c core.mli core.ml
	cd build && $(OCAMLOPT) -w +a-4-9-40-41-42-44-45-70 -o verown unix.cmxa core.cmx $(CLI:%=%.ml)

cli: build/verown

test: build/verown
	ROCQ="$(ROCQ)" sh tests/cli/run.sh

clean:
	rm -rf build
	find theories tests cli _compcert -name '*.vo*' -o -name '*.glob' -o -name '.*.aux' | xargs rm -f
	rm -f .depend

ifdef BUILD
include .depend
endif

.PHONY: all cli test clean
