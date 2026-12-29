/// Every table of the app database. The statements can safely be run again.
class Schema {
  static const scrambles = 'saved_scrambles';
  static const colorProfiles = 'color_calibrations';
  static const flags = 'app_flags';
  static const solveTimes = 'solve_times';

  static const createScrambles = '''
    CREATE TABLE IF NOT EXISTS $scrambles (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      created_at INTEGER NOT NULL,
      scanned_faces_json TEXT NOT NULL,
      center_scheme_json TEXT NOT NULL,
      singmaster_string TEXT NOT NULL,
      is_preset INTEGER NOT NULL DEFAULT 0
    )''';

  static const createColorProfiles = '''
    CREATE TABLE IF NOT EXISTS $colorProfiles (
      id TEXT PRIMARY KEY,
      profile_name TEXT NOT NULL,
      calibrated_rgb_json TEXT NOT NULL,
      is_active INTEGER NOT NULL DEFAULT 1,
      updated_at INTEGER NOT NULL
    )''';

  static const createFlags = 'CREATE TABLE IF NOT EXISTS $flags (name TEXT PRIMARY KEY)';

  static const createSolveTimes = '''
    CREATE TABLE IF NOT EXISTS $solveTimes (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      milliseconds INTEGER NOT NULL,
      penalty INTEGER NOT NULL,
      scramble TEXT NOT NULL,
      date INTEGER NOT NULL
    )''';
}
