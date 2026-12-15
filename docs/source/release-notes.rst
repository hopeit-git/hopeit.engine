Release Notes
=============

Version 0.31.1
______________

- Plugins:

  - dataframes:

    - With schema validation enabled, ``DataBlocks.scan()`` and
      ``DataBlocks.query()`` now apply declared defaults to columns missing
      from older Parquet files and preserve explicit nulls in stored columns.
      `Issue #232 <https://github.com/hopeit-git/hopeit.engine/issues/232>`_

Version 0.31.0
______________

- Engine:

  - Added Python 3.15 support for the engine, plugins, and example apps.

  - Generated and checked-in OpenAPI specifications now use version 3.0.4,
    retaining the OpenAPI 3.0 schema format.
  - Documented request media types without a body parser are explicitly rejected
    with HTTP 400 instead of reaching handlers without a parsed body.

  - Replaced ``aiohttp-swagger3`` with ``openapi-core`` for OpenAPI 3.0
    parameter and security validation. Payload schemas continue to be validated
    by Pydantic, and multipart uploads remain available to streaming preprocess
    hooks. RapiDoc is served locally as a single JavaScript file, with no
    external fonts or frontend build dependencies. It retains the
    configured documentation path and ``swagger.json`` URL. Documentation paths
    work with and without a trailing slash.
  - OpenAPI specifications are validated at startup. Invalid requests still
    return HTTP 400; validation error descriptions now come from ``openapi-core``.
  - Request validation uses the route selected by aiohttp, independently of
    documented ``servers`` URLs, ports or reverse proxy prefixes. Required
    parameters remain required even with schema defaults. Empty query strings
    remain valid when their schema allows them, and boolean parameters retain
    the case-sensitive ``true``/``false`` representation. These compatibility
    settings do not alter the published OpenAPI specification.
  - Multipart data fields declared in OpenAPI are parsed as data even when a
    browser supplies a filename. Binary attachments, including JSON files,
    continue to be streamed as files.

- Plugins:

  - redis-streams:

    - Redis Stream connections now expose Redis client socket settings through
      ``redis_pool``. ``socket_timeout`` defaults to 30 seconds, giving large batches
      and slower Redis responses more time to complete while still failing stuck
      socket operations. ``socket_connect_timeout`` and ``health_check_interval`` are
      also configurable.

Version 0.30.0
______________

- Engine:

  - ``hopeit_job`` now executes standalone SETUP events in configuration-file order,
    before starting dependent applications.

- Plugins:

  - redis-streams:

    - Redis Stream connections now use configurable blocking connection pools.
      Authentication, maximum connections, pool timeout, and Redis protocol version
      are configured by the plugin's ``redis_auth`` and ``redis_pool`` settings.

**BREAKING CHANGES:**

- Plugins:

  - redis-streams:

    - Redis Streams must now be initialized by its ``setup_redis_pool`` SETUP event.
      Every server or job command that uses Redis Streams must include the Redis Streams
      ``plugin-config.json`` after the server config and before any dependent application
      configs::

        --config-files=server-config.json,plugins/streams/redis/config/plugin-config.json,app-config.json

    - ``username`` and ``password`` were removed from the engine ``streams`` configuration.
      They must now be provided through the plugin's ``redis_auth`` settings. The supplied
      plugin config reads them from ``REDIS_USERNAME`` and ``REDIS_PASSWORD``; both variables
      must be defined, using empty values when Redis authentication is disabled.

Version 0.29.0
______________

