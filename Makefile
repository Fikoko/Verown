# Usage: make          build CompCert's Clight files (first time) and Verown
#        make clean    remove build products, keep the fetched CompCert files

ROCQ ?= rocq
FLAGS := $(shell cat _CoqProject)
QUIET := -w -deprecated -w -deprecated-native-compiler-option -native-compiler no

COMPCERT := $(addprefix _compcert/,$(shell cat scripts/compcert-files.txt))
VEROWN := $(wildcard theories/*.v)

all: .depend
	$(MAKE) -f Makefile $(VEROWN:.v=.vo) BUILD=1

_compcert:
	./scripts/fetch-compcert.sh

.depend: $(VEROWN) scripts/compcert-files.txt | _compcert
	$(ROCQ) dep $(FLAGS) $(COMPCERT) $(VEROWN) > $@

_compcert/%.vo: _compcert/%.v
	$(ROCQ) c -q $(QUIET) -w none $(FLAGS) $<

theories/%.vo: theories/%.v
	$(ROCQ) c -q $(QUIET) $(FLAGS) $<

clean:
	find theories _compcert -name '*.vo*' -o -name '*.glob' -o -name '.*.aux' | xargs rm -f
	rm -f .depend

ifdef BUILD
include .depend
endif

.PHONY: all clean
