#!/bin/bash

# DiffVG Installation Script
# This script installs diffvg with the necessary fixes for Python Interpreter component

echo "Starting DiffVG installation..."

# Check if we're in a conda environment
if [[ -z "$CONDA_DEFAULT_ENV" ]]; then
    echo "Warning: Not in a conda environment. Please activate your conda environment first."
    echo "Example: conda activate your_env_name"
    exit 1
fi

echo "Conda environment: $CONDA_DEFAULT_ENV"

# Check if required packages are installed
echo "Checking dependencies..."

# Check for PyTorch
python -c "import torch; print(f'PyTorch version: {torch.__version__}')" 2>/dev/null || {
    echo "Error: PyTorch not found. Please install PyTorch first:"
    echo "conda install pytorch torchvision torchaudio pytorch-cuda=11.8 -c pytorch -c nvidia"
    exit 1
}

# Check for CMake
cmake --version 2>/dev/null || {
    echo "Error: CMake not found. Please install CMake:"
    echo "conda install cmake"
    exit 1
}

# Check for C++ compiler
g++ --version 2>/dev/null || {
    echo "Error: C++ compiler not found. Please install build tools:"
    echo "conda install gcc_linux-64 gxx_linux-64"
    exit 1
}

echo "All dependencies found. Proceeding with installation..."

# Clean previous build
echo "Cleaning previous build..."
rm -rf build/
rm -rf dist/
rm -rf *.egg-info/

# Set environment variables
export DIFFVG_CUDA=0  # Disable CUDA for now to avoid additional complexity

# Install using pip (recommended modern approach)
echo "Installing diffvg using pip..."
pip install -e . --verbose

if [ $? -eq 0 ]; then
    echo "Installation successful!"
    echo "Testing installation..."
    python -c "import pydiffvg; print('DiffVG imported successfully!')"
else
    echo "Installation failed. Trying alternative method..."
    
    # Fallback to setup.py with explicit Python paths
    echo "Trying setup.py install with explicit Python configuration..."
    
    # Get Python paths
    PYTHON_EXECUTABLE=$(python -c "import sys; print(sys.executable)")
    PYTHON_INCLUDE=$(python -c "import sysconfig; print(sysconfig.get_path('include'))")
    PYTHON_LIBDIR=$(python -c "import sysconfig; print(sysconfig.get_config_var('LIBDIR'))")
    
    echo "Python executable: $PYTHON_EXECUTABLE"
    echo "Python include: $PYTHON_INCLUDE"
    echo "Python libdir: $PYTHON_LIBDIR"
    
    # Run setup.py with explicit paths
    PYTHON_EXECUTABLE="$PYTHON_EXECUTABLE" \
    PYTHON_INCLUDE_PATH="$PYTHON_INCLUDE" \
    PYTHON_LIBRARY="$PYTHON_LIBDIR" \
    python setup.py install --verbose
    
    if [ $? -eq 0 ]; then
        echo "Installation successful with setup.py!"
        echo "Testing installation..."
        python -c "import pydiffvg; print('DiffVG imported successfully!')"
    else
        echo "Installation failed with both methods."
        echo "Please check the error messages above and ensure all dependencies are properly installed."
        exit 1
    fi
fi

echo "DiffVG installation completed!"