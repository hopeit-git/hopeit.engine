Install hopeit.engine
=====================

For a new project, install ``uv`` and use the latest stable Python release
supported by hopeit.engine. See the
`uv installation guide <https://docs.astral.sh/uv/getting-started/installation/>`__
and the
`Hopeit package metadata <https://github.com/hopeit-git/hopeit.engine/blob/master/engine/pyproject.toml>`__.

The ``hopeit.engine`` package includes the web server with OpenAPI support
and the command-line tools. Create a project with ``uv`` and add Hopeit as a
dependency. This example assumes ``python3`` points to the interpreter you
selected. You can also pass its path to ``--python``.

.. code-block:: bash

   uv init --python "$(command -v python3)" hopeit-demo
   cd hopeit-demo
   uv add hopeit.engine

If your app uses Redis Streams, install the optional transport plugin.

.. code-block:: bash

   uv add "hopeit.engine[redis-streams]"

Use ``uv run`` to run Hopeit commands in this project. Continue with the
:doc:`first app tutorial <../tutorials/01-first-app>`. To work from a checkout,
use the Makefile commands in the :doc:`development quick start <dev>`.
