# NupkgTools: step-by-step instructions

By Sarder Tanvir Ahmed. This file explains, one click and one keystroke at a time, how to use every part of the project. For the short overview see `README.md`.

## Contents

1. [What this does, in plain words](#1-what-this-does-in-plain-words)
2. [Cheat sheet](#2-cheat-sheet)
3. [Before you start: what you need](#3-before-you-start-what-you-need)
4. [The desktop app (GUI), step by step](#4-the-desktop-app-gui-step-by-step)
5. [The command line tool (CLI), step by step](#5-the-command-line-tool-cli-step-by-step)
6. [Reading the results](#6-reading-the-results)
7. [Opening and running it in Visual Studio](#7-opening-and-running-it-in-visual-studio)
8. [Building from source without Visual Studio](#8-building-from-source-without-visual-studio)
9. [Making the shareable .exe files (publish.ps1)](#9-making-the-shareable-exe-files-publishps1)
10. [Signing the .exe files (optional)](#10-signing-the-exe-files-optional)
11. [The archived old tools](#11-the-archived-old-tools)
12. [Troubleshooting](#12-troubleshooting)
13. [Privacy and safety: what it does and does not touch](#13-privacy-and-safety-what-it-does-and-does-not-touch)
14. [Glossary](#14-glossary)

---

## 1. What this does, in plain words

Some deployments are delivered as a **zip file renamed to `.nupkg`**. Inside is a finished, published .NET web site (for example `tsa.cms.app.20261119.1.24thnovember.nupkg`, which contains a folder `wwwroot` with the site's DLLs and a file named `Salvos.Web.deps.json`).

That `deps.json` file is the app's own list of every NuGet package it uses. NupkgTools reads it and does two jobs:

| Job | You give it | You get |
|---|---|---|
| **Report** | **One** package | A complete list of every NuGet package in the app, with versions |
| **Compare** | **Two** packages: an old release and a new release | What changed between them: upgraded, downgraded, added and removed packages, runtime change, file changes, and warnings |

It comes in two forms that give identical results because they share the same engine:

- **The desktop app** (a normal window). Easiest. Section 4.
- **The command line tool** (type a command). Good for repeating the same job or automating it. Section 5.

---

## 2. Cheat sheet

Run these from the project folder (the one containing `NupkgTools.sln`). Replace the file paths with yours.

**Desktop app**

```
dist\NupkgTools-Desktop\NupkgTools.exe
```
Double-click it. Pick file(s), click **Analyze**.

**Report on one package, as readable plain text, saved to a file**

```
dist\NupkgTools-Cli\nupkgtools.exe report "C:\pkgs\app.nupkg" --format txt --outdir reports\app
```

**Compare an old and a new release, short version, saved to a file**

```
dist\NupkgTools-Cli\nupkgtools.exe compare "C:\pkgs\old.nupkg" "C:\pkgs\new.nupkg" --format md --level summary --outdir reports\compare
```

**Rebuild everything and make fresh .exe files**

```
.\publish.ps1
```

---

## 3. Before you start: what you need

| You want to... | You need |
|---|---|
| Run the finished `.exe` files from `dist\` | Windows 10 or 11 (64-bit). **Nothing else**: no .NET install, no Visual Studio. |
| Run `.exe` files built with `-FrameworkDependent` | Windows plus the **.NET 8 Desktop Runtime** installed |
| Build from source or use Visual Studio | The **.NET SDK 8 or newer** (the desktop app also needs Windows). To check, open a terminal and type `dotnet --version`. If it prints a number, you have one. |
| Use Visual Studio | Visual Studio 2022 with the **".NET desktop development"** workload installed |
| Have something to analyze | One or two published-app `.nupkg` files |

**How to tell if your `.nupkg` is the right kind.** The right kind is a zip that contains a file ending in `.deps.json` and has **no** `.nuspec` file at its top level. If you rename a copy to `.zip` and open it, you should see a `wwwroot` folder (or similar) full of `.dll` files. A normal NuGet library package (it has a `.nuspec` at the top) is the wrong kind: the tool will refuse it with a clear message (see Troubleshooting).

**Where do the finished `.exe` files live?** In `dist\`:

```
dist\NupkgTools-Desktop\NupkgTools.exe     the window app
dist\NupkgTools-Cli\nupkgtools.exe         the command line tool
```
If `dist\` does not exist (or is stale), create it by running `.\publish.ps1` (section 9).

---

## 4. The desktop app (GUI), step by step

### 4.1 Start it

1. Open File Explorer and go to `dist\NupkgTools-Desktop\`.
2. Double-click **`NupkgTools.exe`**.
3. The first start can take a few extra seconds, because the standalone exe unpacks some of its own files into a temporary folder. Later starts are faster.
4. If Windows shows a blue **"Windows protected your PC"** box: the exe is not digitally signed yet. Click **More info**, then **Run anyway**. (Signing is covered in section 10.)

### 4.2 What you see

The window, from top to bottom:

| Area | What it is |
|---|---|
| Grey text at the top | A reminder of how it works |
| **Package A (old / only one):** box + **Browse...** | The first package. For a plain report, this is your only package. For a comparison, this is the **old** release. |
| **Package B (new, optional):** box + **Browse...** | The second package. Leave it **empty** for a plain report. For a comparison, this is the **new** release. |
| **Format:** drop-down | How the result is written (see 4.3) |
| **Summary only (shorter)** tick box | Gives a shorter result |
| **Analyze** button | Does the work |
| **Save as...** and **Copy** buttons | Greyed out until a result exists |
| Big text area | Shows the result |
| Bottom strip | Status message on the left, a moving bar while working, "v1.0.0 by Sarder Tanvir Ahmed" and an **About** button on the right |

### 4.3 Pick the format

The **Format** drop-down has three choices:

| Choice | What you get | Choose it when |
|---|---|---|
| **Markdown (.md)** | Text with tables drawn with `|` and `-` characters. It renders as nice tables in Markdown viewers (VS Code, GitHub) and is still readable as raw text. | You will view it in a Markdown viewer |
| **Plain text (.txt)** | The same content with no Markdown symbols. This is the **default**. | You just want to read it in Notepad or paste it into an email |
| **JSON (.json)** | Complete machine-readable data. Nothing is shortened. | You want to process it with another program or keep every detail |

**Summary only** shortens Markdown and Plain text (it has no effect on JSON, which is always complete). In a comparison it keeps the side-by-side table, the "Things to look at first" warnings, the summary counts, and the list of major version upgrades, and drops the long tables.

### 4.4 Task A: report on ONE package

1. Click the **Browse...** button next to **Package A**.
2. In the file dialog, find your `.nupkg` and click **Open**. Its full path appears in the box.
   - **Or**: drag the `.nupkg` file from File Explorer and drop it onto the Package A box.
   - **Or**: paste the path into the box (quotes around the path are fine, they are removed automatically).
3. Make sure the **Package B** box is **empty**.
4. Choose a **Format**. Optionally tick **Summary only**.
5. Click **Analyze** (or press **Enter**).
6. Watch the bottom strip. Large files (hundreds of MB) take a few seconds because the whole file is read once to compute its fingerprint. The moving bar means it is working. There is no cancel button; just wait.
7. When it finishes, the text appears in the big area and the status says `Done in N.Ns. Suggested file name: ...`.
8. To keep the result, click **Save as...**, pick a folder (for example the project's `reports\` folder), accept or edit the suggested file name, click **Save**. The status shows `Saved <path>`.
9. To paste it somewhere instead, click **Copy**, then paste (Ctrl+V) into an email, chat or document.

### 4.5 Task B: COMPARE two releases

1. Click **Browse...** next to **Package A** and choose the **OLD** release.
2. Click **Browse...** next to **Package B** and choose the **NEW** release.
   - **Order matters.** A is "before", B is "after". If you swap them, upgrades will show up as downgrades.
   - **Shortcut:** select **both** `.nupkg` files in File Explorer (hold Ctrl and click each), drag them together, and drop them onto the **Package A** box. The app puts the **older file** (by "date modified") in A and the newer one in B. Check the two boxes afterwards, because "date modified" is only a guess.
3. Choose a **Format**. For a first look at a big difference, tick **Summary only**.
4. Click **Analyze**. Reading two large packages takes longer, so be patient.
5. Read the result from the top. The most useful part is the section called **"Things to look at first"** (see section 6).
6. **Save as...** or **Copy** as in 4.4.

### 4.6 About button

Click **About** (bottom right) to see the product name, version, author, copyright and license line.

### 4.7 If something goes wrong in the window

| What you see | Meaning and fix |
|---|---|
| Status says "Pick package A first." | The Package A box is empty. Choose a file. |
| A pop-up titled **"Could not analyze"** | The message in the pop-up says why. Common ones are in section 12. Click OK and fix the path or pick another file. |
| Pop-up says the file has a root `.nuspec` | This is a standard NuGet library package, not a published web app. This tool cannot read it. |
| Pop-up says no `*.deps.json` found | The zip does not contain the file this tool needs. |
| Pop-up titled **"Could not save"** | Windows would not let you write there (read-only folder, file open elsewhere). Save somewhere else. |

---

## 5. The command line tool (CLI), step by step

### 5.1 Open a terminal in the right folder

1. Open File Explorer and go to the project folder (the one with `NupkgTools.sln` in it).
2. Click in the address bar at the top, type `powershell`, press **Enter**. A blue PowerShell window opens already pointing at that folder.
3. All commands below are typed there.

(Other way: open PowerShell and use `cd` to move there, for example `cd "C:\Users\you\source\repos\Nuget package - package list report"`. Quote paths that contain spaces.)

### 5.2 Check that it works

```
dist\NupkgTools-Cli\nupkgtools.exe --version
```
Expected output (two lines):
```
NupkgTools v1.0.0 by Sarder Tanvir Ahmed
Copyright © 2026 Sarder Tanvir Ahmed. Licensed under the MIT License.
```
If your console shows a plain `c` instead of `©`, that is only the console's font or code page. The files it writes contain the correct symbol.

For the full help text:
```
dist\NupkgTools-Cli\nupkgtools.exe --help
```

**Shortcut for typing:** the command is long. You can add `dist\NupkgTools-Cli` to your PATH, or copy `nupkgtools.exe` to a folder that is already on your PATH. After that you can type just `nupkgtools`. The examples below use the full path so they work with no setup.

### 5.3 The two commands

```
nupkgtools report  <one.nupkg>               [options]
nupkgtools compare <old.nupkg> <new.nupkg>   [options]
```

- `report` needs exactly **1** package file.
- `compare` needs exactly **2** package files, **old first, new second**.
- Put quotes around any path containing spaces: `"C:\My Folder\app.nupkg"`.

### 5.4 All options

Options go **after** the file names. Each option that takes a value must be followed by that value.

| Option | Values | Default | What it does |
|---|---|---|---|
| `--format` | `md`, `txt`, `json` | `md` | `md` = Markdown tables, `txt` = plain text, `json` = complete data |
| `--level` | `full`, `summary` | `full` | `summary` = short version. Ignored for `json` (always complete). |
| `--outdir` | a folder path | (none) | Writes the result into that folder, creating the folder if needed. The file name is chosen for you (see below). |
| `--out` | a file path | (none) | Writes the result to exactly this file. If you give both `--out` and `--outdir`, `--out` wins. |
| `--label-a` | any text | file name without extension | Overrides the name shown for the first package |
| `--label-b` | any text | file name without extension | Overrides the name shown for the second package |
| `--version`, `-v`, `version` | (none) | | Prints the name, version and copyright, then stops |
| `--help`, `-h`, `help` | (none) | | Prints the help text |

**Where the output goes**

- With **neither** `--out` nor `--outdir`: the result is printed in the terminal window.
- With `--outdir`: the file is named for you:
  - report: `<package-name>.report.<md|txt|json>`
  - compare: `<old-name>__vs__<new-name>.compare.<md|txt|json>`
- When a file is written, the tool prints `wrote <path>` so you can see where it went.

**Gotcha: misspelled options are not rejected.** The tool treats anything it does not recognise as a file name. If you type `--fromat md`, it counts `--fromat` and `md` as extra files and stops with the error `'report' needs 1 package file(s), got 3`. If you see that message, look for a typo in an option name.

### 5.5 Task A: report on one package

**Print it in the terminal (plain text, short):**
```
dist\NupkgTools-Cli\nupkgtools.exe report "C:\pkgs\app.nupkg" --format txt --level summary
```

**Save a full readable report into a folder:**
```
dist\NupkgTools-Cli\nupkgtools.exe report "C:\pkgs\app.nupkg" --format md --outdir reports\app
```
This creates `reports\app\app.report.md`.

**Save the complete data as JSON:**
```
dist\NupkgTools-Cli\nupkgtools.exe report "C:\pkgs\app.nupkg" --format json --outdir reports\app
```
This creates `reports\app\app.report.json`.

**Make both files in one go** (run the command twice, once per format; the second run adds a second file to the same folder):
```
dist\NupkgTools-Cli\nupkgtools.exe report "C:\pkgs\app.nupkg" --format md   --outdir reports\app
dist\NupkgTools-Cli\nupkgtools.exe report "C:\pkgs\app.nupkg" --format json --outdir reports\app
```

### 5.6 Task B: compare two releases

**A first look: short, in the terminal:**
```
dist\NupkgTools-Cli\nupkgtools.exe compare "C:\pkgs\old.nupkg" "C:\pkgs\new.nupkg" --format txt --level summary
```

**Save the full comparison:**
```
dist\NupkgTools-Cli\nupkgtools.exe compare "C:\pkgs\old.nupkg" "C:\pkgs\new.nupkg" --format md --outdir reports\compare
```
This creates `reports\compare\old__vs__new.compare.md`.

**Give the packages friendlier names in the report:**
```
dist\NupkgTools-Cli\nupkgtools.exe compare "C:\pkgs\a.nupkg" "C:\pkgs\b.nupkg" --label-a "18 November" --label-b "24 November" --format txt --outdir reports\compare
```
The labels also become part of the saved file name, so avoid characters Windows does not allow in file names (`\ / : * ? " < > |`).

**Save to one exact file name:**
```
dist\NupkgTools-Cli\nupkgtools.exe compare "C:\pkgs\old.nupkg" "C:\pkgs\new.nupkg" --format txt --out C:\temp\diff.txt
```
(`--out` does not create missing folders. The folder `C:\temp` must already exist. `--outdir` does create its folder.)

### 5.7 Using it in scripts

The tool reports success or failure with an exit code:

| Exit code | Meaning |
|---|---|
| `0` | It worked |
| `1` | You typed the command wrongly (wrong number of files, unknown format, missing value) |
| `2` | A problem with a file: not found, not readable, wrong kind of package |

Error messages go to the error stream, so redirecting normal output to a file (`> out.txt`) will not capture them. In PowerShell you can check the result of the last command with `$LASTEXITCODE`.

### 5.8 Running the CLI from source instead of the .exe

If you have the .NET SDK and have built the solution (section 8), you can run without the published exe:

```
dotnet src\NupkgTools.Cli\bin\Release\net8.0\nupkgtools.dll report "C:\pkgs\app.nupkg" --format txt
```
or build and run in one step:
```
dotnet run --project src\NupkgTools.Cli -c Release -- report "C:\pkgs\app.nupkg" --format txt
```
(The `--` separates dotnet's own options from the tool's options.)

---

## 6. Reading the results

### 6.1 A single-package report

Sections, in order:

| Section | What it tells you |
|---|---|
| Header lines | Generation time, the SHA256 fingerprint of the file (two identical files always have identical fingerprints), the .NET runtime the app targets, number of files and DLLs, number of NuGet packages and how many are **direct**, and the name(s) of the `deps.json` file(s) read |
| **Own projects** | The app's own projects (for example `Salvos.Web`, `Salvos.Domain`). These are your code, not NuGet packages. They are **not** counted in the package totals. |
| **Direct packages** | Packages the app's own projects reference directly |
| **All packages** | Every NuGet package, with version, a **Direct** marker, and **Required by** (which other packages need it; the first 3, then "+N more") |
| Footer | The tool name, version and author |

Summary mode shows only the header, own projects and direct packages.

### 6.2 A comparison report

Sections, in order:

| Section | What it tells you |
|---|---|
| **Side by side** | Old and new next to each other: label, fingerprint, runtime target, file count, DLL count, package count |
| **Things to look at first** | The most important part. A short list of warnings (see below). |
| **Summary** | Counts: unchanged, upgraded (and how many were major), downgraded, added, removed, plus file counts |
| **Major version upgrades** (summary mode) | Only the biggest-risk upgrades |
| **Upgraded packages** | Each with before and after versions and the kind of change |
| **Downgraded packages** | Packages that went to an **older** version (unusual, worth a look) |
| **Added / Removed packages** | New and vanished packages |
| **Own project references** | Your own projects that appeared, disappeared or changed version |
| **File changes** | Files added, removed, or changed size, by name and size. Language-resource files (`*.resources.dll`) are counted but not listed in the text reports; they are in the JSON. Long lists stop at 150 rows with a note. |
| **Full package lists (side by side)** | Every package with its old and new version and a status (`upgraded`, `DOWNGRADED`, `added`, `removed`, or blank if unchanged) |

**The "Things to look at first" warnings**

| Warning | Why it matters |
|---|---|
| Runtime target changed (for example `v8.0 -> v10.0`) | A new .NET version underneath everything. Big, risky change. |
| N package(s) with a MAJOR version change | A major version change (for example 6.x to 10.x) is allowed to break things. These are the first suspects when something stops working. |
| N package(s) DOWNGRADED | Went backwards. Often a sign of a mismatch. |
| N package(s) removed / added | Things that disappeared or arrived. A removed package that code still needs causes failures. |
| N own project reference(s) changed | The app's own structure changed |
| "No differences found..." | The two files are the same as far as packages and file sizes go |

**Kinds of change in the tables**

| Label | Meaning (given version `1.2.3`) |
|---|---|
| MAJOR | The first number changed (`1.x.x` to `2.x.x`) |
| MINOR | The second number changed (`1.2.x` to `1.3.x`) |
| PATCH | The third number changed (`1.2.3` to `1.2.4`) |
| OTHER | Only something smaller changed (a fourth number such as `1.2.3` to `1.2.3.105`, or a pre-release label) |

### 6.3 What the tool cannot tell you

- **It shows what changed, not what broke.** A major upgrade is a warning sign, not proof of a problem.
- **Your own code is a black box.** It can show that `Salvos.Web.dll` changed size, but not what changed inside.
- **File changes are detected by size only.** A rebuilt DLL that happens to be exactly the same size looks unchanged.
- **Package versions are what `deps.json` recorded at publish time.** The tool never looks anything up online.
- **No license, vulnerability or "is this package deprecated" information.**

### 6.4 The JSON files

Use JSON when you want every detail or want another program to read the result.

**Report JSON** (`*.report.json`):
```
Meta     Tool, Version, Author, GeneratedUtc
Package  Label, Path, Sha256, RuntimeTarget, TotalFiles, DllCount,
         DepsFiles[], Projects[], Packages[ {Id, Version, Direct, RequiredBy[]} ]
```

**Comparison JSON** (`*.compare.json`):
```
Meta     Tool, Version, Author, GeneratedUtc
Before   (a full Package block, as above, for the old release)
After    (a full Package block for the new release)
Diff     Summary         the counts
         Flags[]         the "Things to look at first" lines
         RuntimeTargetChanged   true / false
         Upgraded[]      {Id, Before, After, Kind}
         Downgraded[]    {Id, Before, After, Kind}
         Added[]         {Id, Version}
         Removed[]       {Id, Version}
         Projects[]      {Id, Before, After}
         Files           Added[] {Path, Size}, Removed[] {Path, Size}, SizeChanged[] {Path, Before, After}
```
The JSON files are complete: nothing is cut off and the language-resource files are included.

---

## 7. Opening and running it in Visual Studio

Menu names can differ slightly between Visual Studio versions, but the steps are the same idea.

### 7.1 Open the solution

1. Start Visual Studio 2022.
2. On the start window choose **Open a project or solution**.
3. Browse to the project folder and open **`NupkgTools.sln`**.
4. If Visual Studio says a workload is missing, accept the offer to install **.NET desktop development**.
5. Open **Solution Explorer** (View menu, **Solution Explorer**). You will see three projects:

| Project | What it is |
|---|---|
| `NupkgTools.Core` | The shared engine: reading packages, comparing, writing reports |
| `NupkgTools.Cli` | The command line tool |
| `NupkgTools.Desktop` | The desktop app (window) |

### 7.2 Run the desktop app

1. In Solution Explorer, right-click **`NupkgTools.Desktop`** and choose **Set as Startup Project** (its name turns bold).
2. Press **F5** (run with debugging) or **Ctrl+F5** (run without debugging).
3. The window opens. Use it as in section 4.

### 7.3 Run the CLI from Visual Studio

1. Right-click **`NupkgTools.Cli`** and choose **Set as Startup Project**.
2. Right-click it again and choose **Properties**, then open the **Debug** section and its **launch profiles** (in newer versions: "Open debug launch profiles UI").
3. In **Command line arguments**, type the arguments exactly as you would after the exe name, for example:
   ```
   compare "C:\pkgs\old.nupkg" "C:\pkgs\new.nupkg" --format txt --level summary
   ```
4. Press **Ctrl+F5**. A console window opens, shows the result, and waits for a key press.

### 7.4 Rebuild

Menu **Build**, **Rebuild Solution**. Build errors appear in the **Error List** window. A good build ends with `Build succeeded` and no errors.

### 7.5 Where the code is

| To change... | Open... |
|---|---|
| How a package is read (deps.json parsing) | `src\NupkgTools.Core\ArchiveReader.cs` |
| How two releases are compared and the warning rules | `src\NupkgTools.Core\Comparer.cs` |
| The wording and layout of the reports | `src\NupkgTools.Core\Render.cs` |
| Author name, copyright text shown in the app and reports | `src\NupkgTools.Core\Branding.cs` |
| Author name, version and copyright in the exe properties | `Directory.Build.props` (project folder root) |
| The window layout | `src\NupkgTools.Desktop\MainWindow.xaml` (what it looks like) and `MainWindow.xaml.cs` (what the buttons do) |
| Command line options and help text | `src\NupkgTools.Cli\Program.cs` |

---

## 8. Building from source without Visual Studio

You need the .NET SDK 8 or newer (`dotnet --version` should print a number).

1. Open a terminal in the project folder (see 5.1).
2. Build everything:
   ```
   dotnet build NupkgTools.sln -c Release
   ```
   A good result ends with `Build succeeded.` and `0 Error(s)`.
3. The built programs appear here (these need the .NET runtime installed to run):
   ```
   src\NupkgTools.Desktop\bin\Release\net8.0-windows\NupkgTools.exe
   src\NupkgTools.Cli\bin\Release\net8.0\nupkgtools.dll        (run with: dotnet <that file> ...)
   ```
4. These are **not** the standalone files to hand to other people. For those, use section 9.

To remove build leftovers, delete the `bin` and `obj` folders inside each project. They are recreated on the next build and are safe to delete.

---

## 9. Making the shareable .exe files (publish.ps1)

`publish.ps1` builds two standalone `.exe` files into `dist\`. Run it whenever you change the code or the author/version details and want fresh files.

### 9.1 Run it

1. Open PowerShell in the project folder (see 5.1).
2. Type:
   ```
   .\publish.ps1
   ```
3. Wait a couple of minutes. You will see `BUILT <folder>` twice, then `Done.`
4. Results:
   ```
   dist\NupkgTools-Desktop\NupkgTools.exe       (about 154 MB)
   dist\NupkgTools-Desktop\LICENSE
   dist\NupkgTools-Desktop\THIRD-PARTY-NOTICES.md

   dist\NupkgTools-Cli\nupkgtools.exe           (about 64 MB)
   dist\NupkgTools-Cli\LICENSE
   dist\NupkgTools-Cli\THIRD-PARTY-NOTICES.md
   ```
5. Give people the **whole folder** (not just the `.exe`), because the MIT license asks that the license text travels with copies.

**If PowerShell says "running scripts is disabled on this system":** run it this way instead (this affects only this one run):
```
powershell -ExecutionPolicy Bypass -File .\publish.ps1
```

### 9.2 Options

| Command | Result |
|---|---|
| `.\publish.ps1` | Standalone files that need nothing installed on the other computer (big) |
| `.\publish.ps1 -FrameworkDependent` | Much smaller files, but the other computer must have the **.NET 8 Desktop Runtime** installed |
| `.\publish.ps1 -Sign -Thumbprint <value>` | Also digitally signs the exes (section 10) |
| `.\publish.ps1 -Sign -PfxPath <file.pfx>` | Same, using a certificate file (section 10) |
| `-TimestampUrl <address>` | Which timestamp server to use when signing |

`dist\` is rebuilt from scratch on every run. Anything you put in there by hand is deleted.

### 9.3 What the standalone exe does on first launch

The big `.exe` unpacks some helper files into a temporary folder the first time it starts, so the first launch is slower. Some antivirus programs are cautious about unsigned single-file programs. Signing (section 10) and keeping the exe inside its folder with the license files both help.

---

## 10. Signing the .exe files (optional)

### 10.1 What signing does, and what it does not

- **Branding** (your name in the file's properties, the About box, the report footers) is just text. Anyone could edit it.
- A **digital signature** is proof, tied to a certificate, that the exe came from you and has not been altered. With a trusted certificate, Windows shows your name as the **verified publisher** and the blue "Windows protected your PC" box is much less likely to appear.
- Signing **needs a code-signing certificate**. This project cannot create a trusted one for you.
  - A certificate from a certificate authority, or from a cloud signing service, is trusted everywhere. This usually costs money and involves identity checks.
  - A **self-signed** certificate (one you make yourself) is trusted **only on computers where you install it**. Everywhere else Windows reports the signature as untrusted.
- The name Windows shows as publisher comes from the **certificate**, not from this project.

### 10.2 Find a certificate you already have installed

In PowerShell:
```
Get-ChildItem Cert:\CurrentUser\My -CodeSigningCert | Format-List Subject, Thumbprint, NotAfter
```
This lists code-signing certificates in your Windows certificate store. The **Thumbprint** is a long string of letters and digits. Copy it (spaces are ignored).

### 10.3 Sign using an installed certificate

```
.\publish.ps1 -Sign -Thumbprint 0123456789ABCDEF0123456789ABCDEF01234567
```

### 10.4 Sign using a certificate file (.pfx)

```
.\publish.ps1 -Sign -PfxPath C:\certs\me.pfx
```
It asks for the file's password (you type it; it is not shown). Keep `.pfx` files and passwords **outside** this project folder. Never share them.

### 10.5 Check that signing worked

```
Get-AuthenticodeSignature .\dist\NupkgTools-Desktop\NupkgTools.exe | Format-List Status, StatusMessage, SignerCertificate
```

| Status | Meaning |
|---|---|
| `Valid` | Signed and trusted on this computer. |
| `UnknownError` (with a signer shown) | Signed, but this computer does not trust the certificate. Normal for a self-signed certificate. |
| `NotSigned` | No signature (the default when you do not use `-Sign`). |

You can also right-click the `.exe`, choose **Properties**, and look for a **Digital Signatures** tab. It only appears on signed files.

### 10.6 The timestamp

When signing, the script asks a timestamp server (`http://timestamp.digicert.com` by default) to record the time. This keeps the signature valid after the certificate itself expires. It sends only a fingerprint of the file, not the file. To use another server: `-TimestampUrl <address>`. To skip it: `-TimestampUrl ''` (the signature will stop being trusted once the certificate expires).

---

## 11. The archived old tools

The folder `archive\` holds the two original single-purpose tools. They are kept for reference and still build and run. The only reason to use them is that **`NupkgReport` can also read standard NuGet library packages** (the kind with a `.nuspec`), which the new tool refuses. Their own manual is `archive\README.md`.

Their `bin` and `obj` folders were removed, so build first. From the project folder:

**Old report tool (also reads standard NuGet packages):**
```
dotnet build archive\NupkgReport -c Release
dotnet archive\NupkgReport\bin\Release\net8.0\nupkgreport.dll "C:\pkgs\app.nupkg" --format md --outdir reports\app
```
Extra options only this tool has: `id@version` instead of a file name (for example `Newtonsoft.Json@13.0.3`), `--tfm net8.0` (one target framework only), `--offline` (use only already-downloaded packages). In that standard-package mode it **does contact NuGet feeds** to resolve dependencies, unless you pass `--offline`.

**Old compare tool:**
```
dotnet build archive\NupkgCompare -c Release
dotnet archive\NupkgCompare\bin\Release\net8.0\nupkgcompare.dll "C:\pkgs\old.nupkg" "C:\pkgs\new.nupkg" --format md --outdir reports\compare
```

These old tools have no plain-text format, no summary level, and no author footer, and their JSON layout differs slightly from the new tool's.

---

## 12. Troubleshooting

| Symptom | Likely cause | What to do |
|---|---|---|
| **"Windows protected your PC"** when starting the exe | The exe is unsigned | Click **More info**, then **Run anyway**. Or sign it (section 10). |
| Antivirus quarantines the exe | Unsigned single-file program | Restore it and add an exception, or sign it. Make sure you built it yourself from this project. |
| `error: File not found: ...` | Wrong path, or a typo | Check the path. Quote paths with spaces. In File Explorer, Shift+right-click a file, **Copy as path**, then paste. |
| `... has a root .nuspec, so it is a standard NuGet package...` | You gave it a normal NuGet library, not a published web app | Use a published-app `.nupkg`, or use the archived `NupkgReport` (section 11). |
| `... contains no *.deps.json file...` | The zip has no dependency list | This tool cannot read it. The app may have been published without a `deps.json`. |
| `'report' needs 1 package file(s), got 3` (or similar count) | Wrong number of files, **or a misspelled option** | Count your files. Check option spelling (`--format`, `--level`, `--outdir`). |
| `unknown format 'x' (use md, txt or json)` | Typo in `--format` | Use `md`, `txt` or `json`. |
| `an option is missing its value` | An option at the end with nothing after it, such as `--outdir` | Add the value. |
| Upgrades appear as **downgrades** in a comparison | Old and new were swapped | Put the **old** release first (CLI) or in **Package A** (GUI). |
| `.\publish.ps1 cannot be loaded because running scripts is disabled` | PowerShell script policy | `powershell -ExecutionPolicy Bypass -File .\publish.ps1` |
| `dotnet` is not recognised | .NET SDK not installed or not on PATH | Install the .NET SDK 8 or newer, then open a **new** terminal. |
| The standalone exe will not start on another computer | That computer is not 64-bit Windows 10/11, or you published with `-FrameworkDependent` and it lacks the runtime | Use 64-bit Windows 10/11, or install the .NET 8 Desktop Runtime, or republish without `-FrameworkDependent`. |
| Build error mentioning a missing Windows desktop component | Building the desktop app on a machine without the Windows desktop SDK parts | Install the Visual Studio **.NET desktop development** workload, or build only the CLI: `dotnet build src\NupkgTools.Cli -c Release`. |
| The GUI seems frozen for a while | It is reading a very large file (the window stays responsive; the moving bar is shown) | Wait. Time grows with file size. |
| A `c` shows instead of `©` in the terminal | The console font or code page | Harmless. The saved files contain the correct symbol. |
| `Signed but not trusted on this machine (UnknownError)` after `-Sign` | Self-signed certificate | Expected (section 10.1). |

---

## 13. Privacy and safety: what it does and does not touch

- **What the tool reads:** the `*.deps.json` file(s) inside the package, plus the **names and sizes** of the files in the package.
- **What it never opens:** any other file's contents. It does not read `appsettings*.json`, configuration files, source code or DLL contents. (This is why it never exposes passwords or connection strings stored in configuration files.)
- **Network use:** the new tool (desktop and CLI) makes **no network connections**. The only network use in the whole project is (a) the optional timestamp request when signing (a file fingerprint only), and (b) the archived `NupkgReport` in its standard-package mode, which contacts NuGet feeds unless `--offline` is used.
- **Your packages are never modified.** Files are opened read-only.
- **Reports contain information about the package**: its name, the fingerprint, package names and versions, and file names. Treat reports about a customer's deployment with the same care as the deployment itself before sharing them.
- Keep certificates (`.pfx`) and their passwords out of the project folder and out of source control.

---

## 14. Glossary

| Term | Meaning |
|---|---|
| **`.nupkg`** | Normally a NuGet library package. Here it is a zip file that contains a complete **published** web app. |
| **Published app** | A web app compiled and packaged into the folder that is actually deployed to a server. |
| **`deps.json`** | A file next to the app (for example `Salvos.Web.deps.json`) listing every library the app uses and their versions. This is what the tool reads. |
| **NuGet package** | A library downloaded from NuGet (for example `Newtonsoft.Json`). |
| **Direct package** | A package the app's own projects ask for by name. |
| **Transitive package** | A package pulled in only because another package needs it. |
| **Own project** | A project that is part of the app itself (such as `Salvos.Domain`), not a downloaded package. |
| **Runtime target** | The .NET version the app runs on (for example `.NETCoreApp,Version=v10.0` means .NET 10). |
| **Major / minor / patch** | The three numbers of a version, `major.minor.patch`. A change in the first number is allowed to break things. |
| **SHA256 fingerprint** | A long code computed from a file's contents. Different content gives a different code, so it identifies the exact file. |
| **CLI** | Command line interface: you type commands. |
| **GUI** | Graphical user interface: a window with buttons. |
| **Self-contained** | An exe that carries everything it needs, so the computer needs no .NET installed. |
| **Code signing** | Attaching a certificate-backed signature to an exe so Windows can tell who published it and that it was not changed. |
