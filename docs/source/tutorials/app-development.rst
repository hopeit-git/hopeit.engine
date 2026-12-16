Build Hopeit apps
=================

Follow the :doc:`first app tutorial <01-first-app>` for a runnable example of
an app configuration and its event handler.

Dataobjects and serialization
-----------------------------

Use Hopeit's Pydantic-compatible dataclasses for public payloads and settings.
Use plain ``@dataobject`` above ``@dataclass`` in the usual case, and declare
typed classes for structured fields.

.. code-block:: python

   from datetime import datetime

   from hopeit.dataobjects import dataclass, dataobject, field
   from hopeit.dataobjects.payload import Payload


   @dataobject
   @dataclass
   class JobOptions:
       retries: int = field(default=0, ge=0)


   @dataobject
   @dataclass
   class Job:
       job_id: str
       created_dt: datetime
       options: JobOptions = field(default_factory=JobOptions)


   job = Job(
       job_id="example-job",
       created_dt=datetime.fromisoformat("2026-01-01T00:00:00+00:00"),
   )
   restored: Job = Payload.from_json(Payload.to_json(job), Job)

Import ``field`` and ``fields`` from ``hopeit.dataobjects``. Use
``field(default_factory=...)`` for mutable defaults and nested settings.
``fields(Job)`` returns a mapping of field names to Pydantic ``FieldInfo``
objects. Use Pydantic constraints, validators, and configuration where needed.
Use the standard-library dataclass decorator for internal types that are
outside Hopeit's dataobject system.

Use ``Payload.to_json`` and ``Payload.from_json`` for JSON, or
``Payload.to_obj`` and ``Payload.from_obj`` for mappings. Pass
``mode="json"`` to ``to_obj`` when mapping values must be JSON-compatible.
Reconstruct a payload with ``Payload.from_obj`` when deriving a new object that
needs validation.

.. code-block:: python

   derived: Job = Payload.from_obj(
       {
           "job_id": "another-job",
           "created_dt": job.created_dt,
           "options": {"retries": job.options.retries},
       },
       Job,
   )

The engine copies mutable payloads before ordinary step calls. Frozen
dataclasses and dataobjects declared with ``@dataobject(unsafe=True)`` bypass
that copy. Check mutation of nested values when opting out or reusing objects
across generator yields.

Put shared HTTP and stream contracts in a model module or package that callers
can import without loading event handlers or their backend dependencies.
When public schemas need to evolve independently, prefer composing models from
typed fields or defining separate ``@dataobject`` classes. Before changing a
schema, check what existing callers and saved payloads rely on, including field
names, types, defaults, and whether fields can be null. Preserve the serialized
names and enum values that saved data still needs.

Represent external SDK settings with serializable app-owned classes and convert
them in the integration helper. Declare direct dependencies for packages you
import.

Event handlers and settings
---------------------------

Declare the ordered functions in ``__steps__`` and annotate their payload and
return types. Dispatch selects the next compatible step, so a mismatched
annotation can skip a step. Use ``EventContext`` for settings, authorization,
and tracking. Use ``SETUP`` events or ``__init_event__`` to initialize resources.

Follow the :doc:`OpenAPI tutorial <02-open-api>` to declare an HTTP contract with
``__api__ = event_api(...)``. Use ``__preprocess__`` and ``__postprocess__``
for request and response handling. A ``PostprocessHook`` can set response
status and headers.

Read app settings
-----------------

Define a named section under ``settings`` and list its key in the event's
``setting_keys`` to make it available to the handler. Use ``${ENV_VAR}``
for values that vary by deployment. For this app, set ``GREETING_PREFIX`` to
``Hello`` in the server environment before starting it.

.. code-block:: json

   {
     "app": {"name": "greeting-app", "version": "1.0"},
     "settings": {
       "greeting": {"prefix": "${GREETING_PREFIX}"}
     },
     "events": {
       "greet": {"type": "GET", "setting_keys": ["greeting"]}
     }
   }

In ``greeting_app/greet.py``, read the same key with a typed
``context.settings(...)`` call. The explicit result annotation gives mypy
the settings type.

.. code-block:: python

   from hopeit.app.context import EventContext
   from hopeit.dataobjects import dataclass, dataobject

   __steps__ = ["greet"]


   @dataobject
   @dataclass
   class GreetingSettings:
       prefix: str


   async def greet(payload: str, context: EventContext) -> str:
       settings: GreetingSettings = context.settings(
           key="greeting", datatype=GreetingSettings
       )
       return f"{settings.prefix}, {payload}!"

Event logging
-------------

Use ``app_logger()`` or ``app_extra_logger()`` from ``hopeit.app.logger``
and pass the event context to log calls.

.. code-block:: python

   from hopeit.app.context import EventContext
   from hopeit.app.logger import app_extra_logger

   logger, extra = app_extra_logger()


   async def receive_job(payload: Job, context: EventContext) -> Job:
       logger.info(context, "Received job", extra=extra(job_id=payload.job_id))
       return payload

Log the work performed and deliberately selected identifiers. Keep payloads
and detailed business results out of logs. Let helpers return diagnostics or
counts and pass them the specific settings or data they need. Pass
``EventContext`` to framework APIs that require it.
