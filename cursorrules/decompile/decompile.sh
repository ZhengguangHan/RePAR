#!/bin/bash

# Function to normalize path for cross-platform compatibility
normalize_path() {
    echo "${1//\\//}"
}

# Function to check dotnet installation
check_dotnet() {
    if ! command -v dotnet &> /dev/null; then
        echo "Error: dotnet is not installed"
        echo "Please install .NET SDK from https://dotnet.microsoft.com/download"
        exit 1
    fi
}

# Function to check and install ilspycmd
check_ilspycmd() {
    echo "Checking if ilspycmd is installed..."
    if ! command -v ilspycmd &> /dev/null; then
        echo "ilspycmd not found. Installing..."
        dotnet tool install --global ilspycmd
        if [ $? -ne 0 ]; then
            echo "Failed to install ilspycmd. Please install it manually with: dotnet tool install --global ilspycmd"
            exit 1
        fi
        # Add dotnet tools to PATH if needed
        if [[ ":$PATH:" != *":$HOME/.dotnet/tools:"* ]]; then
            export PATH="$PATH:$HOME/.dotnet/tools"
        fi
        echo "ilspycmd installed successfully."
    else
        echo "ilspycmd is already installed."
    fi
}

# Check prerequisites
check_dotnet
check_ilspycmd

# Check if a specific DLL was provided as an argument
if [ $# -eq 0 ]; then
    echo "No DLL specified. Please provide a DLL path as the first parameter."
    echo "Usage: ./decompile.sh DllPath [SearchTerm]"
    exit 1
fi

# Normalize the provided DLL path
DLL_PATH=$(normalize_path "$1")

# Check if the DLL exists
if [ ! -f "$DLL_PATH" ]; then
    echo "ERROR: DLL not found: $DLL_PATH"
    echo "Please make sure the DLL exists and the path is correct."
    exit 1
fi

# Get the DLL name without extension for output directory naming
DLL_NAME=$(basename "$DLL_PATH" .dll)

# Set up output directory
OUTPUT_DIR="DecompiledOutput/$DLL_NAME"
mkdir -p "$OUTPUT_DIR"

echo "Decompiling $DLL_PATH..."
echo "Output will be saved to: $OUTPUT_DIR"

# Run decompilation
ilspycmd "$DLL_PATH" -p -o "$OUTPUT_DIR"
DECOMPILE_RESULT=$?

if [ $DECOMPILE_RESULT -ne 0 ]; then
    echo "Failed to decompile $DLL_PATH (Exit code: $DECOMPILE_RESULT)"
    exit 1
fi

echo "DLL decompiled successfully."
echo "Results are in: $OUTPUT_DIR"
echo

# Handle search if a search term was provided
if [ $# -gt 1 ]; then
    SEARCH_TERM="$2"
    echo "Searching for '$SEARCH_TERM' in decompiled files..."
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # Use grep with case-insensitive search on Mac
        grep -r -i "$SEARCH_TERM" "$OUTPUT_DIR" || echo "No matches found for '$SEARCH_TERM'"
    else
        # Use grep with case-insensitive search on Linux/Unix
        grep -r -i "$SEARCH_TERM" "$OUTPUT_DIR" || echo "No matches found for '$SEARCH_TERM'"
    fi
fi

echo
echo "Script completed successfully."
echo
echo "Usage:"
echo "  ./decompile.sh DllPath             - Decompile the specified DLL"
echo "  ./decompile.sh DllPath SearchTerm  - Decompile the specified DLL and search for the specified term" 