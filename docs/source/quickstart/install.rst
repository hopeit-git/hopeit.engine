Install hopeit.engine
=====================

For a new project, use the latest stable Python release supported by
hopeit.engine. See the
`Hopeit package metadata <https://github.com/hopeit-git/hopeit.engine/blob/master/engine/pyproject.toml>`__.

The ``hopeit.engine`` package includes the web server with OpenAPI support
and the command-line tools. Add it using your project's dependency manager.
If you use ``pip``, run ``python -m pip install hopeit.engine``.

Hopeit recommends ``uv`` for managing dependencies, and the tutorials use it
for their commands. Follow the
`uv installation guide <https://docs.astral.sh/uv/getting-started/installation/>`__
if you need to install it. This example assumes ``python3`` points to the
interpreter you selected. You can also pass its path to ``--python``.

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
