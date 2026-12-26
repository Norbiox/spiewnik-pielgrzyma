# Śpiewnik Pielgrzyma

Aplikacja do przeglądania i wyświetlania pieśni chrześcijańskich ze Śpiewnika Pielgrzyma.

## Development Setup

### Prerequisites

- **Flutter 3.41.6** (the version used by CI, see `.github/workflows/`)
  - Install from [flutter.dev](https://flutter.dev/docs/get-started/install)
  - Or use FVM: `fvm install` (after installing FVM)
- **Android SDK** (installed with Flutter)
- **Git** with SSH configured for GitHub (or HTTPS access)
- **Linux** (tested on kernel 6.19+)

### Getting Started

1. **Clone the repository**
   ```bash
   git clone git@github.com:Norbiox/spiewnik-pielgrzyma.git
   cd spiewnik-pielgrzyma
   ```

2. **Set up Flutter**
   - If using FVM: `fvm use 3.41.6`
   - Otherwise, ensure Flutter 3.41.6 is installed: `flutter --version`

3. **Install dependencies**
   ```bash
   fvm flutter pub get
   ```

4. **Configure environment variables**
   ```bash
   cp .env.example .env
   ```
   Edit `.env` and fill in `PDF_ENCRYPTION_KEY` (from the project owner's password manager)

5. **Launch Android emulator**
   ```bash
   make emul
   ```

6. **Run the app**
   ```bash
   make run
   ```
   Or directly: `fvm flutter run`

### Available Commands

- `make run` - Run app in debug mode
- `make emul` - Launch Android emulator
- `make analyze` - Run static analysis and linting
- `make format` - Run dart format
- `make test` - Run analysis + unit tests
- `make build_web` - Build web release
- `make deploy_web` - Build and deploy web version

### Architecture & Documentation

See [CLAUDE.md](CLAUDE.md) for detailed architecture documentation, state management, navigation, and API design.

### Environment Variables

The app requires a `.env` file (copy from `.env.example`):

- `PDF_ENCRYPTION_KEY` - Secret key for PDF encryption (kept in the project owner's password manager; GitHub Actions secrets cannot be read back)
- `PDF_LINK_BASE` - Base URL for PDF downloads (default: `https://spiewnikpielgrzyma.norbertchmiel.pl/note_files/`)

The `.env` file is git-ignored and should NOT be committed.

## Development & Release Flow

### Development

All work happens on `master` or in short-lived `feature/*` branches merged back to `master`. On every push/PR to `master`, CI runs formatting checks, static analysis, and tests.

### Releasing

Releases can be triggered two ways:

**From terminal** (checks CI passed before tagging):
```bash
make release-patch   # v0.1.2 → v0.1.3
make release-minor   # v0.1.2 → v0.2.0
```

**From GitHub UI / phone**: Go to Actions → "Build & Release" → Run workflow → enter version number.

Either way, this automatically:
1. Computes the version using GitVersion
2. Builds the Android appbundle (signed in CI)
3. Uploads to Google Play **internal testing** track (immediately available)
4. Builds and deploys the web version
5. Creates a GitHub Release with auto-generated notes

Production promotion is done manually from Play Console after verifying the internal build.

### Versioning

Version is derived from the git tag name (e.g., `v1.3.0` → `1.3.0`). The Android build number (`versionCode`) is the GitHub Actions run number, which auto-increments.

### Disaster Recovery

Releases do not depend on a development machine: GitHub Actions builds, signs and deploys using the repository secrets. Run "Build & Release" from the GitHub UI.

Git does not contain the items below, and GitHub Actions secrets cannot be read back. Keep a copy of the first three outside the development machine:

| Item | Needed for | If lost |
|---|---|---|
| `.env` (`PDF_ENCRYPTION_KEY`) | Decrypting the hosted PDFs | Existing PDFs cannot be decrypted; re-encrypt the originals with a new key |
| `android/app/upload-keystore.jks` and `android/key.properties` | Signing Android releases locally, restoring the CI secrets | Request an upload key reset in Play Console |
| PDF files | Serving sheet music from `PDF_LINK_BASE` | Not in this repository; restore from a backup |
| SSH key that decrypts `fnox.toml` | Deploying the search worker, regenerating embeddings | Create new credentials (see below) |

To restore a development machine:

1. Add a new SSH key to GitHub.
2. Follow the [Getting Started](#getting-started) steps, but restore `.env` from the password manager.
3. Restore `android/app/upload-keystore.jks` and `android/key.properties` if you need local release builds.
4. Run `mise install` to get the search worker tools.
5. If the old SSH key is lost, put the new public key in `recipients` in `fnox.toml`. Then create new credentials in the provider dashboards and save them with `fnox set`.
