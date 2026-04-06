# Building Ardour for Windows (Unrestricted Version)

This guide provides instructions on how to build Ardour for Windows. By default, official binary builds provided by ardour.org at zero cost come with a restriction that silences audio after a certain amount of time (the "paywall").

This restriction is explicitly triggered in the build process via the `--freebie` flag. By compiling from source and **omitting the `--freebie` flag**, the resulting executable is fully unrestricted.

There are two primary ways to build Ardour for Windows:
1. **Native Build on Windows using MSYS2** (Recommended for standalone builds on a Windows machine)
2. **Cross-Compile from Linux / WSL** (Used by the official developers, requires a complex dependency stack)

---

## Method 1: Native Windows Build using MSYS2

This is the recommended method if you are compiling directly on a Windows PC. MSYS2 provides a Linux-like environment and package manager (`pacman`) containing the necessary MinGW toolchains and dependencies.

### Prerequisites
1. Download and install **MSYS2** from [msys2.org](https://www.msys2.org/).
2. Run the **"MSYS2 MINGW64"** (or UCRT64) terminal. This is critical—do not use the standard MSYS terminal for the build process, as it targets a POSIX emulation layer rather than native Windows.

### Step-by-Step Instructions

1. **Open the MSYS2 MINGW64 terminal.**
2. **Navigate to the Ardour repository:**
   ```bash
   cd /c/path/to/ardour
   ```
   *(Note: C:\ paths are accessed via `/c/` in MSYS2).*
3. **Run the build script:**
   A script named `build_windows_msys2.sh` has been provided in the repository root. Run it:
   ```bash
   ./build_windows_msys2.sh
   ```
   This script will automatically:
   * Install all necessary dependencies (GCC, pkg-config, GTK2, libjack, Boost, FFTW, etc.) using `pacman`.
   * Run the `./waf configure` step **without the `--freebie` flag**.
   * Compile the application using `./waf -j$(nproc)`.

4. **Running the Executable:**
   Because MSYS2 handles DLLs dynamically, the executable must either be run from the MSYS2 terminal, or you must copy all the required `mingw64/bin` DLLs alongside the `ardour.exe`.
   To test it directly from the MSYS2 terminal:
   ```bash
   cmd //c "build\gtk2_ardour\ardour.exe"
   ```
   *(The exact `.exe` filename will include the version number).*

---

## Method 2: Cross-Compile from Linux (Ubuntu/Debian) or WSL

Ardour's official build infrastructure utilizes Linux-to-Windows cross-compilation using `mingw-w64`.

**Important Note:** The official cross-compilation process relies heavily on a pre-compiled dependency stack (`win-stack-w64`) that the developers maintain internally. Rebuilding this stack from source is complex. If you have access to a dependency stack or are willing to compile it using the tools in `ardour-build-tools/win/`, this is the proper way to create a fully packaged `.exe` installer via NSIS.

### Prerequisites
1. A Debian/Ubuntu Linux environment, or Windows Subsystem for Linux (WSL).

### Step-by-Step Instructions

1. **Run the cross-compile build script:**
   A script named `build_windows_cross.sh` has been provided in the repository root.
   ```bash
   ./build_windows_cross.sh
   ```
   This script will install the required `mingw-w64` cross-compilers and tools, and then configure `waf`.

2. **Configuration Note:**
   Just like the MSYS2 script, `waf configure` is called **without `--freebie`**, preventing the `SILENCE_AFTER` macro from being compiled into the audio engine (`libs/ardour/audioengine.cc`).

3. **Packaging with NSIS:**
   The `tools/x-win/package.sh` script is provided by Ardour to generate an NSIS installer `.exe`. It requires that the project was successfully compiled with MinGW and that NSIS is installed (`sudo apt-get install nsis`). Running `package.sh` after a successful build will generate a redistributable Windows installer.

---

### How the Paywall Restriction works (and is avoided)

The paywall restriction in Ardour relies on the `SILENCE_AFTER` C++ macro.
- In `wscript`, passing `--freebie` defines `FREEBIE` and injects `-DSILENCE_AFTER` into `CFLAGS` and `CXXFLAGS`.
- In `libs/ardour/audioengine.cc`, if `SILENCE_AFTER` is defined, an internal countdown is started (`_silence_countdown`). When this countdown reaches 0, the audio engine begins emitting silence instead of audio data.
- By ignoring the `--freebie` flag, the `SILENCE_AFTER` macro is never defined, and the countdown logic is omitted from the compiled binary entirely.
