# Enpei - Local development

How to build, test and run Enpei locally. The commands assume the project
has a `CMakeLists.txt` (see [architecture.md](architecture.md) for the planned layout).

## Quick start (this repo only)

Clone only this repo; dependencies are fetched automatically (see below).

```powershell
git clone https://github.com/Skpow1234/Enpei.git
cd Enpei
```

Podman (Linux, gcc) - the primary place to build and test Enpei:

```powershell
# one-time: build the image
podman build -t enpei-dev -f Containerfile .

# start a shell in the container
podman run --rm -it -v "${PWD}:/work/Enpei" -w /work/Enpei enpei-dev bash

# inside the container
cmake -S . -B build-linux -G Ninja
cmake --build build-linux
ctest --test-dir build-linux --output-on-failure
```

Native Windows (gcc MinGW / MSVC) builds and runs the unit tests only; see
[Native Windows](#native-windows-gcc--msvc).

Use a separate build folder per environment (`build-win`, `build-linux`, `build-msvc`)
so CMake caches do not clash.

---

## Dependencies

What Enpei needs, and the minimum versions, is stated only in
[relations.md](relations.md#requires). They are fetched by git tag with CMake
`FetchContent`; the planned declaration lives in `cmake/Dependencies.cmake`:

```cmake
# cmake/Dependencies.cmake
include(FetchContent)
set(CHAKAI_TAG "main" CACHE STRING "Chakai git tag to fetch (use a vX.Y.Z tag once released)")
FetchContent_Declare(chakai
  GIT_REPOSITORY https://github.com/Skpow1234/Chakai.git
  GIT_TAG        ${CHAKAI_TAG})
FetchContent_MakeAvailable(chakai)   # provides Chakai::chakai

set(KUCHI_TAG "main" CACHE STRING "Kuchi git tag to fetch (use a vX.Y.Z tag once released)")
FetchContent_Declare(kuchi
  GIT_REPOSITORY https://github.com/Skpow1234/Kuchi.git
  GIT_TAG        ${KUCHI_TAG})
FetchContent_MakeAvailable(kuchi)    # provides Kuchi::kuchi
```

- One CACHE variable per dependency: `CHAKAI_TAG`, `KUCHI_TAG`.
- Bootstrap rule: until the first tag of a dependency exists, the default pin is `main`
  (temporary; switch to the tag as soon as it exists). Chakai is expected at `v0.2.0`;
  the Kuchi pin is TBD (see [contract.md](contract.md#open-items)).
- Optional dependencies are separate optional targets, OFF by default, never required to
  build the core. For the hosted demo app: `ENPEI_WITH_ISHIDATAMI` / `ENPEI_WITH_TOI`
  (default OFF) fetch Ishidatami / Toi (`ISHIDATAMI_TAG`, `TOI_TAG`) for the examples and
  integration tests only; they are never linked into the library.

---

## Working on several repos at once

The Foundation folder is only a local convenience; nothing in this repo requires it.

To work on Enpei and its upstream together, override the fetched dependency with a local
checkout (CMake built-in, no custom code).

Native:

```powershell
cmake -S . -B build-win -G "MinGW Makefiles" `
  -DFETCHCONTENT_SOURCE_DIR_CHAKAI=../Chakai `
  -DFETCHCONTENT_SOURCE_DIR_KUCHI=../Kuchi
```

Inside Podman, mount the parent folder (`<Foundation>`) at `/work`:

```powershell
podman run --rm -it -v "$((Resolve-Path ..).Path):/work" -w /work/Enpei enpei-dev bash
```

```bash
cmake -S . -B build-linux -G Ninja -DFETCHCONTENT_SOURCE_DIR_CHAKAI=/work/Chakai -DFETCHCONTENT_SOURCE_DIR_KUCHI=/work/Kuchi
```

Offline: add `-DFETCHCONTENT_FULLY_DISCONNECTED=ON` together with the override.

Keep personal overrides in `CMakeUserPresets.json` (gitignored):

```json
{
  "version": 3,
  "configurePresets": [
    {
      "name": "local-siblings",
      "generator": "Ninja",
      "binaryDir": "${sourceDir}/build-linux",
      "cacheVariables": {
        "FETCHCONTENT_SOURCE_DIR_CHAKAI": "/work/Chakai",
        "FETCHCONTENT_SOURCE_DIR_KUCHI": "/work/Kuchi"
      }
    }
  ]
}
```

Release flow: tag the upstream repo first -> bump `CHAKAI_TAG` / `KUCHI_TAG` here -> run
the integration tests.

---

## Standalone mode

Cloning this one repo is enough to configure, build and run `ctest -L unit`. Upstream
headers (and, for non-faked parts, real code) are fetched at the pinned tag; fakes replace
upstream behavior (I/O, runtime), never upstream headers.

CTest labels:

| Label | Contents | Needs |
|-------|----------|-------|
| `unit` | Session lifecycle, resize propagation, byte bridging with the fake PTY | Nothing: no terminal, no sshd, no network peers |
| `integration` | Real PTY (Linux only); OpenSSH ForceCommand path (M2) | Linux, real PTY, `sshd` (the Podman image has `openssh-server`) |

Fakes (planned under `tests/fakes/`):

| Fake | Replaces upstream behavior | Minimal subset it must provide | Planned path |
|------|----------------------------|--------------------------------|--------------|
| `pty_fake` | A real PTY master/slave (OS) | In-memory pipe pair: bytes in/out, window size changes | `tests/fakes/pty_fake.c` |
| `chakai_fake` | Chakai runtime (`chakai_run`) hosting a real app | Trivial scripted program standing in for a hosted Chakai app | `tests/fakes/chakai_fake.c` |

What can NOT run in a plain container or on Windows:

- The real-PTY and OpenSSH ForceCommand integration tests need Linux with a real PTY and
  sshd. They run in the Podman image, which already has `openssh-server`.
- The Windows side is not a target for the PTY path. Windows users should run
  integration tests via the Podman image or WSL.
- The Windows OpenSSH/ConPTY deployment (M3, if in scope) is not covered by these tests.

---

## Podman

Enpei is Unix/PTY oriented, so the container is the **primary** place to run and test it.
The image installs `openssh-server` for the OpenSSH ForceCommand path (M2).

Run from the root of this repo in PowerShell. The parent folder is mounted so sibling
projects are visible at `/work/<Name>` (needed only for local overrides).

```powershell
# one-time: build the image
podman build -t enpei-dev -f Containerfile .

# start a shell in the container (repo + siblings mounted)
podman run --rm -it -v "$((Resolve-Path ..).Path):/work" -w /work/Enpei enpei-dev bash

# inside the container (fetch upstream by tag)
cmake -S . -B build-linux -G Ninja
cmake --build build-linux
ctest --test-dir build-linux --output-on-failure

# or with local sibling checkouts
cmake -S . -B build-linux -G Ninja -DFETCHCONTENT_SOURCE_DIR_CHAKAI=/work/Chakai -DFETCHCONTENT_SOURCE_DIR_KUCHI=/work/Kuchi
```

Run only a tier with `ctest --test-dir build-linux -L unit` or `-L integration`.

If the mount is empty, run `podman machine start` first and make sure the repo
is under a folder shared with the Podman machine (`C:\Users\...` by default).

---

## Native Windows (gcc / MSVC)

Install a gcc toolchain (WinLibs build of MinGW-w64):

- Download: <https://winlibs.com/> (pick a UCRT, POSIX threads build)
- Or with winget: `winget install BrechtSanders.WinLibs.POSIX.UCRT`
- Alternative: MSYS2, <https://www.msys2.org/>

Open a new terminal so `gcc` is on `PATH`, then:

```powershell
gcc --version
cmake -S . -B build-win -G "MinGW Makefiles"
cmake --build build-win
ctest --test-dir build-win -L unit --output-on-failure
```

MSVC is also supported (see [tech-stack.md](tech-stack.md)); use the
"Developer PowerShell for VS" and `cmake -S . -B build-msvc`.

Native Windows only runs the `unit` tier. For the real PTY / OpenSSH tests use the Podman
image or WSL.
