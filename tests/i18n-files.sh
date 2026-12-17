#!/bin/bash
# The translated READMEs, named one by one, shared by tests/count-check.sh and
# tests/token-budget.sh so the two guards can never check different sets.
#
# Named, never globbed: count-check.sh's "i18n file inventory" section compares this
# list with the README.*.md files under i18n/ and fails on any difference, so a new
# translation cannot ship without its bindings. To add a language, see "Adding a
# translation" in CONTRIBUTING.md.
#
# ja, zh and zh-TW write the cost-table names with full-width parentheses and the
# 、 separator; ko writes ASCII ones and has its own rows in token-budget.sh.
# I18N_LATIN holds every other translation, Latin or Cyrillic script:
# ASCII parentheses and commas, and four-digit token figures with no separator
# ("3300"), because a comma is the decimal mark in those languages. The two groups
# are read with different anchors. An I18N_LATIN entry gets the structural bindings
# with no further edit; CJK bindings are written per file, so count-check.sh fails
# on a CJK entry that has none.

# shellcheck disable=SC2034 # consumed by the scripts that source this file
I18N_CJK=(i18n/README.ja.md i18n/README.ko.md i18n/README.zh.md i18n/README.zh-TW.md)
# shellcheck disable=SC2034
I18N_LATIN=(i18n/README.fr.md i18n/README.de.md i18n/README.ru.md i18n/README.es.md
  i18n/README.pt-BR.md i18n/README.id.md)
# shellcheck disable=SC2034
I18N_FILES=("${I18N_CJK[@]}" "${I18N_LATIN[@]}")
# shellcheck disable=SC2034
ALL_READMES=(README.md "${I18N_FILES[@]}")
