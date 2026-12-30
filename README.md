# offload

[![License: MIT](https://img.shields.io/github/license/hanpeter/offload?style=flat-square)](https://opensource.org/licenses/MIT)
[![GitHub release](https://img.shields.io/github/v/release/hanpeter/offload?logo=github&style=flat-square)](https://github.com/hanpeter/offload/releases/latest)
[![Python Version](https://img.shields.io/python/required-version-toml?tomlFilePath=https://raw.githubusercontent.com/hanpeter/offload/main/pyproject.toml&logo=python&style=flat-square)](https://www.python.org/downloads/)
[![Docker Image](https://img.shields.io/badge/docker-ghcr.io%2Fhanpeter%2Foffload-blue?logo=docker&style=flat-square)](https://github.com/hanpeter/offload/pkgs/container/offload)
[![Last commit](https://img.shields.io/github/last-commit/hanpeter/offload?logo=github&style=flat-square)](https://github.com/hanpeter/offload/commits)
[![Test](https://github.com/hanpeter/offload/actions/workflows/test.yml/badge.svg?style=flat-square)](https://github.com/hanpeter/offload/actions/workflows/test.yml)
[![Build](https://github.com/hanpeter/offload/actions/workflows/build.yml/badge.svg?style=flat-square)](https://github.com/hanpeter/offload/actions/workflows/build.yml)

CLI tool to organize photos and videos by extracting EXIF metadata. Automatically creates structured directories and supports archiving to zip files.

## Table of Contents

- [Purpose](#purpose)
- [Installation](#installation)
  - [Option 1: Use Docker](#option-1-use-docker)
  - [Option 2: Install from Source Code](#option-2-install-from-source-code)
    - [Prerequisites](#prerequisites)
    - [Installing offload](#installing-offload)
- [Usage](#usage)
  - [Options](#options)
  - [Option 1: Using Docker](#option-1-using-docker)
    - [Basic Syntax](#basic-syntax)
    - [Examples](#examples)
  - [Option 2: Using the Command-Line Tool](#option-2-using-the-command-line-tool)
    - [Basic Syntax](#basic-syntax-1)
    - [Examples](#examples-1)
- [Contributing](#contributing)

## Purpose

`offload` is a command-line tool designed to help you organize and back up photos and videos from your devices. It automatically extracts metadata (such as date taken, location, camera make/model) from your media files and organizes them into a structured directory hierarchy. The tool can either copy files directly to your destination or archive them into zip files for easier storage and transfer.

Key features:
- Automatically organizes photos and videos by date, location, camera information, and software
- Supports multiple photo formats including JPEG, PNG, HEIC, and HEIF
- Supports video formats including MOV and MP4
- Extracts and preserves EXIF metadata
- Option to archive files into zip files instead of copying
- Flexible filtering by media type (photos, videos, or both)

## Installation

You can install `offload` in two ways: using Docker or from source code. Docker is recommended if you want to avoid installing system dependencies manually.

### Option 1: Use Docker

Pre-built images are published to GitHub Container Registry (GHCR) on tagged releases:

```bash
docker pull ghcr.io/hanpeter/offload:latest
```

Or build the image locally:

```bash
docker build -t offload .
```

The Docker image uses a multi-stage build with a distroless base image for minimal size (~200MB). All dependencies, including `pillow-heif` and `exiftool`, are included in the image.

### Option 2: Install from Source Code

#### Prerequisites

Before installing `offload` from source, you need to ensure the following dependencies are installed:

1. **pillow-heif**: Required for HEIC/HEIF image format support. See the [pillow-heif installation documentation](https://pillow-heif.readthedocs.io/en/latest/installation.html) for platform-specific installation instructions.

2. **pyexiftool**: Required for extracting metadata from media files. This library requires Phil Harvey's `exiftool` command-line application. See the [pyexiftool dependencies documentation](https://github.com/sylikc/pyexiftool?tab=readme-ov-file#pyexiftool-dependencies) for installation instructions.

#### Installing offload

Once prerequisites are installed, you can install `offload` using Poetry:

```bash
poetry install
```

Or if you prefer pip:

```bash
pip install .
```

## Usage

The `offload` command-line tool provides several options to customize how your media files are processed. You can use it either via Docker or directly from the command line (if installed from source).

### Options

- **`-s, --source`** (required): Path to the source directory containing photos and/or videos to offload. The directory must exist.

- **`-d, --destination`** (required): Path to the destination directory where photos/videos will be copied or archived. The directory will be created if it doesn't exist.

- **`-a, --archive`**: When this flag is set, photos and videos will be archived into zip files instead of being copied directly. By default, files are copied.

- **`--media-type`**: Specifies which type of media to process. Options:
  - `photos`: Process only photos
  - `videos`: Process only videos
  - `both`: Process both photos and videos (default)

- **`--log-level`**: Sets the logging verbosity level. Options:
  - `DEBUG`: Detailed debugging information
  - `INFO`: General informational messages (default)
  - `WARNING`: Warning messages only
  - `ERROR`: Error messages only
  - `CRITICAL`: Critical errors only

- **`--skip-unknown`**: Skip files with unknown bucket key and/or invalid year-month separators instead of saving them to the unknown directory. By default, files that cannot be categorized are saved to an "unknown" directory.

- **`--use-file-date`**: Use file creation date as fallback when EXIF/metadata date is not available. By default, files without valid EXIF/metadata dates are saved to the unknown directory (unless `--skip-unknown` is used).

### Option 1: Using Docker

If you're using the Docker image from GHCR, mount your source and destination directories as volumes:

#### Basic Syntax

```bash
docker run --rm -v <source_directory>:/source -v <destination_directory>:/dest ghcr.io/hanpeter/offload:latest -s /source -d /dest [OPTIONS]
```

#### Examples

Copy all photos and videos from a source directory to a destination:

```bash
docker run --rm -v /path/to/photos:/source -v /path/to/backup:/dest ghcr.io/hanpeter/offload:latest -s /source -d /dest
```

Archive only photos into zip files:

```bash
docker run --rm -v /path/to/photos:/source -v /path/to/backup:/dest ghcr.io/hanpeter/offload:latest -s /source -d /dest --archive --media-type photos
```

Process videos with debug logging:

```bash
docker run --rm -v /path/to/videos:/source -v /path/to/backup:/dest ghcr.io/hanpeter/offload:latest -s /source -d /dest --media-type videos --log-level DEBUG
```

Skip files that cannot be categorized instead of saving them to unknown directory:

```bash
docker run --rm -v /path/to/photos:/source -v /path/to/backup:/dest ghcr.io/hanpeter/offload:latest -s /source -d /dest --skip-unknown
```

Use file creation date as fallback when EXIF metadata is missing:

```bash
docker run --rm -v /path/to/photos:/source -v /path/to/backup:/dest ghcr.io/hanpeter/offload:latest -s /source -d /dest --use-file-date
```

**Note:** If you built the image locally with `docker build -t offload .`, you can use `offload` instead of `ghcr.io/hanpeter/offload:latest` in the examples above.

### Option 2: Using the Command-Line Tool

If you installed `offload` from source code, you can use it directly:

#### Basic Syntax

```bash
offload -s <source_directory> -d <destination_directory> [OPTIONS]
```

#### Examples

Copy all photos and videos from a source directory to a destination:

```bash
offload -s /path/to/photos -d /path/to/backup
```

Archive only photos into zip files:

```bash
offload -s /path/to/photos -d /path/to/backup --archive --media-type photos
```

Process videos with debug logging:

```bash
offload -s /path/to/videos -d /path/to/backup --media-type videos --log-level DEBUG
```

Skip files that cannot be categorized instead of saving them to unknown directory:

```bash
offload -s /path/to/photos -d /path/to/backup --skip-unknown
```

Use file creation date as fallback when EXIF metadata is missing:

```bash
offload -s /path/to/photos -d /path/to/backup --use-file-date
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request. CI (`test.yml`) runs the same checks on every PR:

```bash
poetry run pycodestyle
poetry run pytest
```

Coverage is gated at 95% (`pyproject.toml`). CI (`test.yml`) also builds the image and runs it on a sample video. CI (`build.yml`) builds the Docker image on every PR and, on tagged releases, publishes it to GHCR and creates a GitHub Release.
