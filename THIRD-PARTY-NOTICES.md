# Third-party notices

NupkgTools itself is licensed under the MIT License (see `LICENSE`). It uses the components below, which keep their own licenses.

| Component | Used by | License | Copyright holder |
|---|---|---|---|
| NuGet.Versioning 6.11.1 | NupkgTools.Core (version comparison) | Apache-2.0 | Microsoft Corporation |
| .NET runtime and libraries (incl. WPF for the desktop app) | Bundled inside the self-contained `.exe` files produced by `publish.ps1`; not bundled with `-FrameworkDependent` | MIT | .NET Foundation and contributors |
| NuGet.Protocol 6.11.1, NuGet.Configuration 6.11.1 | Archived tool `archive\NupkgReport` only | Apache-2.0 | Microsoft Corporation |

- Apache License 2.0 text: https://www.apache.org/licenses/LICENSE-2.0
- MIT License text for the .NET runtime: https://github.com/dotnet/runtime/blob/main/LICENSE.TXT
- License of each NuGet package: https://licenses.nuget.org/Apache-2.0

If you redistribute the self-contained executables, keep this file and `LICENSE` with them.
