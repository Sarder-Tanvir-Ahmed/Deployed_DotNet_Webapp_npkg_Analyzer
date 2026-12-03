# NupkgTools

**By Sarder Tanvir Ahmed** · v1.0.0 · Copyright © 2026 Sarder Tanvir Ahmed · [MIT License](LICENSE)

Reads **published .NET web apps zipped with a `.nupkg` extension** (e.g. `tsa.cms.app.20261119.1.24thnovember.nupkg`, containing `wwwroot/<Project>.Web.deps.json`) and:

- **Report**: lists every NuGet package the app ships with (version, direct or transitive, who requires it).
- **Compare**: takes an old and a new release and shows what changed (packages up/downgraded/added/removed, runtime change, major-version jumps, file changes).

Only `*.deps.json` and the archive's file names and sizes are read. No other file contents are ever opened.

> **New to this? Read [`INSTRUCTIONS.md`](INSTRUCTIONS.md)**: a step-by-step manual for the desktop app, the command line, Visual Studio, building, publishing and signing, with troubleshooting. This README is the short overview.

## Three ways to use it

| | What | Start it |
|---|---|---|
| **Desktop app** | Window: pick/drag files, click Analyze, save or copy the result | `dist\NupkgTools-Desktop\NupkgTools.exe` |
| **Command line** | Same engine, scriptable, zero tokens when automated | `dist\NupkgTools-Cli\nupkgtools.exe` |
| **Visual Studio** | Open `NupkgTools.sln`, set `NupkgTools.Desktop` as startup project, F5 | |

Everything below the UI is shared (`NupkgTools.Core`), so the app and the CLI always give identical results.

## Desktop app

1. Pick **Package A** (the old release, or the only package for a plain report).
2. Optionally pick **Package B** (the new release). Leave empty for a single-package report.
3. Choose a format (Markdown / Plain text / JSON) and tick **Summary only** for a short version.
4. **Analyze**, then **Save as...** or **Copy**.

Tip: drag two `.nupkg` files onto the Package A box to fill both boxes (older file first, by modified date).

## Command line

```
nupkgtools report  <app.nupkg>                  [options]
nupkgtools compare <before.nupkg> <after.nupkg> [options]
```

| Option | Meaning |
|---|---|
| `--format md\|txt\|json` | Output format (default `md`; `txt` is plain text with no Markdown symbols) |
| `--level full\|summary` | `summary` = flags, counts and major upgrades only (JSON is always full) |
| `--outdir <folder>` | Write `<name>.report.<ext>` or `<before>__vs__<after>.compare.<ext>` into the folder (created if missing) |
| `--out <file>` | Write to one exact file instead |
| `--label-a` / `--label-b` | Override the package labels (default: file names) |

Examples:

```
nupkgtools report  "C:\pkgs\app.nupkg" --format txt --outdir reports\app
nupkgtools compare "C:\pkgs\old.nupkg" "C:\pkgs\new.nupkg" --format md --level summary --outdir reports\compare
```

Exit codes: `0` ok, `1` bad arguments, `2` file or archive problem (message printed to stderr).

## What the compare report contains

1. **Side by side**: label, SHA256, runtime target, file, DLL and package counts for each release.
2. **Things to look at first**: runtime change, **major** version jumps, downgrades, packages added or removed, own-project reference changes.
3. **Summary** counts.
4. Package tables: upgraded (MAJOR / MINOR / PATCH / OTHER), downgraded, added, removed; changed own projects.
5. **File changes** by name and size (localization `*.resources.dll` counted but not listed in text output).
6. **Full package lists** for both releases side by side, with a status per package.

The JSON contains the same data with nothing truncated (`Before`, `After`, `Diff`).

## Build and publish

Requires the .NET SDK 8 or newer (Windows, for the desktop app).

```
dotnet build NupkgTools.sln -c Release      # build everything
.\publish.ps1                               # standalone .exe files into .\dist (no .NET needed to run them)
.\publish.ps1 -FrameworkDependent           # much smaller files, needs the .NET 8 Desktop Runtime installed
```

## Author, branding and signing

**Where the author's name appears**