- Engine:

  - New `hopeit_job` runner to execute a single event without starting the web server,
    including payload parsing based on event input type and file/stdin payload support.

  - Supported events: GET, POST, and STREAM.

  - Behavior:

    - SETUP events run before the requested event.
    - Streams:

      - Default: as a single-event job runner, `hopeit_job` does not auto-start stream consumers.
      - SHUFFLE strategy (all event types): events are yielded to the target stream, and the job
        ends at the SHUFFLE boundary; downstream stages are not consumed because the job does
        not start stream consumers (use an external consumer strategy if needed).
      - GET/POST without SHUFFLE: write_stream is produced normally.
      - STREAM jobs: if a payload is provided, stream consumption is skipped.

  - Usage examples:

    - `--payload`, `--track`, and `--query-args` accept either an inline JSON string/object or `@file`/`@-` (stdin).

    - Run a POST/GET event with an inline JSON payload:
      `hopeit_job --config-files=server.json,app.json --event-name=my.event --payload='{"value": 1}'`

    - Run with payload from file or stdin:
      `hopeit_job --config-files=server.json,app.json --event-name=my.event --payload=@payload.json`
      `cat payload.json | hopeit_job --config-files=server.json,app.json --event-name=my.event --payload=@-`

    - Provide custom track ids:
      `hopeit_job --config-files=server.json,app.json --event-name=my.event --track='{"caller":"cli","session_id":"abc123"}'`
      `hopeit_job --config-files=server.json,app.json --event-name=my.event --track=@track.json`      

    - Provide query args:
      `hopeit_job --config-files=server.json,app.json --event-name=my.event --query-args='{"filter":"on","limit":5}'`

    - Consume a STREAM event until empty or just one:
      `hopeit_job --config-files=server.json,app.json --event-name=streams.my_event --start-streams`
      `hopeit_job --config-files=server.json,app.json --event-name=streams.my_event --start-streams --max-events=1`


- Examples:

  - Added launch configuration entries that run `simple.example` events as a use case
    using `hopeit_job`.

Version 0.28.1
______________

- Engine:

  - Packaging: use SPDX license identifier in `pyproject.toml` to avoid setuptools deprecation warnings.

Version 0.28.0
______________

- Engine:

  - Python 3.14 compatibility (CI matrix and package classifiers).

  - Fix: handle missing event loop in Gunicorn aiohttp workers.

Version 0.27.0
______________

- Plugins:

  - dataframes:

    - Using `polars` as dataframes backend (`pandas` is no longer natively supported).

    - DataBlocks: Added support for scan/query batches using polars `LazyFrame`

    - BREAKING CHANGE: `DataFrames.df` `from_df` and `DataBlocks` all now expect and returns `polars.DataFrame`.
     Use `DataFrames.to_pandas(...)` and `DataFrames.from_pandas(...)` `DataBlocks.to_pandas(...)` and
     `DataBlocks.from_pandas(...)` for backwards compatibility.
     
    - BREAKING CHANGE: `DataFrames.from_array` is no longer supported. Use 
    `DataFrames.from_df(polars.from_numpy(array, schema=DataFrames.schema(MyDataType)))` instead.


Version 0.26.5
______________

- Plugins:

  - dataframes: add `schema_validation` parameter to `DataBlocks.load` and `DataBlocks.load_batch`
    to allow disable schema enforcing for performance reasons when schema evolution is not needed.
  

Version 0.26.4
______________

- Plugins:

  - dataframes: fixed `pandas` as optional dependency
    Use `pip install hopeit.dataframes` for only `@dataframe` annotation support
    Use `pip install hopeit.dataframes[pandas]` for full runtime installation.
    
    
Version 0.26.3
______________

- Engine:

  - `console_only` option in server `LoggingConfig`
  
  - removed `stringcase` dependency

- Plugins:

  - apps-client: reduce info logging

  - dataframes: made `pandas` optional extra deps. -- BROKEN -- Fixed in 0.26.4
    Use `pip install hopeit.dataframes` for only `@dataframe` annotation support
    Use `pip install hopeit.dataframes[pandas]` for full runtime installation.


Version 0.26.2
______________

- Plugins:
  
  - dataframes: 
    
    - Avoid copying pandas dataframe on each `@dataframe` creation.
    
      - Note: `unsafe` flag in `@dataframe` decorator has no effect until further notice.
    
    - Inline type coercion decreases memory usage on Dataset and Datablock load.


