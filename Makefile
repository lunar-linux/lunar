
VERSION = 70

bin_PROGS = prog/lvu prog/lvis prog/lsh
sbin_PROGS = prog/lin prog/lrm prog/lunar prog/lget

plug_LIBS = $(shell ls -1 plugins/*)
core_LIBS = $(shell ls -1 libs/*)
menu_LIBS = $(shell ls -1 menu/*)

etc = etc/config etc/dialogrc
mirrors = $(shell ls -1 mirrors/*)
blacklist = $(shell ls -1 blacklist/*)
compilers = $(shell ls -1 compilers/*)
mans = $(shell ls -1 man/*)

all:

.PHONY:
install: .PHONY
	install -d $(DESTDIR)/etc/lunar
	for F in $(etc) ; do \
	  install -m0644 $$F $(DESTDIR)/etc/lunar/ ; \
	done
	install -d $(DESTDIR)/etc/lunar/local/depends
	install -d $(DESTDIR)/var/lib/lunar/menu
	for F in $(menu_LIBS) ; do \
	  install -m0644 $$F $(DESTDIR)/var/lib/lunar/menu/ ; \
	done
	install -d $(DESTDIR)/var/lib/lunar/functions
	for F in $(core_LIBS) ; do \
	  install -m0644 $$F $(DESTDIR)/var/lib/lunar/functions/ ; \
	done
	printf '# written by make install, do not edit\nLUNAR_TOOLS_VERSION=%s\n' '$(VERSION)' \
	  > $(DESTDIR)/var/lib/lunar/functions/version.lunar
	chmod 0644 $(DESTDIR)/var/lib/lunar/functions/version.lunar
	install -d $(DESTDIR)/var/lib/lunar/plugins
	for F in $(plug_LIBS) ; do \
	  install -m0644 $$F $(DESTDIR)/var/lib/lunar/plugins/ ; \
	done
	install -d $(DESTDIR)/bin
	for F in $(bin_PROGS) ; do \
	  install -m0755 $$F $(DESTDIR)/bin/ ; \
	done
	install -d $(DESTDIR)/sbin
	for F in $(sbin_PROGS) ; do \
	  install -m0755 $$F $(DESTDIR)/sbin/ ; \
	done
	install -d $(DESTDIR)/etc/lunar/mirrors
	for F in $(mirrors) ; do \
	  install -m0644 $$F $(DESTDIR)/etc/lunar/mirrors/ ; \
	done
	install -d $(DESTDIR)/var/state/lunar
	for F in $(blacklist) ; do \
	  install -m0644 $$F $(DESTDIR)/var/state/lunar/ ; \
	done
	install -d $(DESTDIR)/var/lib/lunar/compilers ; \
	for F in $(compilers) ; do \
	  install -m0755 $$F $(DESTDIR)/var/lib/lunar/compilers/ ; \
	done
	install -d $(DESTDIR)/var/lib/lunar
	install -m0755 misc/bootstrap $(DESTDIR)/var/lib/lunar/
	install -m0644 misc/excluded $(DESTDIR)/var/lib/lunar/
	install -m0644 misc/protected $(DESTDIR)/var/lib/lunar/
	install -m0644 misc/solo $(DESTDIR)/var/lib/lunar/
	install -m0644 misc/sustained $(DESTDIR)/var/lib/lunar/
	install -m0644 misc/toolchain $(DESTDIR)/var/lib/lunar/
	install -m0755 misc/unset.sh $(DESTDIR)/var/lib/lunar/
	install -d $(DESTDIR)/var/log/lunar/compile
	install -d $(DESTDIR)/var/log/lunar/install
	install -d $(DESTDIR)/var/log/lunar/md5sum
	install -d $(DESTDIR)/var/log/lunar/queue
	install -d $(DESTDIR)/var/cache/lunar
	install -d $(DESTDIR)/var/spool/lunar
	for F in $(mans) ; do \
	  EXT=`echo $$F | sed 's/.*[.]//'` ; \
	  install -d $(DESTDIR)/usr/share/man/man$$EXT ; \
	  install -m0644 $$F $(DESTDIR)/usr/share/man/man$$EXT/ ; \
	done
	# easy way out for the docs:
	install -d $(DESTDIR)/usr/share/doc/lunar
	cp -av doc $(DESTDIR)/usr/share/doc/lunar/

tag:
	git tag v$(VERSION)

# Bump VERSION by one, commit, tag and push the branch and the tag together.
# Refuses to run unless on a clean master that matches origin/master, so the
# release commit always lands on master and never only behind a tag.
bump-version:
	@set -e; \
	branch=$$(git rev-parse --abbrev-ref HEAD); \
	[ "$$branch" = master ] || { echo "bump-version: on '$$branch', not master" >&2; exit 1; }; \
	git diff --quiet && git diff --cached --quiet || { echo "bump-version: uncommitted changes" >&2; exit 1; }; \
	git fetch -q origin master; \
	[ "$$(git rev-parse HEAD)" = "$$(git rev-parse origin/master)" ] || { echo "bump-version: master differs from origin/master, pull or push first" >&2; exit 1; }; \
	new=$$(( $(VERSION) + 1 )); \
	git rev-parse -q --verify "refs/tags/v$$new" >/dev/null && { echo "bump-version: tag v$$new already exists" >&2; exit 1; }; \
	sed -i.bak "s/^VERSION = $(VERSION)$$/VERSION = $$new/" Makefile && rm -f Makefile.bak; \
	grep -q "^VERSION = $$new$$" Makefile || { echo "bump-version: could not update VERSION" >&2; exit 1; }; \
	git commit -q -m "chore: bump version to $$new" Makefile || { git checkout -- Makefile; exit 1; }; \
	git tag "v$$new"; \
	git push --atomic origin master "v$$new"; \
	echo "Released v$$new"

dist:
	git archive --format=tar --prefix="lunar-$(VERSION)/" v$(VERSION) | bzip2 > lunar-$(VERSION).tar.bz2

tell:
	@echo "lunar-$(VERSION).tar.bz2"
