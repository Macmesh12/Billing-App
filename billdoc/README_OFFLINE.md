Offline usage guide

BillDoc is a fully local Flutter application. It creates, edits, stores, and exports documents without a server.

Quick start (Flutter dev):

1. Add new dependencies and fetch:

```bash
cd billdoc
flutter pub get
```

2. The application stores settings and document counters locally. Documents and exported PDFs are written to the path selected in Settings.

```dart
// The UI creates documents and uses the local services under lib/services/.
// PDF files are generated with PdfService and saved to the configured export path.
```

Files are saved locally and can be backed up or shared manually between machines.

Windows release prerequisite

The Windows desktop build requires the Microsoft Visual C++ v14 Redistributable.
Without it, Windows may show errors saying that `MSVCP140.dll`, `VCRUNTIME140.dll`,
or `VCRUNTIME140_1.dll` is missing.

For a packaged release, double-click `Install-BillDoc.bat`. It installs the
runtime silently and then starts `billdoc.exe`, so you do not need to install
the Microsoft runtime manually. The release ZIP includes this installer.

If the installer is not included, download the official x64 installer from Microsoft:

https://aka.ms/vc14/vc_redist.x64.exe

Do not download individual DLL files or copy them into the application folder.