Version 0.26.1
______________

- Plugins:
  
  - fs-storage: enforced utf-8 encoding for json file creating and reading


Version 0.26.0
______________

- Migrated build system to `uv`

- Plugins:
  
  - Dataframes:
    - Support configurable compression settings for parquet storage (pyarrow)
    - Support multiple database instances for dataframes storage
    - Support hierarchical configuration of database/group/collection for dataframes storage
    - Support load Datablocks in batches from dataframes storage


Version 0.25.4
______________

- Engine:
    
    - Removed `typing_inspect` dependency in favor of `typing` built-in module


- Plugins:

  - DataFrames:
    - Experimental: `DataBlocks` API, to allow manipulating and saving multiple datasets at once


Version 0.25.3
______________

- Engine:

  - Web:
    - Allow to specify `cors_routes_prefix` to allow `cors_origin` to be applied
    to custom routes names


Version 0.25.2
______________

- Plugins:

  - DataFrames:
    - Support for `bool` fields
    - `Dataframes.to_dataobjects`: option to convert null values (`nan`, `NaT`, etc) to None


Version 0.25.1
______________
- Engine

  - API: Support for `type | None` syntax, as well as `Optional[type]` annotation for optional required query args

- Plugins:

  - DataFrames, feature to allow schema evolution:
      - Allowing optional and default values in `@dataframe` objects
      - Saving `json` schema for serialized Datasets
      - Handling load errors with `DatasetLoadException`
      - Allowing load dataset with deprecated fields (removed fields)
      - Allowing load dataset with new fields in schema using a default value


Version 0.25.0
______________

- Engine:

  - This release adopts `pydantic` as a the library for dataclasses and schema validation

  - StreamManager: add support for `username` and `password` in `StreamsConfig`
  
  - Fix: support for empty values in environment variables used in config files
  
  BREAKING CHANGES
  ================
  - Dropped support for `Python 3.8`

  - Python `dataclasses.dataclass` is no longer supported in `@dataobjects` annotated classes.
  Pydantic `@dataclasses` (and in the future BaseModel should be used). 
  
  - The recommended way is to import from dataobjects module:
    ```
    from hopeit.dataobjects import dataclass, dataobject, field
    ```
    where dataclass and field are aliases of `pydantic.dataclasses.dataclass` and `pydantic.Field`
  
  - In most of the cases replacing the import clause in applications should suffice,
  but could be features of dataclasses (like i.e. `metadata`) that should be replaced by its
  equivalent in `pydantic`.

  - API validation: now payload validation is not done in `api` module and is deferred and done by `pydantic` when the 
  payload is being parsed. Response in case of validation error will return `BadRequest` (400) but with
  different error message than in previous versions.

- Plugins:

  - Dataframes

    - Made it compatible with pydantic dataclasses
    - Removed `@dataframeobject` annotation in favor of Dataset[T] generic type
    - Introduced `.DataObject` companion type for `@dataframe` conversion to `DataObject`
    - Fixed type coercion for string fields
    - Datetime fields are converted to UTC when dataframe object is initialized
  
  - redis-streams: update `StreamsConfig` usage to support new `username` and `password` fields

  - redis-storage: add support for `username` and `password` in the `connect` method

- Development (internal)

  - Simplified and accelerated linting using `ruff`. Dropping `pylint` and `flake`
  - Reformatted code files
  - Moved linting and test logic to `Makefile`


Version 0.24.2
______________
- Engine:

  - Support for MockFile.read() on apps testing hooks

- Plugins:

  - dataframes (beta):

    - Fix: construction from series compatible with pandas

    - Fix: clean index name on new dataframe creation


Version 0.24.1
______________
- Plugin:
  
  - dataframes (beta): fixed package imports
  
  
Version 0.24.0
______________
- Plugin:
  
  - dataframes (beta): new plugin to support workflows based on `pandas`


