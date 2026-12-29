# Roadmap

Each milestone ends at a gate. Do not start the next one until every gate item is true.
Task cards are in [build-plan.md](build-plan.md).

| Milestone | Result | Tasks |
|---|---|---|
| **M0 Foundations** | Clean, offline app that builds for both platforms | F1 to F3 |
| **M1 Correct rules** | Scoring and sight maths proven against the rulebooks | C0 to C5 |
| **M2 Log a shoot** | A shooter can log a full series on a phone, live or afterwards, and never lose a shot | L1 to L10 |
| **M3 Remember** | Sight settings recalled; past series reviewed | B1 to B6 |
| **M4 Own your data** | Backup, restore, PDF, CSV, blank sheets | X1 to X6, S1 |
| **M5 Beta and launch** | Both stores | S2, S3, plus owner work |
| **v1.1** | ShotMarker import, F-Class, events, trends | Planned after beta |

M4 finishes before any outside tester enters real scores. That order matters: testers' records must be recoverable.

## Gates

**M0**
- [ ] No Supabase, sign-in or ISSF code; no `INTERNET` permission in the merged release manifest
- [ ] All CI jobs pass on a pull request, including an Android APK and an unsigned iOS build
- [ ] The APK opens on an emulator in airplane mode

**M1**
- [ ] Every fixture in [02-domain-rules.md](../spec/02-domain-rules.md) is a passing test
- [ ] A second agent rechecked all 35 faces and the frame sizes against the rulebook PDFs and signed the table
- [ ] A test proves the suggested setting does not change after it is applied

**M2**
- [ ] Integration test passes on an Android emulator, including kill and resume
- [ ] All five screen sizes pass, at 100% and 200% text
- [ ] **Owner field test**, on a real phone, lying down: at least 20 shots logged live and one 2+10 copied from paper. Median 10 s or less per live shot; 3 minutes or less to copy. If it misses, fix the plot screen before M3

**M3**
- [ ] Finishing a series and starting the next at that distance fills in the saved elevation
- [ ] Every field in a saved series can be corrected later
- [ ] 500 series and 6,000 shots: Book opens in under 1 s and scrolls smoothly on a mid-range phone

**M4**
- [ ] Android backup restores on iOS, and the reverse, with equal data (needs S1, an Apple developer account and the owner's iPhone)
- [ ] Damaged backups are refused and change nothing
- [ ] Scores match 20 real cards entered with signalled values
- [ ] Printed blank sheet measured with a ruler: grid spacing within 0.5 mm

**M5**
- [ ] Beta targets in [00-product.md §10](../spec/00-product.md) met, or the owner accepts the gap in writing
- [ ] Google's closed-test requirement met, if it applies
- [ ] Store listing carries the rules notice and no weapon imagery

## Work the owner can start now

These have waiting time and do not depend on code. Details in [decisions.md](decisions.md).

1. Back up `current-app.zip`, and ask your friend to search the old computer (O3)
2. Write to NRA UK, DCRA and NRAA about device rules (O1)
3. Choose the app id, publisher and repository owner (O2)
4. Recruit 15 to 20 Android testers from a club
5. Get an iPhone for testing, and open the Apple and Google developer accounts before M4 (S1 needs both)
6. Buy SC: Plotter and note what it does better (O6)
7. Talk to 5 to 8 shooters, including one who uses electronic targets