| Where | How |
|---|---|
| exe properties (right-click, Properties, Details) | Company, Product, Copyright, Version, from `Directory.Build.props` |
| Desktop app | Window title, bottom-right "v1.0.0 by ..." text, and an **About** button |
| Command line | `nupkgtools --version`, and the `--help` header |
| Every report | Footer (md and txt) and a `Meta` block with Tool/Version/Author (JSON) |
| Source code | Copyright header on every `.cs` and `.xaml` file |

To change the name, version or copyright: edit `Directory.Build.props` (metadata and version) and `src\NupkgTools.Core\Branding.cs` (text shown in the app and reports), then rebuild. Source file headers are plain comments.

**Code signing (optional)**

Branding is just text; it can be edited by anyone. A *digital signature* is different: it proves the exe came from you and wasn't altered, and Windows shows you as the verified publisher. It needs a code-signing **certificate**. The name Windows displays comes from the certificate's subject, not from this project.

```
.\publish.ps1 -Sign -Thumbprint <thumbprint>    # certificate already installed in your Windows cert store
.\publish.ps1 -Sign -PfxPath C:\certs\me.pfx    # certificate in a .pfx file (you'll be asked for its password)
```

- Without `-Sign` nothing is signed (the default).
- A timestamp is added so signatures stay valid after the certificate expires (`-TimestampUrl` to change the server).
- A **self-signed** certificate works only on machines that trust it; everywhere else Windows reports it as untrusted. For files you share, you need a certificate from a certificate authority or a cloud signing service.
- Never commit a `.pfx` file or its password. `.gitignore` excludes `*.pfx`, `*.p12` and `*.snk` as a safety net, but keep certificates outside this folder anyway.

## License

Released under the **MIT License**: see [`LICENSE`](LICENSE). Anyone may use, copy, modify and distribute this software, provided the copyright notice and license text are kept with it.

Third-party components and their licenses (NuGet.Versioning is Apache-2.0; the .NET runtime bundled in the standalone exes is MIT) are listed in [`THIRD-PARTY-NOTICES.md`](THIRD-PARTY-NOTICES.md). If you hand out the exes, include both files.

## Folder layout

```
NupkgTools.sln
INSTRUCTIONS.md                    detailed step-by-step manual for every component
LICENSE                            MIT License
THIRD-PARTY-NOTICES.md             licenses of the components it uses
Directory.Build.props              author, copyright, version for all projects
README.md
publish.ps1                        builds the shareable exes into dist\ (optionally signs them)
src\
  NupkgTools.Core\                 shared engine: ArchiveReader, Comparer, Render, Analyzer
  NupkgTools.Cli\                  command line tool (nupkgtools.exe)
  NupkgTools.Desktop\              WPF desktop app (NupkgTools.exe)
reports\                           generated reports (kept out of the source folders)
  <package-name>\                  single-package reports
  compare\                         comparison reports
dist\                              publish output (generated, safe to delete)
archive\                           the original two single-purpose tools, kept for reference
  README.md                        their own (old) readme
  NupkgReport\                     single-package report, incl. standard .nuspec mode
  NupkgCompare\                    two-release compare
```

The old tools and their documentation live in [`archive\README.md`](archive/README.md). They still build on their own (`dotnet build archive\NupkgReport -c Release`).

## Known limits

- Published-app archives with `*.deps.json` only. A standard NuGet package (root `.nuspec`) is rejected with a clear message. The old `.nuspec`-walking mode only exists in `archive\NupkgReport` (see `archive\README.md`).
- File changes are detected by **size**, so a rebuilt DLL of identical size looks unchanged.
- The package list is what `deps.json` recorded at publish time. No license, vulnerability or deprecation data (the tool never contacts a feed).
- If an archive has several `*.deps.json` files they are merged, keeping the highest version per package.
- The desktop app has no automated UI tests; the engine is exercised through the CLI.

## Roadmap

1. Content-hash comparison (opt-in) to catch same-size rebuilds.
2. `csv` output.
3. Compare more than two releases in sequence (v1 vs v2 vs v3).
4. Config-key comparison (names only) for `appsettings*.json`, with secret guardrails.
5. Claude skill that runs the CLI and has Claude assess the flagged risks.
6. Visual Studio extension (VSIX) that simply launches the desktop app on the selected `.nupkg`.
7. Tests (`xunit`) with small fixture archives.