Version 0.23.0
______________
- Plugin:
  
  - fs-storage: add `store_file`, `get_file`, `delete_files` and `list_files` methods


Version 0.22.0
______________
- Engine:
  
  - SETUP: new EventType, runs before initializing endpoints, streams, and services


Version 0.21.3
______________
- Plugin:
  
  - fs-storage: Resolved compatibility issues with long file names on Windows


Version 0.21.2
______________
- Engine:

- Fix: Remove `uvloop` library requirement


Version 0.21.1
______________
- Engine:

- Fix: Excluded the uvloop library requirement on Windows OS to enhance compatibility with that operating system


Version 0.21.0
______________
- Engine:

  - STREAMS: Added StreamCircuitBreaker to handle stream server interruptions and recovery:

    - Initial State: closed (0), After 1 failure: semi-open (1), After a configurable number of failures: open (2)
      with exponential backoff.


Version 0.20.0
______________
- Engine & Plugins:

  - Added support for Python 3.12
  - Updated minor dependencies version


Version 0.19.2
______________
- Plugins:

  - apps-client: support `UNSECURED` authentication strategy.


Version 0.19.1
______________
- Plugins:

  - config_manager: add `client_timeout` setting to `config_manager`` to prevent the server from waiting indefinitely for a response.
  - apps-visualizer: using `config_manager` `client_timeout` setting preventing UI from blocking.


Version 0.19.0
______________
- Engine:

  - BREAKING CHANGE:
  
    - SERVICE events for continuously running processes now must use `service_running`
      helper method. This method can be used to create a loop in which the service is executed 
      allowing it to be gracefully stopped when the service or server is stopped.


Version 0.18.0
______________
- Engine:

  - `hopeit_server` command now supports the `--api-auto` parameter:
    
    - Setting: When the `--api-file` is not specified, using `--api-auto=version;title;description`
      enables the OpenAPI feature in hopeit.engine.
      To define the API General Info, use `--api-auto=0.17;Simple Example;Simple Example OpenAPI specs`.
      The default value is `None`.
    
- Test build for Python 3.11 has been added.


Version 0.17.1
______________
- Engine:

  - `hopeit_server` command have new `--workers-timeout` param: 

    - Setting `--workers-timeout=N`` a worker not responding for more than N seconds will be killed and restarted. 
      Setting N to 0 disables the timeout completely. 
      Note that this is only the gunicorn worker timeout and does not affect endpoints and stream timeouts. 
      Recommended value of N is above the maximum endpoint or stream timeouts in the application. 
      Default value is 0.


Version 0.17.0
______________
- Engine:

  Significant performance improvements by executing `hopeit_server` using `gunicorn` in a multicore environment.
  
  - `hopeit_server` command have new `--workers` and `--worker-class` params: 

    - Setting `--workers=2` allows to start `hopeit.engine` with 2 engine workers to respond 
      requests from the same port. This feature was implemented with `gunicorn`.
      Default value is `--workers=1`. Max number of workers is \(cpu_count * 2\) + 1.
    - To set `--worker-class` there are two possible options: `GunicornWebWorker`, `GunicornUVLoopWebWorker`.      
      Refer to `aiohttp <https://docs.aiohttp.org/en/stable/deployment.html#start-gunicorn>`_
      docs for more details.
      Default value is `--worker-class=GunicornWebWorker`


Version 0.16.8
______________
- Update dependencies
- Fix api handling on newer version of `aiohttp_swagger3`


Version 0.16.7
______________
- Update dependencies
- Fix config load on newer version of `dataclasses_jsonschema`


Version 0.16.6
______________
- Plugins:
  - redis-streams: switch from aioredis 2.0.0 to redis 4.4.0 library.
  - redis-storage: switch from aioredis 2.0.0 to redis 4.4.0 library.


Version 0.16.5
______________
Plugin: 
  - fs-storage: include `hopeit.fs_storage.events` module in release package


