#!/bin/bash
# The translated READMEs, named one by one, shared by tests/count-check.sh and
# tests/token-budget.sh so the two guards can never check different sets.
#
# Named, never globbed: count-check.sh's "i18n file inventory" section compares this
# list with the README.*.md files under i18n/ and fails on any difference, so a new
# translation cannot ship without its bindings. To add a language, see "Adding a
# translation" in CONTRIBUTING.md.
#
# CJK translations write the cost-table names with full-width parentheses and the
# 、 separator; the others keep ASCII parentheses and commas (token-budget.sh reads
# the two groups with different anchors).

# shellcheck disable=SC2034 # consumed by the scripts that source this file
I18N_CJK=(i18n/README.ja.md i18n/README.ko.md i18n/README.zh.md i18n/README.zh-TW.md)
# shellcheck disable=SC2034
I18N_LATIN=(i18n/README.fr.md i18n/README.de.md i18n/README.ru.md i18n/README.es.md
  i18n/README.pt-BR.md i18n/README.id.md)
# shellcheck disable=SC2034
I18N_FILES=("${I18N_CJK[@]}" "${I18N_LATIN[@]}")
# shellcheck disable=SC2034
ALL_READMES=(README.md "${I18N_FILES[@]}")
