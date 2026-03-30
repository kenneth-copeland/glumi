PREFIX  ?= /usr/local
BINDIR  ?= $(PREFIX)/bin
SCRIPT  := glumi
INCLUDE := glumi.mk
TESTS   := $(wildcard tests/test-*.sh)
STAMP   := .tests-passed

.PHONY: install uninstall check-path test clean help

install: $(STAMP)
	@mkdir -p $(BINDIR)
	@if [ -w $(BINDIR) ]; then \
		cp $(SCRIPT) $(BINDIR)/$(SCRIPT); \
		chmod +x $(BINDIR)/$(SCRIPT); \
		echo "Installed $(SCRIPT) to $(BINDIR)/$(SCRIPT)"; \
	else \
		echo "$(BINDIR) is not writable."; \
		echo "Either run:"; \
		echo "  sudo make install"; \
		echo "Or install to your home directory:"; \
		echo "  make install PREFIX=~/.local"; \
		exit 1; \
	fi
	@mkdir -p $(PREFIX)/share/glumi
	@cp $(INCLUDE) $(PREFIX)/share/glumi/$(INCLUDE)
	@echo "Installed $(INCLUDE) to $(PREFIX)/share/glumi/$(INCLUDE)"
	@$(MAKE) --no-print-directory check-path

$(STAMP): $(SCRIPT) $(INCLUDE) $(TESTS) tests/run-tests.sh
	@tests/run-tests.sh
	@touch $(STAMP)

test: $(STAMP)

uninstall:
	rm -f $(BINDIR)/$(SCRIPT)
	rm -rf $(PREFIX)/share/glumi
	@echo "Removed $(SCRIPT) and glumi.mk"

check-path:
	@case ":$$PATH:" in \
		*:$(BINDIR):*) ;; \
		*) \
			echo ""; \
			echo "Note: $(BINDIR) is not on your PATH. Add it with:"; \
			echo "  export PATH=\"$(BINDIR):\$$PATH\""; \
			;; \
	esac

clean:
	rm -f $(STAMP)

help:
	@echo "Usage:"
	@echo "  make install            Install to /usr/local/bin (may need sudo)"
	@echo "  make install PREFIX=DIR Install to DIR/bin"
	@echo "  make test               Run tests"
	@echo "  make clean              Remove test stamp (forces retest)"
	@echo "  make uninstall          Remove from $(BINDIR)"
