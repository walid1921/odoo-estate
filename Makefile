.PHONY: lint-fix
lint-fix:
	- mkdir -p test-reports
	- ruff check ./addons/custom --output-format=junit > ./test-reports/ruff.xml || true

.PHONY: submodule-update
submodule-update:
	- git submodule update --init --remote ${SUBMODULE}

TEMPLATE_REMOTE ?= template
TEMPLATE_URL ?= git@bitbucket.org:kskagentur/odoo-template.git
TEMPLATE_BRANCH ?= main

.PHONY: template-sync
template-sync:
	@git remote get-url $(TEMPLATE_REMOTE) >/dev/null 2>&1 || git remote add $(TEMPLATE_REMOTE) $(TEMPLATE_URL)
	git fetch $(TEMPLATE_REMOTE)
	git checkout -b sync/template-$$(date +%Y-%m-%d)
	git merge $(TEMPLATE_REMOTE)/$(TEMPLATE_BRANCH) --no-ff -m "chore: sync template"

ODOO_BIN ?= ./odoo-bin
ODOO_CONF ?= odoo.conf
ADDONS_DIR ?= addons/custom

.PHONY: i18n-export
i18n-export:
	@test -n "$(ADDON)" || { echo "Usage: make i18n-export ADDON=<module_name>"; exit 1; }
	$(ODOO_BIN) i18n export -c $(ODOO_CONF) $(ADDON)

.PHONY: i18n-compile
i18n-compile:
	@test -n "$(ADDON)" || { echo "Usage: make i18n-compile ADDON=<module_name>"; exit 1; }
	@command -v msgfmt >/dev/null 2>&1 || { echo "msgfmt not found. Install gettext (brew install gettext)."; exit 1; }
	@for po in $(ADDONS_DIR)/$(ADDON)/i18n/*.po; do \
		[ -f "$$po" ] || { echo "No .po files in $(ADDONS_DIR)/$(ADDON)/i18n"; exit 1; }; \
		mo="$${po%.po}.mo"; \
		echo "msgfmt $$po -> $$mo"; \
		msgfmt "$$po" -o "$$mo"; \
	done