SRC = $(wildcard src/*.py)
# Override with `make PYTHONVERSION=3.14`.
PYTHONVERSION ?= 3.14

.PHONY: env clean-env dev deps format lint test bump-version

env:
	uv venv --seed --python $(PYTHONVERSION)
	uv sync --dev

clean-env:
	rm -rf .venv
	rm -rf .pytest_cache
	rm -rf .ruff_cache
	rm uv.lock

dev: env
	uv pip install -r pyproject.toml
	uv pip install -U --no-deps -e ./engine
	uv pip install -U --no-deps -e ./plugins/auth/basic-auth
	uv pip install -U --no-deps -e ./plugins/clients/apps-client
	uv pip install -U --no-deps -e ./plugins/data/dataframes
	uv pip install -U --no-deps -e ./plugins/ops/apps-visualizer
	uv pip install -U --no-deps -e ./plugins/ops/config-manager
	uv pip install -U --no-deps -e ./plugins/ops/log-streamer
	uv pip install -U --no-deps -e ./plugins/storage/fs
	uv pip install -U --no-deps -e ./plugins/storage/redis
	uv pip install -U --no-deps -e ./plugins/streams/redis
	uv pip install -U --no-deps -e ./apps/examples/simple-example
	uv pip install -U --no-deps -e ./apps/examples/client-example
	uv pip install -U --no-deps -e ./apps/examples/dataframes-example

ci-deps:
	uv venv --seed --python $(PYTHONVERSION)
	uv sync --dev
	uv pip install -r pyproject.toml

format-module:
	uv run --no-sync ruff format $(MODULEFOLDER)/src/ $(MODULEFOLDER)/test/
	uv run --no-sync ruff check $(MODULEFOLDER)/src/ $(MODULEFOLDER)/test/ --fix

format:
	make MODULEFOLDER=engine format-module
	make MODULEFOLDER=apps/examples/simple-example format-module
	make MODULEFOLDER=apps/examples/client-example format-module
	make MODULEFOLDER=apps/examples/dataframes-example format-module
	make MODULEFOLDER=plugins/auth/basic-auth format-module
	make MODULEFOLDER=plugins/clients/apps-client format-module
	make MODULEFOLDER=plugins/data/dataframes format-module
	make MODULEFOLDER=plugins/ops/apps-visualizer format-module
	make MODULEFOLDER=plugins/ops/config-manager format-module
	make MODULEFOLDER=plugins/ops/log-streamer format-module
	make MODULEFOLDER=plugins/storage/fs format-module
	make MODULEFOLDER=plugins/storage/redis format-module
	make MODULEFOLDER=plugins/streams/redis format-module

lint-engine:
	uv run --no-sync ruff format --check engine/src/ engine/test/
	uv run --no-sync ruff check engine/src/ engine/test/
	PYTHONPATH=engine/src MYPYPATH=engine/src/ uv run --no-sync mypy --namespace-packages -p hopeit
	PYTHONPATH=engine/src:engine/test MYPYPATH=engine/src:engine/test/ uv run --no-sync mypy --namespace-packages engine/test/unit/
	PYTHONPATH=engine/src:engine/test MYPYPATH=engine/src:engine/test/ uv run --no-sync mypy --namespace-packages engine/test/integration/

lint-plugin:
	uv run --no-sync ruff format --check $(PLUGINFOLDER)/src/ $(PLUGINFOLDER)/test/
	uv run --no-sync ruff check $(PLUGINFOLDER)/src/ $(PLUGINFOLDER)/test/
	PYTHONPATH=$(PLUGINFOLDER)/src MYPYPATH=$(PLUGINFOLDER)/src/ uv run --no-sync mypy --namespace-packages -p hopeit
	PYTHONPATH=$(PLUGINFOLDER)/src MYPYPATH=$(PLUGINFOLDER)/src:$(PLUGINFOLDER)/test uv run --no-sync mypy --namespace-packages $(PLUGINFOLDER)/test/

lint-plugins:
	make PLUGINFOLDER=plugins/auth/basic-auth lint-plugin
	make PLUGINFOLDER=plugins/clients/apps-client lint-plugin
	make PLUGINFOLDER=plugins/data/dataframes lint-plugin
	make PLUGINFOLDER=plugins/ops/apps-visualizer lint-plugin
	make PLUGINFOLDER=plugins/ops/config-manager lint-plugin
	make PLUGINFOLDER=plugins/ops/log-streamer lint-plugin
	make PLUGINFOLDER=plugins/storage/fs lint-plugin
	make PLUGINFOLDER=plugins/storage/redis lint-plugin
	make PLUGINFOLDER=plugins/streams/redis lint-plugin

lint-app:
	uv run --no-sync ruff format $(APPFOLDER)/src/ $(APPFOLDER)/test/ --check
	uv run --no-sync ruff check $(APPFOLDER)/src/ $(APPFOLDER)/test/
	PYTHONPATH=$(APPFOLDER)/src/ MYPYPATH=$(APPFOLDER)/src/ uv run --no-sync mypy --namespace-packages $(APPFOLDER)/src/
	PYTHONPATH=$(APPFOLDER)/src/ MYPYPATH=$(APPFOLDER)/src/ uv run --no-sync mypy --namespace-packages $(APPFOLDER)/test/

lint-apps:
	make APPFOLDER=apps/examples/simple-example lint-app
	make APPFOLDER=apps/examples/client-example lint-app
	make APPFOLDER=apps/examples/dataframes-example lint-app

lint: lint-engine lint-plugins lint-apps

test-engine:
	PYTHONPATH=engine/src:engine/test uv run --no-sync pytest -v --cov-fail-under=90 --cov-report=term --cov=engine/src/ engine/test/unit/ engine/test/integration/

test-plugin:
	PYTHONPATH=$(PLUGINFOLDER)/src uv run --no-sync pytest -v --cov-fail-under=80 --cov-report=term --cov=$(PLUGINFOLDER)/src/ $(PLUGINFOLDER)/test/

test-plugins:
	make PLUGINFOLDER=plugins/auth/basic-auth test-plugin
	make PLUGINFOLDER=plugins/clients/apps-client test-plugin
	make PLUGINFOLDER=plugins/data/dataframes test-plugin
	make PLUGINFOLDER=plugins/ops/apps-visualizer test-plugin
	make PLUGINFOLDER=plugins/ops/config-manager test-plugin
	make PLUGINFOLDER=plugins/storage/fs test-plugin
	make PLUGINFOLDER=plugins/storage/redis test-plugin
	make PLUGINFOLDER=plugins/streams/redis test-plugin
	make PLUGINFOLDER=plugins/ops/log-streamer test-plugin

test-app:
	PYTHONPATH=$(APPFOLDER)/src:$(APPFOLDER)/test uv run --no-sync pytest -v --cov-fail-under=90 --cov-report=term --cov=$(APPFOLDER)/src/ $(APPFOLDER)/test/

test-apps:
	make APPFOLDER=apps/examples/simple-example test-app
	make APPFOLDER=apps/examples/client-example test-app

test: test-engine test-plugins test-apps

dist-engine: clean-dist-engine
	uv --project=engine build

dist-plugin: clean-dist-plugin
	uv --project=$(PLUGINFOLDER) build

clean-dist-engine:
	rm -rf engine/dist

clean-dist-plugin:
	rm -rf $(PLUGINFOLDER)/dist

schemas:
	uv run --no-sync sh -c 'cd engine/config/schemas && python update_config_schemas.py'

bump-version: export HOPEIT_BUMP_VERSION := $(VERSION)
bump-version:
	@changes=$$(git status --porcelain --untracked-files=normal) && \
		if [ -n "$$changes" ]; then echo "Commit or stash local changes before bumping the version." >&2; exit 1; fi
	uv run --no-sync python engine/scripts/bump_version.py "$$HOPEIT_BUMP_VERSION"
	$(MAKE) update-examples-api schemas

publish-engine-pypi:
	uv publish -u=__token__ -p=$(PYPI_API_TOKEN) engine/dist/*

publish-plugin-pypi:
	uv publish -u=__token__ -p=$(PYPI_API_TOKEN) $(PLUGINFOLDER)/dist/*

publish-engine-pypi-test:
	uv publish -u=__token__ -p=$(TEST_PYPI_API_TOKEN) --publish-url=https://test.pypi.org/legacy/  engine/dist/*

publish-plugin-pypi-test:
	uv publish -u=__token__ -p=$(TEST_PYPI_API_TOKEN) --publish-url=https://test.pypi.org/legacy/  $(PLUGINFOLDER)/dist/*

update-examples-api:
	uv run --no-sync bash apps/examples/simple-example/api/create_openapi_file.sh
	uv run --no-sync bash apps/examples/client-example/api/create_openapi_file.sh
	uv run --no-sync bash apps/examples/dataframes-example/api/create_openapi_file.sh
	uv run --no-sync bash plugins/ops/apps-visualizer/api/create_openapi_file.sh

REDIS_STREAMS_CONFIG := plugins/streams/redis/config/plugin-config.json
run-simple-example run-apps-visualizer run-log-streamer: export REDIS_USERNAME ?=
run-simple-example run-apps-visualizer run-log-streamer: export REDIS_PASSWORD ?=

run-simple-example:
	uv run --no-sync hopeit_server run \
		--port=$(PORT) \
		--start-streams \
		--config-files=engine/config/dev-local.json,$(REDIS_STREAMS_CONFIG),plugins/auth/basic-auth/config/plugin-config.json,plugins/ops/config-manager/config/plugin-config.json,apps/examples/simple-example/config/app-config.json \
		--api-file=apps/examples/simple-example/api/openapi.json \

run-client-example:
	HOPEIT_SIMPLE_EXAMPLE_HOSTS=$(HOSTS) uv run --no-sync hopeit_server run \
		--port=$(PORT) \
		--config-files=engine/config/dev-local.json,plugins/ops/config-manager/config/plugin-config.json,apps/examples/client-example/config/app-config.json \
		--api-file=apps/examples/client-example/api/openapi.json

run-apps-visualizer:
	HOPEIT_APPS_VISUALIZER_HOSTS=$(HOSTS) uv run --no-sync hopeit_server run \
		--port=$(PORT) \
		--start-streams \
		--config-files=engine/config/dev-local.json,$(REDIS_STREAMS_CONFIG),plugins/ops/config-manager/config/plugin-config.json,plugins/ops/apps-visualizer/config/plugin-config.json \
		--api-file=plugins/ops/apps-visualizer/api/openapi.json

run-log-streamer:
	uv run --no-sync hopeit_server run \
		--port=$(PORT) \
		--start-streams \
		--config-files=engine/config/dev-local.json,$(REDIS_STREAMS_CONFIG),plugins/ops/config-manager/config/plugin-config.json,plugins/ops/log-streamer/config/plugin-config.json

start-redis:
	cd docker && \
	docker compose up -d redis && \
	cd ..

stop-redis:
	cd docker && \
	docker compose stop redis && \
	cd ..
