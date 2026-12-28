deploy:
	$(eval VERSION := $(shell cat scripts/set_defaults.sh | grep 'CODECOV_WRAPPER_VERSION=' | cut -d\" -f2))
	git tag v$(VERSION) -s -m ""
	git tag -f v0 -s -m ""
	git push --atomic origin refs/tags/v$(VERSION) +refs/tags/v0
