import 'journal_import_models.dart';
import 'journal_import_media.dart';
import 'journal_import_support.dart';

/// This format is read from a database file, which the browser build cannot do.
JournalImportParseResult parseDurianDiaryExport(
  JournalImportInput input,
  JournalMediaStager media,
) => throw UnsupportedError('Not available in the browser');