Version 0.16.4
______________
Plugin: 
  - apps-client: `app_call` and `app_call_list` add the optional `responses` parameter, this allows to handle
  different datatypes per response status code. Also the `UnhandledResponse` exception is added, when an unexpected
  response is received it raises an `UnhandledResponse` enriched with information such as the `status` code and
  `response` content of the request.
  

Version 0.16.3
______________
Engine:
- Fix: Calling the `hopeit_server` command line without `--enabled-groups` parameter or with an empty one prevents to
start the server. Now `--enabled-groups` is an optional parameter.


Version 0.16.2
______________
Plugins:
- redis-storage: add `delete` and `list_objects` methods, extend `store` method to support extra aioredis kwargs
- fs-storage: add `delete` method


Version 0.16.1
______________
Engine:
- Updated PyJWT version to fix potential vulnerability: https://github.com/hopeit-git/hopeit.engine/security/dependabot/1
Plugins:
- basic-auth [non production plugin]: Updated PyJWT version


Version 0.16.0
______________
Engine:
- Support for event `group` attribute and start selected groupson engine
- `hopeit_server` command line support `enabled_groups` parameter


Version 0.15.1
______________
- Add `payload_raw` property to PreprocessHook object
- Change: event input type is defined by __preprocess__ payload type when is present


Version 0.15.0
______________
-Plugins:
  - fs_storage: event implementation to support persisting directly from a stream into disk by adding event to configuration:
  using ```"impl": "hopeit.fs_storage.events.stream_batch_storage"``` in event configuration.

-Engine:
  - Support for custom implementation for events, enable to reuse code provided in external libraries or plugins as events
  in an app, like `hopeit.fs_storage.events.stream_batch_storage` to persist data from streams to disks directly.
  - Support for generic `DataObject` as a type for step payload. Enable creating generic events that can be reused
  among apps.
  - Extended EventDescriptor configuration, to provide a list of dataobject types that can be handled by generic events
  using `DataObject` payload.


Version 0.14.2
______________
- Fix: removed global security section from generate openapi file to allow per event configuration to take precedence

Plugin: apps-visualizer
  - Fix: pinned `cytoscape` version to latest stable


Version 0.14.1
______________
- Reworked web server startup:
  - Fixed automatic stream and services start on server initialization
  - Removed using of `loop.run_until_complete` in favour of aiohttp `on_startup` hooks


Version 0.14.0
______________
- Support for web.StreamResponse
- Added read() method to PreprocessFileHook to be used by libraries reading the file in chunks. 
(Support is limited to read binary mode).


Version 0.13.0
______________
- Updated aiohttp version
- Removed aiojobs to spawn stream tasks. Replaced with asyncio.create_task
- Update web integration tests for compatibility with latest pytest_aiohttp
- Fix: Handle CancelledError on stream timeout
- Added test build for Python 3.10


Version 0.12.1
______________
- Fix: add context processing to EventLoggerWrapper debug method


Version 0.12.0
______________
- Fix: fixed test and jsonschemas for dataclasses_jsonschema>=2.15 compatibility

- BREAKING CHANGES:
  - @dataobject annotated classes set to `validate=False` will now fail to parse invalid datatypes anyway.
  `validate=False` is only intended to improve performance in safe scenarios (i.e. dataobjets used internally in tested code)


Version 0.11.2
______________
- Fix: apps-client plugin, fixed issue where app_connections are not found when event is split with `SHUFFLE`


Version 0.11.1
______________
- Support for multiple steps with `Spawn` return values in a single step without needing to split using `SHUFFLE` steps.
Behaviour is equivalent to use nested python `AsyncGenerator` calls, but keeping the advantages of a more functional approach:
`__steps__` can be specified in sequence and functions implementing them do not need to reference each other.
- Limiting the number of steps to be executed in an event call to 1000 to prevent infinite loops. This limit is only
about the number of steps per event/item processed. The number of items generated by a `Spawn` function is not limited.


