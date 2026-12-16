# Working on hopeit.engine

These instructions apply throughout the repository. Before editing a directory,
read any additional `AGENTS.md` files along its path and follow their more specific
guidance. Keep instructions, comments, and documentation in English.

## Start here

Hopeit apps pair configuration with importable Python handlers. In the
[first app tutorial](docs/source/tutorials/01-first-app.rst),
[config.json](apps/tutorials/01-first-app/config.json) registers `sample-endpoint`
as a GET event. Hopeit loads
[my_app/sample_endpoint.py](apps/tutorials/01-first-app/my_app/sample_endpoint.py)
and reads `__steps__` for the functions to run. The tutorial shows how to start
the server and call the endpoint.

- [OpenAPI tutorial](docs/source/tutorials/02-open-api.rst) shows how
  [`__api__`](apps/tutorials/02-open-api/my_app/sample_endpoint.py) declares
  request arguments and responses.
- [Streams tutorial](docs/source/tutorials/05-streams.rst) shows how to run an
  HTTP producer and its background consumer.
- Browse [the example apps](apps/examples/) for HTTP endpoints, setup and
  service events, stream consumers, calls between apps, and dataframe workflows.
- [Install the package](docs/source/quickstart/install.rst) or
  [run the bundled example from a checkout](docs/source/quickstart/dev.rst).

## Repository and development

| Location | Purpose |
| --- | --- |
| `engine/src/hopeit/` | Engine, app APIs, dataobjects, CLI, and testing utilities |
| `engine/test/unit/`, `engine/test/integration/` | Engine tests |
| `plugins/` | Hopeit apps providing endpoints or streams, and packages used as Python dependencies |
| `apps/examples/`, `apps/tutorials/` | Working examples and tutorial apps |
| `docs/source/`, `docs/rfcs/` | Documentation and design proposals |

Run commands from the repository root. Use `make dev` to set up a checkout and
`uv run --no-sync` in the prepared environment. Use the latest stable Python
release supported by hopeit.engine for new projects and development. The
Makefile defaults to Python 3.14. Keep changes compatible with the Python
versions declared in the project and CI.

Reuse existing functionality, check RFCs against the implementation, and keep
unrelated working-tree changes out of commits.

### Validation and review

Use the Makefile targets for the affected component:

| Scope | Commands |
| --- | --- |
| Engine | `make lint-engine`, `make test-engine` |
| One plugin | `make PLUGINFOLDER=plugins/data/dataframes lint-plugin`, `make PLUGINFOLDER=plugins/data/dataframes test-plugin` |
| One example app | `make APPFOLDER=apps/examples/simple-example lint-app`, `make APPFOLDER=apps/examples/simple-example test-app` |
| Repository-wide changes | `make lint`, `make test` |

- For focused tests, use `uv run --no-sync pytest` with the component's Makefile
  `PYTHONPATH`. Coverage thresholds are 90% for the engine and apps, and 80% for plugins.
- Test boundary behavior with `hopeit.testing.apps` helpers. Check stream routing
  and handoffs separately since `execute_event` ignores stream writes.
- When contracts change, regenerate affected API specs with `make update-examples-api`
  for bundled examples or `make schemas` for app/server config schemas. Check
  affected imports, consumers, and generated output.
- For docs-only changes, check links, examples, and `git diff --check`.
  Report the checks performed and any limitations.
- Commit and push PR review fixes only at the user's request. After pushing, reply
  to each addressed comment with the change, commit link, and relevant validation.

## Editing Hopeit apps

- Use typed payloads and settings with bare `@dataobject` above `@dataclass`,
  both from `hopeit.dataobjects`. Use typed classes for structured fields.
- Update event configuration and the Python handler together. Keep `__steps__`
  and step annotations compatible, and check the HTTP contract or stream route
  when either changes.
- Let the engine copy mutable payloads between ordinary steps. Keep logging in
  events and pass helpers the data or settings they need.

See [app development](docs/source/tutorials/app-development.rst) for
serialization, event hooks, and logging examples, and
[stream routing and SHUFFLE](docs/source/tutorials/05-streams.rst#routing-and-shuffle)
for asynchronous work. Follow existing internal conventions when editing the engine.

## Plugins

Plugins can provide endpoints, stream handlers, setup events, or Python libraries.
Read the linked guide before using or editing a plugin.

| Plugin | Guide |
| --- | --- |
| Development authentication | [basic-auth](plugins/auth/basic-auth/AGENTS.md) |
| Calls between apps | [apps-client](plugins/clients/apps-client/AGENTS.md) |
| Typed dataframes and datasets | [dataframes](plugins/data/dataframes/AGENTS.md) |
| App and event visualization | [apps-visualizer](plugins/ops/apps-visualizer/AGENTS.md) |
| Runtime and cluster configuration | [config-manager](plugins/ops/config-manager/AGENTS.md) |
| Log collection service | [log-streamer](plugins/ops/log-streamer/AGENTS.md) |
| Filesystem persistence | [fs-storage](plugins/storage/fs/AGENTS.md) |
| Redis key/value persistence | [redis-storage](plugins/storage/redis/AGENTS.md) |
| Redis stream transport | [redis-streams](plugins/streams/redis/AGENTS.md) |

### Plugin wiring examples

- **App plugin**. `simple-example` declares `hopeit.basic-auth` in
  [pyproject.toml](apps/examples/simple-example/pyproject.toml) and lists the
  plugin's name and version under `plugins` in its
  [app config](apps/examples/simple-example/config/app-config.json). The
  [`run-simple-example` target](Makefile) loads the basic-auth plugin config
  before the app config.
- **Python library**. `client-example` installs `hopeit.apps-client` as a
  [dependency](apps/examples/client-example/pyproject.toml) and configures it
  under `app_connections` in the
  [calling app's config](apps/examples/client-example/config/app-config.json).
