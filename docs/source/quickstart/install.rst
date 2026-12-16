Install hopeit.engine
=====================

For a new project, use the latest stable Python release supported by
hopeit.engine. Use that interpreter to create the virtual environment.

The ``hopeit.engine`` package includes the web server with OpenAPI support
and the command-line tools.

.. code-block:: bash

   python -m venv .venv
   source .venv/bin/activate
   python -m pip install "hopeit.engine"

If your app uses Redis Streams, install the optional transport plugin.

.. code-block:: bash

   python -m pip install "hopeit.engine[redis-streams]"

Python 3.11 is the package's minimum supported version.

Continue with the :doc:`first app tutorial <../tutorials/01-first-app>` or
:doc:`set up a development checkout and run the bundled example <dev>`.
