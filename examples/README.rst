Gallery
================

This directory contains tutorial examples demonstrating mach capabilities.
Each example is designed to work with sphinx-gallery for automatic documentation generation.

Available Examples
------------------

- **doppler.py**: Power Doppler beamforming tutorial using PyMUST rotating disk data.
  Demonstrates GPU-accelerated beamforming for motion detection applications.

- **plane_wave_compound.py**: Plane wave compounding with PICMUS challenge data.
  Demonstrates coherent compounding of multiple plane wave angles for improved image quality.

Dependencies
------------

**Recommended Installation:**

To run examples from a source checkout with ``uv``::

    uv sync --extra examples
    uv run --extra examples python .\examples\doppler.py

Or install the published package with all optional dependencies::

    pip install mach-beamform[all]

This includes the visualization, data loading, and example-specific dependencies.

**Additional common dependencies:**

- ``matplotlib``: Required for visualizations
- ``numpy``: Basic array operations

**Example-specific dependencies:**

- **doppler.py** requires ``pymust`` to load example data and demodulate RF to IQ (``pip install pymust``)
- **plane_wave_compound.py** requires ``pyuff-ustb`` to load example data (``pip install pyuff-ustb``)
