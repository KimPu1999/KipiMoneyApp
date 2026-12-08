# Data Protection Status

The existing project uses `flutter_secure_storage` for PIN verifier material and `crypto` for PIN hashing. It does not currently use SQLCipher or another encrypted SQLite driver, and no portable backup encryption construction is implemented.

The Phase 15 snapshot service intentionally provides integrity verification only. It does not claim confidentiality, password recovery, device migration, attachment recovery, cloud sync, or disaster-recovery guarantees.
