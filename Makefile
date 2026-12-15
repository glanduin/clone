PREFIX ?= /usr/local

.PHONY: install install-user deps check uninstall

install:
	./install.sh --prefix $(PREFIX)

install-user:
	./install.sh --user

deps:
	./install.sh --deps-only

check:
	bash -n clone

uninstall:
	rm -f $(PREFIX)/bin/clone
