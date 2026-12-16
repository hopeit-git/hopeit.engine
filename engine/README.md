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
