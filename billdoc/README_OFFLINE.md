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
