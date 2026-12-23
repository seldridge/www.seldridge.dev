.PHONY: all clean deploy host
.PRECIOUS: build/%

all: \
	$(patsubst src/%.md,build/%.html,$(shell find src -type f -name '*.md')) \
	$(patsubst src/briefs/%.md,build/briefs/%.pdf,$(shell find src/briefs -type f -name '*.md')) \

clean:
	rm -rf build/

# This assumes that the branch `deploy` doesn't already exist.  This is true of
# CI environments, but may not be true of a local checkout.
deploy: all
	git checkout --orphan deploy
	git rm -rf .
	mv build/* .
	git add *.html *.css CNAME briefs/
	git commit -m "Automated deployment"
	git push --force origin deploy

# Start a local webserver on port 8000 to host the website.
host: all
	python -m http.server 8000 -d build

GIT_REF := $(shell git describe --always --dirty --tags 2>/dev/null || echo "draft")
pandoc-options=\
	--bibliography include/bib.bib \
  --filter pandoc-crossref \
	--citeproc \
	--csl include/association-for-computing-machinery.csl \
	--lua-filter scripts/briefs.lua \
	--metadata link-citations=true \
	--metadata gitref="$(GIT_REF)" \
  --metadata sourcepath="$(patsubst build/%,%,$@)" \

pandoc-briefs-options=\
	--number-sections

build/briefs/%.html: src/briefs/%.md src/briefs/common.yml include/bib.bib include/brief.tex include/template.tex include/association-for-computing-machinery.csl
	pandoc $(pandoc-options) $(pandoc-briefs-options) --metadata-file=src/briefs/common.yml -H src/header.html -s -M document-css=true -o $@ $<

build/briefs/%.pdf: src/briefs/%.md src/briefs/common.yml include/bib.bib include/brief.tex include/template.tex include/association-for-computing-machinery.csl
	pandoc $(pandoc-options) --template=include/template.tex --metadata-file=src/briefs/common.yml --pdf-engine=lualatex -o $@ $<

build/%.html: src/%.md include/bib.bib include/association-for-computing-machinery.csl src/header.html build/style.css build/CNAME build/redirect.html scripts/briefs.lua
	pandoc $(pandoc-options) -H src/header.html -s -M document-css=true -o $@ $<

build/%: src/% | build/
	cp $< $@

build/:
	mkdir $@
