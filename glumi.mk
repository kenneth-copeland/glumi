# glumi.mk — Include this in your project Makefile for Make-integrated
# Pulumi infrastructure management.
#
# Usage in your Makefile:
#   include path/to/glumi.mk
#
#   networking.yaml.enc: networking.ts config.json
#   compute.yaml.enc: compute.py config.json networking.yaml.enc
#
# Then:
#   make                           # apply all
#   make PREVIEW=1                 # dry-run all (pulumi preview)
#   make DIFF=1                    # preview with property diffs
#   make STACK=prod                # target production stack
#   make DESTROY=1 networking.yaml.enc  # tear down one unit
#   make -n                        # auto-switches to preview mode

GLUMI       ?= glumi
GLUMI_STACK ?= dev
GFLAGS      ?=

# make -n auto-switches to preview mode
ifneq (,$(findstring n,$(firstword $(MAKEFLAGS))))
  GFLAGS += --preview
endif

ifdef PREVIEW
  GFLAGS += --preview
endif

ifdef DIFF
  GFLAGS += --diff
endif

ifdef DESTROY
  GFLAGS += --destroy
endif

# Pattern rules for all supported languages
%.yaml.enc: %.ts
	$(GLUMI) $(GFLAGS) -s $(GLUMI_STACK) $<

%.yaml.enc: %.js
	$(GLUMI) $(GFLAGS) -s $(GLUMI_STACK) $<

%.yaml.enc: %.py
	$(GLUMI) $(GFLAGS) -s $(GLUMI_STACK) $<

%.yaml.enc: %.go
	$(GLUMI) $(GFLAGS) -s $(GLUMI_STACK) $<
