# Working on hopeit.engine

Before editing, read and follow any additional `AGENTS.md` files along the target path.
Write instructions, comments, documentation, and review comments in plain English.
Explain unfamiliar terms and add a short example when it helps someone new to Hopeit.

## Start here

Use [`simple-example`](apps/examples/simple-example/) as the primary reference
for working app code. Its [app config](apps/examples/simple-example/config/app-config.json)
includes at least one event of every supported type, and its
[tests](apps/examples/simple-example/test/) exercise the app. The tutorials
cover basic cases.

In the [first app tutorial](docs/source/tutorials/01-first-app.rst),
[config.json](apps/tutorials/01-first-app/config.json) registers the GET event
`sample-endpoint`. Hopeit loads [my_app/sample_endpoint.py](apps/tutorials/01-first-app/my_app/sample_endpoint.py)
and runs the functions listed in `__steps__`.

- Follow the [OpenAPI tutorial](docs/source/tutorials/02-open-api.rst) to declare request and response types with `__api__`.
- Follow the [streams tutorial](docs/source/tutorials/05-streams.rst) for producers and consumers.
- Browse the [example apps](apps/examples/), [install Hopeit](docs/source/quickstart/install.rst),
  or [run the bundled example](docs/source/quickstart/dev.rst).

## Repository and development

| Location | Purpose |
| --- | --- |
| `engine/src/hopeit/` | Engine, app APIs, dataobjects, CLI, and testing utilities |
| `engine/test/unit/`, `engine/test/integration/` | Engine tests |
| `plugins/` | Hopeit app plugins and Python libraries |
| `apps/examples/`, `apps/tutorials/` | Runnable apps |
| `docs/source/` | Documentation and tutorials |

Run from the repository root. Set up with `make dev` and use `uv run --no-sync`
in the prepared environment. Use the latest stable supported Python for new
projects and development. Keep changes compatible with the versions in project
metadata and CI.

- Before proposing a feature or writing a design proposal, check the current
  code, configuration, and tests. State what you verified and whether the
  proposal matches current behavior. Ask the maintainers before proceeding
  if it differs or you cannot confirm the match.
- Keep interfaces simple. Require only the inputs the feature needs and document
  their constraints. Avoid "just in case" code. Add optional parameters,
  alternative input formats, or safeguards only for a concrete use case.
  Prefer type annotations to `typing.cast` when an annotation suffices. Follow
  the existing code structure. If a focused refactor would make the feature
  easier to add, propose it and explain why.

| Scope | Commands |
| --- | --- |
| Engine | `make lint-engine`, `make test-engine` |
| Plugin | `make PLUGINFOLDER=plugins/data/dataframes lint-plugin`, `make PLUGINFOLDER=plugins/data/dataframes test-plugin` |
| Example app | `make APPFOLDER=apps/examples/simple-example lint-app`, `make APPFOLDER=apps/examples/simple-example test-app` |
| Repository | `make lint`, `make test` |

- For focused tests, use `uv run --no-sync pytest` with the component's Makefile `PYTHONPATH`.
- Test boundary behavior with `hopeit.testing.apps`. Check stream handoffs
  separately because `execute_event` skips stream writes.
- Regenerate bundled OpenAPI specs with `make update-examples-api` and app or
  server config schemas with `make schemas` when the respective contracts change.
  Check affected imports, consumers, and generated output.
- For docs-only changes, check links, examples, and `git diff --check`.
  Report validation and any limitations.
- Use fictional names and synthetic data in examples and tests. Keep secrets,
  credentials, private endpoints, and customer data out of commits and PRs.
- Preserve unrelated changes. Commit, push, and post PR replies only as
  authorized. Include the relevant change, commit link, and validation in replies.

### Version bumps

While Hopeit is on `0.x`, use a minor bump for PRs that add functionality.
A minor release can include breaking changes. Fixes without new functionality
usually take a patch bump. From a clean Git checkout, use
`make bump-version VERSION=<version>` to keep the projects in sync and
regenerate OpenAPI specs and config schemas. Add an entry for each new version
in [release-notes.rst](docs/source/release-notes.rst).
See [the version bump workflow](engine/README.md#version-bumps-and-release-notes).

## Editing Hopeit apps

- Use bare `@dataobject` above `@dataclass`, both from `hopeit.dataobjects`.
  Use typed classes for payloads, settings, and structured fields.
  Use the engine's default payload copying between steps. Avoid `deepcopy`
  and redundant checks.
- Update event config and handlers together. Keep `__steps__` and step types
  compatible, and check the affected HTTP contract or stream route.
  Avoid `from __future__ import annotations` in event modules because the engine
  uses step annotations as runtime types.
- Log only in app event code. Use `app_logger()` or `app_extra_logger()` from
  `hopeit.app.logger` and pass the `EventContext` to log calls. Keep internal
  helpers and reusable functions free of logging. Pass them only the data or
  settings they need.

See [app development](docs/source/tutorials/app-development.rst) and
[stream routing and SHUFFLE](docs/source/tutorials/05-streams.rst#routing-and-shuffle)
for details. In engine code, use `hopeit.server.logger` and follow existing
internal conventions.

## Plugins

Read the scoped guide before using or editing a plugin.

- Auth, clients, and data — [basic-auth](plugins/auth/basic-auth/AGENTS.md), [apps-client](plugins/clients/apps-client/AGENTS.md), [dataframes](plugins/data/dataframes/AGENTS.md)
- Operations — [apps-visualizer](plugins/ops/apps-visualizer/AGENTS.md), [config-manager](plugins/ops/config-manager/AGENTS.md), [log-streamer](plugins/ops/log-streamer/AGENTS.md)
- Storage and streams — [fs-storage](plugins/storage/fs/AGENTS.md), [redis-storage](plugins/storage/redis/AGENTS.md), [redis-streams](plugins/streams/redis/AGENTS.md)

To attach a plugin to an app, install the dependency, list the name and version
under `plugins`, and load the plugin config before the app's.
See [basic-auth wiring](plugins/auth/basic-auth/README.md#wire-basic-auth-into-an-app).
For a Python library, declare the dependency and configure it where the app
uses it. See [apps-client and `app_connections`](plugins/clients/apps-client/README.md#configure-app-connections).