Version 0.11.0
______________
- Support for `settings` section in config:
  - Each event settings (basic event setup, `logging`, `streams` settings) must be defined in a settings key with
  the same name as event.
  - Stream settings (like max_len, batch_size) must be configured in a settings section with the stream name as a key.
  - EventContext has settings available on event execution time under `context.settings`.
  - Custom settings can be added to each event settings section and parsed using a dataobject using
  i.e. `context.settings(datatype=MySettings)`.
  - Extra settings sections can be linked to each event context using `"setting_keys": ["section"]` in event config.
  This section will be available to be parsed using `context.settings(key="section", datatype=MySettings)`

- Plugins:
  - log_streamer: Moved configuration to `settings` section
  - config_manager: Moved configuration to `settings` section
  - apps_visualizer: Moved configuration to `settings` section

- Fixes:
  - Explicitly specifying utf-8 encoding when saving and reading files
  - log_streamer: fixed LogFileReader missing `super()` call on initialization

- Potential breaking changes:
  - When using custom config files for plugins where settings where part of `env` section, you need
  to update those files to use `settings` section instead, as defined in provided plugin config files.


Version 0.10.2
______________
- engine: updates for PyJWT 2.1.0 compatiblility.


Version 0.10.1
______________
- Plugins:
  - redis-streams: updates for aioredis 2.0.0 compatiblility.
  - redis-storage: updates for aioredis 2.0.0 compatiblility.


Version 0.10.0
______________
- Plugins:
  - This release adds general support in several plugins to properly handle events that are plugged into app endpoints.

  - Apps Client:
    - Support for two authentication strategies: FORWARD_CONTEXT to propagate basic auth from client to server, and
  CLIENT_APP_PUBLIC_KEY to create Bearer token to be validated by server.
    - Added support to configure and call plugin events that are plugged into app endpoints (plug_mode=ON_APP)

  - Config Manager:
    - Returns effective_events section prefixing event names with app_key and plugin_key

  - Apps Visualizer:
    - Handles edges between client apps calling ON_APP plugged events
    - Live stats considers IGNORED events as a warning status
    - Fixed Open API warning for multiple schemas with same name

  - Log Streamer:
    - Support to capture IGNORED (Unathorized) event calls

- Engine:
  - Added tracking in EventContext for app_key and plugin_key, allowing logging those details as extra fields. 


Version 0.9.4
_____________
- Fix: `apps-visualizer` plugin load effective_events from `config-manager` to avoid the need to install monitored apps in the same running environment as `apps-visualizer`
- `config-manager` plugins, exposes effective_events (events with intermediate streams) as part of runtime app info.


Version 0.9.3
_____________
- Fix: pinned `aiohttp_swagger3` version to prevent failure on unsecured endpoints


Version 0.9.2
_____________
- Fix: added missing packages to `apps_visualizer` plugin dist


Version 0.9.1
_____________
- Run single QA pipeline before publishing to PyPi


Version 0.9.0
_____________
- Engine support to configure `AppConnections` and `EventConnections` to express App/Event dependencies.
- Engine support for multiple client implementations via plugins
- App config support for `settings` section in order to enable plugins to use custom schemas to parse configuration values.

- Plugins:
  - Apps Client (new plugin): `hopeit.apps_client` allows invocation of other running apps via http GET or POST requests.
  Enables in a single function call `app_call` to invoke remote app events. See `apps/examples/client-example` for usage scenarios.
  - Apps Visualizer plugin: support for showing connections between connected apps.
  - Basic Auth: tokens are generated using `app_key` from `context`. This means that in order for a token to be accepted
  by a given app, it must be called from the same app. `basic_auth` demo plugin enforces this by making `login` and `refresh`
  endpoints of type `EMBEDDED`, what makes `app_key` from app containing the plugin, to be used when creating the token
  (and not the plugin `app_key`)

