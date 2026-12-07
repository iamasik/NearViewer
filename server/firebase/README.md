# Firebase (P7)

- `firestore.rules` denies **all** client access. Only the signaling server touches Firestore, through
  the Admin SDK (which bypasses rules).
- Planned server-only model: `devices/{deviceId}`, `ids/{setuId}`, `aliases/{alias}`, `users/{uid}`,
  `users/{uid}/devices/{deviceId}`.
- The Firebase project config and service account are provided by the user when P7 starts. They live
  in a gitignored `.env` (server) and generated config files (client); only `.env.example` is committed.
