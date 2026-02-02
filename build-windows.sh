#!/bin/bash
# Build script for Windows installer
# Usage: ./build-windows.sh

set -e

echo "Building PWA..."
npm run build

echo "Installing Electron dependencies..."
cd electron
npm install

echo "Building Windows installer..."
npm run electron-build-win

echo "Build complete! Installers in: electron/dist/"
ls -lah dist/
