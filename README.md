# keyfinder-cli-windows

keyfinder-cli finds the musical key of an audio file.
This repository builds [keyfinder-cli](https://github.com/evanpurkhiser/keyfinder-cli) for Windows and publishes the result.

The original project publishes no Windows program.
Its [automatic builds](https://github.com/evanpurkhiser/keyfinder-cli/blob/main/.github/workflows/main.yml) are for Ubuntu and macOS only.

## Download

1. Open the [latest release](../../releases/latest).
2. Download `keyfinder-cli-<version>-windows.zip`.
3. Extract all the files into one folder.

Keep these five files together:

- `keyfinder-cli.exe`
- `avcodec-*.dll`
- `avformat-*.dll`
- `avutil-*.dll`
- `swresample-*.dll`

If a DLL is missing, Windows shows "The code execution cannot proceed because avformat-*.dll was not found".

The release page also has the five files one by one.
They are for programs that download them automatically. Use the zip if you download by hand.

## Use

```
keyfinder-cli.exe [-n key-notation] file.mp3
```

The program prints the key, for example `A`. If the file is silent, it prints nothing.

| Option | Notation | C major is |
|---|---|---|
| `-n standard` (the default) | Standard | `C` |
| `-n openkey` | Open Key | `1d` |
| `-n camelot` | Camelot | `8B` |

## Build it yourself

You need these programs:

- Visual Studio with the "Desktop development with C++" workload
- Git
- 7-Zip, in its usual folder in Program Files

1. Put this repository in a folder whose full path has **no spaces**. The build stops if the path has a space.
2. Run this command in that folder:

   ```
   powershell -ExecutionPolicy Bypass -File build.ps1
   ```

The five files are then in the `dist` folder.

The first build takes a few minutes.
The script builds two small libraries with [vcpkg](https://github.com/microsoft/vcpkg).
It downloads FFmpeg (about 59 MB) from [gyan.dev](https://www.gyan.dev/ffmpeg/builds/).
Later builds use the same files again and are faster.

The script downloads the newest FFmpeg release.
Thus the version numbers of your DLLs can be different from the numbers in the release here.

## What is different from the original

`src/` is the original [1.2.0 release](https://github.com/evanpurkhiser/keyfinder-cli/releases/tag/1.2.0).
Only `src/CMakeLists.txt` is changed:

- **getopt:** on Windows, the program links [getopt-win32](https://github.com/ludvikjerabek/getopt-win). The Microsoft compiler has no `getopt_long()`.
- **FFmpeg:** on Windows, the build finds FFmpeg through `-DFFMPEG_ROOT=<path>`, not through pkg-config.
- **Runtime library:** `CMAKE_MSVC_RUNTIME_LIBRARY` is set to the static runtime (`/MT`), the same as in libkeyfinder. Without it, the linker stops with `LNK2038 RuntimeLibrary mismatch`.
- **CMake:** the lowest permitted version is 3.15. It was 3.10.

## Licence

This repository and keyfinder-cli are under the [GNU General Public License, version 3](LICENSE).
[`NOTICE.txt`](NOTICE.txt) lists each part of the release, its licence and where its source is.
The release zip contains both files. If you give the program to other people, include both files.

## Credits

- [Ibrahim Sha'ath](http://www.ibrahimshaath.co.uk/) wrote the original libKeyFinder.
- The [Mixxx](https://github.com/mixxxdj) project maintains [libkeyfinder](https://github.com/mixxxdj/libkeyfinder).
- [Evan Purkhiser](https://github.com/evanpurkhiser) wrote keyfinder-cli.

This repository only adds the Windows build.
