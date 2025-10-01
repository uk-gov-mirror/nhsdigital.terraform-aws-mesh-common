SHELL:=/bin/bash -O globstar
.SHELLFLAGS = -ec
.PHONY:
.DEFAULT_GOAL := list
# this is just to try and supress errors caused by poetry run
export PYTHONWARNINGS=ignore:::setuptools.command.install

list:
	@grep '^[^#[:space:]].*:' Makefile

pwd := ${PWD}
dirname := $(notdir $(patsubst %/,%,$(CURDIR)))

install:
	asdf install
	poetry install
	poetry sync
	poetry run pre-commit install
	poetry run pre-commit autoupdate

update:
	poetry update

pre-commit:
	@poetry run pre-commit run --all-files

format:
	terraform fmt --recursive

format-check:
	terraform fmt -check -recursive