- BUG FIXES:
  - Engine: fixed a bug preventing `{...}` expressions in config files pointing to dictionaries to be properly replaced by its value.
  - Security: fixed a bug where sometimes authentication is allowed erroneously when multiple auth methods are configured for a single event.

- BREAKING CHANGES:
  - Engine `auth` module now creates and stores one pair of private/public keys per each running app. Keys are stored
to `.secrets/.private` and `.secrets/public` using `app_key` as a prefix for the file name.
    - All auth tokens from now are validated using the public key of the app creating the token, extracting `app` field from the payload.
    - `new_token` method requires an app_key as a parameter.
    - In order to validate tokens, payload must contain the generating `app_key` in the token payload `app` field.
    - To perform app-to-app authentication, in order to allow an App to be called using `hopeit.apps_client`, the public key of
    the caller app must be accessible in the `.secrets/public` folder of the called application.
    - In production environments, this keys must be mounted/accessible before server starts. It is also recommended to disable automatic
    key generation in server config file.


Version 0.8.3
_____________

- BREAKING CHANGES:
  - class `Json` from `hopeit.dataobjects.jsonify` renamed to `Payload` and moved to `hopeit.dataobjects.payload` for more intuitive usage of @dataobject decorated object. `Json` will be deprecated in a future version.


Version 0.8.2
_____________
- Fix: some management routes to start/stop streams were not working: normalized $ sign to / in route names.


Version 0.8.1
_____________
- `hopeit.dataobjects.jsonify` module: added utility functions to convert dictionaries and list to dataobjects and back


Version 0.8.0
_____________
- Config Manager Plugin: added support to access current process configuration with special hostname "in-process"
- Apps Visualizer plugin:
  - Now can (and should) run separately from the apps/servers that is monitoring
  - Supports connection to remote hosts running config-manager plugin
  - Added list of hosts and status (ALIVE if reachable, ERROR if not)
  - Filter config and live activity by host/group of hosts by name
  - Automatic refresh servers/hosts status
  - Automatic refresh list of active apps
  - Automatic refresh graph on configuration or hosts availability changes


Version 0.7.3
_____________
- Including type information in PIP packages for `hopeit.engine` and plugins.


Version 0.7.2
_____________
- Engine setup: pinned dependencies version when specified in requirements.txt, fallback to requirements.lock when not pinned in txt.
- Apps Visualizer plugin setup: added py.typed marker


Version 0.7.1
_____________
- Config Manager Plugin: Moved cluster_apps_config logic to client that can be used from other apps or plugins.


Version 0.7.0
_____________
- Config Manager Plugin: allows remote access to runtime configuration for `hopeit.engine` servers and clusters


Version 0.6.0
_____________
- Apps Visualizer plugin: supports now live apps activity visualization when used in combination with `log-streamer`
- Apps Visualizer plugin: improved visualization rendering, filters and options.


Version 0.5.0
_____________
- New plugin: `log-streamer` read logs generated by hopeit.engine apps and publish entries to a stream enabling downstream usage like monitoring, dumping log data and analytics.


Version 0.4.3
_____________
- FIX: Missing template on app-visualizer wheel


Version 0.4.2
_____________
- FIX: `date` and `datetime` types are handled according to OpenAPI specs in query string parameters. This is not a breaking change but consider checking that for existing date/datetime query args value format will be validated at request time starting this version.


Version 0.4.1
_____________
- FIX: Missing template on app-visualizer


Version 0.4.0
_____________
- Streams: 
  - Added support for multiple `queues` in `read_stream` and `write_stream` configuration, allowing to produce and consume events in parallel from different sources. hopeit.engine automatically manages independent streams for each queue and ensures a message read from a queue is propagated downstream using the same queue.

- Web: 
  - Support for custom response `content-type` in `PostProcessHook`, i.e. to return `text/plain` or `text/html` for specific applications, instead of default `application/json`.

