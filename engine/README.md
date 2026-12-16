## hopeit.engine

Docs: https://hopeitengine.readthedocs.io/en/latest/


### Engine development README

#### Set up a development checkout

Install [uv](https://docs.astral.sh/uv/getting-started/installation/) and run
the Makefile from the repository root.

```sh
make dev
```

To run the bundled example, follow the
[development quick start](https://hopeitengine.readthedocs.io/en/latest/quickstart/dev.html).

#### Install from Python Package Index

In a new app's `uv` project, add Hopeit as a dependency. See the
[installation guide](https://hopeitengine.readthedocs.io/en/latest/quickstart/install.html).

```sh
uv add hopeit.engine
```

#### Configure
- Create server configuration json file
    - See [configuration examples](./config/)
- Create apps configuration and python files
    - See [apps examples](../apps/examples/)
- Optionally you can develop plugins, similar to apps but can be shared
    - See available [plugins](../plugins/)

#### Start http server

Start an app in the prepared checkout environment. The app and plugin modules
must be importable there. `make dev` installs the bundled apps and plugins.
For a local app that you have not installed, set `PYTHONPATH` to its source
directory.

```sh
uv run --no-sync hopeit_server run --config-files=server-config.json,app-folder/config/app-config.json
```

- Additional options:
```
    --config-files: comma-separated file of config files to load, starting with server config, then plugins, then apps
    --api-file: path to openapi complaint json specification
    --host: server host address or name, default is --host=0.0.0.0
    --port: indicates to listen on another port number, default is --port=8020
    --path: indicates to listen in a unix socket path, default is disabled    
    --start-streams: indicates to automatically start events of type STREAM when starting server
    
```

For an app that depends on a plugin, load its config between the server and app
configs.

```sh
uv run --no-sync hopeit_server run \
  --config-files=server-config.json,plugin-folder/config/plugin-config.json,app-folder/config/app-config.json
```

### Tools for Engine Development

From the repository root, use `make test-engine` to run engine tests,
`make lint-engine` for type and style checks, and `make dist-engine` to build
the package. Use `make format` to format the repository.

### Version bumps and release notes

Use the target branch's engine version as the starting point. While Hopeit uses
`0.x` versions, a PR that adds functionality bumps the minor version and resets
the patch number. Minor releases can include breaking changes. A fix without
new functionality usually bumps the patch version.

Commit or stash local changes before running the bump. The command requires a
clean Git checkout. Use `git stash --include-untracked` to set aside local
files such as a generated `uv.lock`. From the repository root, run
`make bump-version VERSION=<version>` in the environment prepared by `make dev`.
Replace `<version>` with the agreed release version, including its prerelease
suffix when applicable. The command updates the engine, workspace, plugins,
and examples together, including their current-version dependency pins.

A version change also changes defaults in generated files. The command runs
`make update-examples-api` and `make schemas`. Include those generated updates
in the PR. If generation fails, fix the cause and rerun
`make update-examples-api schemas`. To restart from the last commit, stash the
incomplete bump first. The app API version uses the engine's major and minor
numbers, so review example API routes and their consumers after a minor bump.

Add a `Version <version>` section for each new version at the top of
[release-notes.rst](https://github.com/hopeit-git/hopeit.engine/blob/master/docs/source/release-notes.rst).
Summarize changes under the affected engine, plugin, or example sections and
call out any breaking changes and the steps users need to migrate.
