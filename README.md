# homebrew-incoming

Homebrew formula for [`incoming`](https://github.com/week-end-manufacture/incoming),
a POSIX C utility that organizes files and converts media from an input directory
into an output directory.

`incoming` recursively scans an input directory, converts supported images and
videos, extracts archives, and copies files that do not require conversion. It
can also preview the resulting output structure before making changes.

## Features

- Recursively process directories and their subdirectories
- Process a single file or an entire directory
- Convert images with ImageMagick
- Convert videos with HandBrake, or with ffmpeg alone
- Keep the original when converting would only make it larger
- Extract ZIP, RAR, and 7z archives
- Copy files with unsupported extensions while preserving their relative paths
- Select different image and video presets
- Preview operations with dummy mode
- Delete successfully processed source files with unlink mode
- Display per-file progress and write processing logs

File types are identified by their extensions. The program does not inspect
MIME types, so an incorrectly named file may not be processed as expected.

## Requirements

- macOS, or Linux on x86_64 or arm64
  ([Homebrew on Linux](https://docs.brew.sh/Homebrew-on-Linux))
- Homebrew
- A C11-compatible compiler and `make` when building from source

The Formula installs these runtime dependencies automatically:

| Dependency | Used for |
| --- | --- |
| `ffmpeg` | Video conversion with the `ffmpeg` engine and for videos with gaps in their audio; `ffprobe` reads video details and checks durations before `--unlink` deletes a source |
| `handbrake` | Video conversion through `HandBrakeCLI` |
| `imagemagick` | Image conversion through `magick` or `convert` |
| `sevenzip` | 7z archive extraction (official 7-Zip; replaces `p7zip`) |
| `unzip` | ZIP extraction (Linux only; macOS has it built in) |

On Linux, `incoming` is also available as deb, rpm, apk and Arch packages; see
the [list of supported platforms](https://github.com/week-end-manufacture/incoming#supported-platforms).

ZIP extraction uses the `unzip` command. RAR extraction requires
an `unrar` executable, which is not installed by this Formula and must be
installed separately if RAR files are needed. Homebrew's 7-Zip is built without
RAR support.

## Installation

### Install from the Homebrew tap

```sh
brew tap week-end-manufacture/incoming
brew trust --formula week-end-manufacture/incoming/incoming
brew install incoming
```

Homebrew refuses formulae from third-party taps until they are trusted
("Refusing to load formula ... from untrusted tap"). `brew trust --formula`
trusts only this formula; `brew trust week-end-manufacture/incoming` trusts the
whole tap. Older Homebrew versions have no `brew trust` command and need only
the other two lines.

To update the Formula and its dependencies later:

```sh
brew update
brew upgrade incoming
```

### Discord update announcements

When a pull request is merged into `master`, GitHub Actions announces the
Formula version in Discord. To enable it:

1. Create a webhook for the target channel in Discord's channel settings.
2. In the GitHub repository, open **Settings → Secrets and variables → Actions**
   and add a repository secret named `DISCORD_WEBHOOK_URL` with the webhook URL.

The webhook URL is stored as a GitHub secret and must not be committed to the
repository.

### Build the Formula from source

After adding the tap, force Homebrew to build the Formula locally instead of
using a pre-built bottle:

```sh
brew install --build-from-source week-end-manufacture/incoming/incoming
```

The Formula downloads the `incoming` release it pins, verifies the archive
against its SHA-256 checksum, builds the executable with the compiler selected
by Homebrew, and installs it as `incoming`.

## Configuration

No setup is needed before the first run. Without a settings file, `incoming`
uses the default settings installed by the Formula and says so at the start of
the run:

```sh
incoming -i "/Users/you/Incoming" -o "/Users/you/Outgoing"
```

To change the settings, copy the defaults to your home folder first. Files
that are already there are not replaced:

```sh
mkdir -p ~/.config/incoming
cp -Rn "$(brew --prefix)/share/incoming/config/"* ~/.config/incoming/
```

`incoming` then reads its settings from:

```text
~/.config/incoming/settings.json
```

Change them with [`incoming config`](#change-settings-from-the-command-line) or
edit the file. A minimal configuration looks like this:

```json
{
  "src_dir_path": "/Users/you/Incoming",
  "dst_dir_path": "/Users/you/Outgoing",
  "default_preset_path": ".config/incoming/preset/preset.json"
}
```

A `settings.json` that exists must contain:

| Setting | Description |
| --- | --- |
| `src_dir_path` | Default input directory or file |
| `dst_dir_path` | Default output directory |
| `default_preset_path` | Default image/video preset JSON file |

Absolute paths are used as written. Relative preset paths are resolved below
your home directory. The Formula does not create personal configuration files
automatically, because the input and output locations are user-specific.

To open the configuration directory on macOS:

```sh
incoming --settings
```

This command expects the configuration directory to exist, so copy the
settings as shown above first.

## Supported file types

### Images

The default image extensions include:

```text
.jpg  .jpeg  .png  .bmp  .tiff  .tif  .heic  .heif  .avif  .webp
```

Images are converted to `.jpg` by default, keeping their original base name.
For example, `photo.png` becomes `photo.jpg` in the output directory. Animated
WebP, AVIF and HEIC files are copied as they are.

With `--unlink`, converted HEIC, AVIF and WebP sources are deleted like any
other source. To copy these formats instead of converting them:

```sh
incoming config set input_ext jpg,jpeg,png,bmp,tiff,tif
```

### Videos

The default video extensions include:

```text
.asf  .avi  .flv  .mkv  .mov  .mp4  .mpeg  .ts  .webm
.wmv  .m4v  .mpg  .mts  .m2ts  .vob  .evo
```

Videos are converted to `.mp4` by default using the configured HandBrake
preset. With `-e ffmpeg`, or `video_engine` set to `ffmpeg` in the preset,
ffmpeg converts them without HandBrake, using the settings in
`video_process.ffmpeg`.

### Archives

Archive extraction is provided by the following commands:

| Extension | Command | Availability |
| --- | --- | --- |
| `.zip` | `unzip` | Included with macOS; installed by the Formula on Linux |
| `.rar` | `unrar` | Install separately |
| `.7z` | `7z` | Installed by the Formula through `sevenzip` |

Archives are extracted next to the source archive rather than directly into
the output directory. The program creates a directory named after the source,
with an archive-specific suffix such as `<filename>_zip`, `<filename>_rar`, or
`<filename>_7z`.

### Other files

Files with unsupported extensions are copied without conversion, while their
relative directory structure is preserved.

## Usage

Run with the values from `settings.json`:

```sh
incoming
```

Or provide paths explicitly:

```sh
incoming -i "/Users/you/Incoming" -o "/Users/you/Outgoing"
```

Available options:

| Option | Description |
| --- | --- |
| `-i PATH`, `--src_dir_path PATH` | Input directory or a single input file |
| `-o PATH`, `--dst_dir_path PATH` | Output directory |
| `-p NAME`, `--user_preset NAME` | Use `~/.config/incoming/preset/NAME.json` |
| `-s`, `--settings` | Open the configuration directory |
| `-d`, `--dummy` | Create dummy output files without converting or copying data |
| `-u`, `--unlink` | Delete successfully processed source files |
| `-n`, `--dry-run` | Show what each file would become, changing nothing |
| `-j N`, `--video_jobs N` | Convert up to `N` videos at once (`auto` uses the preset rules) |
| `-J N`, `--image_jobs N` | Convert up to `N` images at once (`auto`: one per performance core) |
| `-e NAME`, `--video_engine NAME` | Convert videos with `handbrake` (default) or `ffmpeg` |
| `-v`, `--version` | Print the installed version |
| `-h`, `--help` | Print command help |

Command-line values for the input path, output path, and preset take precedence
over the corresponding configuration values.

### Change settings from the command line

`incoming config` shows and changes `settings.json` and the presets without
opening the JSON files. Values that a run could not use are refused, and the
previous version is kept as a `.bak` file:

```sh
incoming config list
incoming config get output_quality
incoming config set output_quality 90
incoming config unset output_quality
incoming config set output_quality 60 -p travel
```

### Preview changes safely

See what a run would do, with each file's planned action and output path,
without changing anything:

```sh
incoming -i "/Users/you/Incoming" -o "/Users/you/Outgoing" --dry-run
```

Or use dummy mode to write placeholder files in the planned output layout
without performing conversions or copying file contents:

```sh
incoming -i "/Users/you/Incoming" -o "/Users/you/Outgoing" --dummy
```

### Use a named preset

Named presets are read from `~/.config/incoming/preset/`:

```sh
incoming --user_preset travel
```

The command loads `~/.config/incoming/preset/travel.json`.

### Remove processed sources

The unlink option removes a source file only after it has been processed
successfully:

```sh
incoming --unlink
```

Review the operation with `--dummy` first when using this option.

## Presets

The default preset is the JSON file referenced by `default_preset_path`.
Available preset settings include:

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `image_process_toggle` | boolean | `true` | Enable image conversion |
| `video_process_toggle` | boolean | `true` | Enable video conversion |
| `process_hidden_files_toggle` | boolean | `true` | Include hidden files and directories |
| `keep_original_if_larger` | boolean | `true` | Use the source when its conversion is larger |
| `input_ext` | string | see [Images](#images) | Images to convert; others are copied |
| `input_video_ext` | string | see [Videos](#videos) | Videos to convert; others are copied |
| `output_ext` | string | `.jpg` | Image output extension |
| `output_video_ext` | string | `.mp4` | Video output extension |
| `remove_all_exif_data` | boolean | `false` | Remove all EXIF data during image conversion |
| `remove_only_gps_exif_data` | boolean | `false` | GPS EXIF setting exposed by the configuration format |
| `video_engine` | string | `handbrake` | `handbrake` or `ffmpeg` |
| `HandBrake_presets_path` | string | unset | Path to the HandBrake preset JSON |

The example files installed by the Formula include a HandBrake preset. If its
path is relative, it is resolved below your home directory; an absolute path
is used as written.

## Updating and uninstalling

Inspect the installed Formula:

```sh
brew info incoming
```

Uninstall the program with:

```sh
brew uninstall incoming
```

Uninstalling the Formula does not remove `~/.config/incoming`, so your
settings and presets remain available if you reinstall the program.

## Verification and troubleshooting

Verify that the executable is installed and report its version:

```sh
incoming --version
```

Run Homebrew's Formula test locally:

```sh
brew test incoming
```

If a conversion or extraction fails, check the following:

1. Confirm that the file extension matches the actual file type.
2. If `~/.config/incoming/settings.json` exists, confirm that it contains all
   required settings.
3. Confirm that the configured input and output paths are readable and
   writable.
4. Confirm that `magick`, `HandBrakeCLI`, and `7z` are available on `PATH` for
   the corresponding operations.
5. Install an `unrar` executable separately before processing RAR archives.

## Development

The Homebrew Formula builds the upstream C program from its `src` directory:

```sh
git clone https://github.com/week-end-manufacture/incoming.git
cd incoming/src
make
./incoming --version
```

This repository contains the Formula definition in
[`Formula/incoming.rb`](./Formula/incoming.rb). The Formula's test checks
`incoming --version`, then processes a small folder with the default settings
and checks the copied file and the converted image. GitHub Actions audits the Formula, installs it from
source on macOS and on Linux (x86_64 and arm64), and runs that test on every push and pull request. Actions are
pinned to commit SHAs, and Dependabot proposes updates to `develop` monthly.

## License

The upstream project and this Formula are distributed under the [MIT
License](./LICENSE).