- Open API:
  - Fixed "Authorization required" with openapi generated entry when endpoint is marked as "Unsecured"

- Plugins: 
  - New plugin for visualizing running configuration (events & streams): `ops/apps-visualizer` plugin.

- BREAKING CHANGES:
  - When an app event is configured with a custom `route` entry to be used instead of app and event name. If it starts with a slash ('/'), route namespace prefix `/api` will be ignored. This can be used to map events to the root endpoint `/` namespace. To ensure default namespace is used, remove starting slash (`/`) from route names.


Version 0.3.0
_____________
- Moved `hopeit.toolkit.storage.redis` to `hopeit.redis-storage` plugin.
- Moved RedisStreamManager to its own plugin. 
- Moved `hopeit.toolkit.storage.fs` to `hopeit.fs-storage` plugin.
- Added test build for Python 3.9

- FIXES: 
  - Removed aiohttp dependency for hopeit.app.context module, in order to allow engine usage on applications that do not require web server module.

- BREAKING CHANGES:
  - By default `stream-manager` is not configured. To enable Redis Streams in server: 1) Install using `pip install hopeit.engine[redis-streams]`, 2) Add `stream_manager=hopeit.redis_streams.RedisStreamManager` to streams section in server config file.
  - Redis Storage toolkit (now a plugin) needs to be installed using `pip install hopeit.redis-storage`
  - Removed `hopeit.dataobjects.validation` and `hopeit.toolkit.validators` modules
  - make simple-example app to match Major. Minor version number from engine. This is only breaking changes for users of this app config file.
  - make simple-benchmark app to match Major. Minor version number from engine. This is only breaking changes for users of this app config file.
  - make basic-auth plugin to match Major. Minor version number from engine. This is only breaking changes for users of this plugin config file.
  

Version 0.2.3
_____________
- Remove unnecessary decode when parsing payload on web module 
- Split generic Stream Manager from Redis specifics, on preparation to support different stream managers
- Made `stream-manager` a configuration option (defaults to same RedisStreamManager used before)


Version 0.2.0
_____________
- MULTIPART uploads http endpoints support: post form-data with file attachments in request (with Json response)
- Support for `__preprocess__` web requests in GET, POST and MULTIPART endpoints
- Ability to define `content-type` for responses with binary files in Open API specification
- DEPRECATION: `title` parameter removed in `app.api.event_api(...)` in favor of `summary` and `description`


Version 0.1.5
_____________
- Automatic publishing to PyPi
- Open API: added summary and description parameters to Open API specification. Deprecation warning for title param.
- FIX: Improved dependency handling
- FIX: fix object listing in FileStorage toolkit


Version 0.1.0
_____________

Initial __hopeit.engine__ version support for:
- Enables development of microservices in Python (3.7+)
- Provides aiohttp web server for API endpoints.
- Open API schema validation and docs site.
- Modular and testable application design: each microservice is an app composed of independent events
- Logging of event invocations and results.
- Metrics: event durations, events starts, success, failures. Stream processing rates.
- Tracking/tracing: keep track of request ids among applications and multiple events execution.
- Event publishing and consuming to Redis Streams.
- Engine core support for functional Events with Steps
- Multiple microservices definition as Apps
- GET, POST http endpoints with JSON responses
- STREAM events to asynchroously consume and process messages
- SERVICE events for continuously running processes
- read_stream / write_stream support for Redis streams
- OpenAPI specification support for HTTP endpoints
- Dataobjects with Json Schema validation
- JSON configuration files with Json Schema validation
- Collector steps pattern support for concurrent execution of steps using asyncio
- hopeit_server command line interface
- hopeit_openapi command line interface
- Helps to create elegant and well structure code using your preferred IDE.
- Data Science / Machine Learning friendly: applications can be developed and tested using Jupyter Notebooks.
- Testing: provides utilities to test from Notebooks or Python testing frameworks.
