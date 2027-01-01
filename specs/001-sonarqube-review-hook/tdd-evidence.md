# TDD Evidence: 001-sonarqube-review-hook

<!-- Written by tdd_check.py. Do not edit by hand: use the script's subcommands. -->

## Summary

_Generated from the tables below on 2026-10-16T05:35:11Z._

| Obligation | Requirements | Status | Tests | Latest result |
|------------|--------------|--------|-------|---------------|
| VO-001 | FR-001, FR-002, US1-AS4 | verified | VO-001 | pass (#13) |
| VO-002 | FR-003, FR-005, US1-AS1, US1-AS3 | verified | VO-002 | pass (#18) |
| VO-003 | FR-003 | verified | VO-003 | pass (#19) |
| VO-004 | US1-AS2 | verified | VO-004 | pass (#23) |
| VO-005 | FR-004 | verified | VO-005 | pass (#21) |
| VO-006 | FR-004, US4-AS3, SC-004 | verified | VO-006 | pass (#71) |
| VO-007 | FR-006, US2-AS1, US2-AS3 | verified | VO-007 | pass (#35) |
| VO-008 | US2-AS2, SC-005 | verified | VO-008 | pass (#37) |
| VO-009 | FR-007, FR-017 | verified | VO-009 | pass (#30) |
| VO-010 | FR-017 | verified | VO-010 | pass (#41) |
| VO-011 | FR-017 | verified | VO-011 | pass (#43) |
| VO-012 | FR-017 | verified | VO-012 | pass (#45) |
| VO-013 | FR-018 | verified | VO-013 | pass (#25) |
| VO-014 | FR-019 | verified | VO-014 | pass (#32) |
| VO-015 | FR-008 | verified | VO-015 | pass (#47) |
| VO-016 | FR-015 | verified | VO-016 | pass (#28) |
| VO-017 | FR-009, US3-AS2 | verified | VO-017 | pass (#54) |
| VO-018 | FR-010, FR-011, US3-AS1 | verified | VO-018 | pass (#56) |
| VO-019 | FR-011, US3-AS3 | verified | VO-019 | pass (#57) |
| VO-020 | FR-011, EC-01 | verified | VO-020 | pass (#59) |
| VO-021 | FR-013, US4-AS1, SC-004 | verified | VO-021 | pass (#64) |
| VO-022 | FR-012, US4-AS2, SC-006 | verified | VO-022 | pass (#69) |
| VO-023 | US4-AS4 | verified | VO-023 | pass (#73) |
| VO-024 | FR-020 | verified | VO-024 | pass (#12) |
| VO-025 | FR-021 | verified | VO-025 | pass (#49) |
| VO-026 | FR-014 | verified | VO-026 | pass (#51) |
| VO-027 | FR-022 | verified | VO-027 | pass (#39) |
| VO-028 | FR-013, EC-02 | verified | VO-028 | pass (#76) |
| VO-029 | FR-002, DC-01 | verified | VO-029 | pass (#9) |
| VO-030 | FR-003, FR-010, FR-011 | verified | VO-030 | pass (#61) |
| VO-031 | FR-013, FR-010 | verified | VO-031 | pass (#66) |

**Not verified**: FR-016 (exempt: see plan), SC-002 (exempt: see plan).

**Open decisions**: none. **Exceptions**: EX-01 no-meaningful-red on T056 for VO-019. **Expectation changes**: XC-01 on T021 for FR-003.

**Pre-existing failures**: none.

## Baseline

| Seq | Command | Result | Pre-existing failures |
|-----|---------|--------|-----------------------|
| 1 | TC-01 | pass | - |
| 2 | test-all | pass | - |

## Test execution records

| Seq | Time | Task | Obligations | Phase | Command | Selector | Result | Valid | Classification | Files | Fingerprint | Note | Check |
|-----|------|------|-------------|-------|---------|----------|--------|-------|----------------|-------|-------------|------|-------|
| 1 | 2026-10-16T04:45:41Z | - | - | baseline | TC-01 | - | pass | yes | - | - | - | - | 5bfccf |
| 2 | 2026-10-16T04:45:44Z | - | - | baseline | test-all | - | pass | yes | - | - | - | - | dcaf21 |
| 3 | 2026-10-16T04:59:43Z | - | - | checkpoint | test-all | - | pass | yes | - | - | - | - | 177119 |
| 4 | 2026-10-16T04:59:52Z | T011 | VO-001 | red | test-one | VO-001 | fail | yes | assertion | tests/integration/trigger.bats | db8578 | expected: No such file or directory | 0841d2 |
| 5 | 2026-10-16T05:00:12Z | T012 | VO-001 | green | test-one | VO-001 | pass | yes | - | tests/integration/trigger.bats | db8578 | - | f75ca1 |
| 6 | 2026-10-16T05:00:19Z | T013 | VO-001 | green | test-one | VO-001 | pass | yes | - | tests/integration/trigger.bats | db8578 | - | 494bf8 |
| 7 | 2026-10-16T05:00:26Z | T014 | VO-029 | red | test-one | VO-029 | fail | no | defect | tests/integration/exclusion.bats | f16e08 | failed for a different reason; Red run rejected: the expected failure text I gave did not appear in the output; test was fine, expectation text corrected | 9db279 |
| 8 | 2026-10-16T05:00:35Z | T014 | VO-029 | red | test-one | VO-029 | fail | yes | assertion | tests/integration/exclusion.bats | f16e08 | expected: ! -s "$FAKE_DIR/docker.log" ]' failed | 2f98c1 |
| 9 | 2026-10-16T05:00:36Z | T015 | VO-029 | green | test-one | VO-029 | pass | yes | - | tests/integration/exclusion.bats | f16e08 | - | 07c651 |
| 10 | 2026-10-16T05:01:07Z | T016 | VO-024 | red | test-one | VO-024 | fail | yes | assertion | tests/integration/projects.bats | 9e3a7d | expected: failed | 162321 |
| 11 | 2026-10-16T05:01:24Z | T017 | VO-024 | green | test-one | VO-024 | pass | yes | - | tests/integration/projects.bats | 9e3a7d | - | 010ea3 |
| 12 | 2026-10-16T05:01:24Z | T018 | VO-024 | green | test-one | VO-024 | pass | yes | - | tests/integration/projects.bats | 9e3a7d | - | e01731 |
| 13 | 2026-10-16T05:01:25Z | T013 | VO-001 | green | test-one | VO-001 | pass | yes | - | tests/integration/trigger.bats | db8578 | - | b8f361 |
| 14 | 2026-10-16T05:01:46Z | T019 | VO-002 | red | test-one | VO-002 | fail | yes | assertion | tests/integration/review.bats | 664b91 | expected: failed | 3ea97d |
| 15 | 2026-10-16T05:01:46Z | T020 | VO-003 | red | test-one | VO-003 | fail | yes | assertion | tests/integration/review.bats | 664b91 | expected: failed | e3feb6 |
| 16 | 2026-10-16T05:01:52Z | T019 | VO-002 | red | test-one | VO-002 | fail | no | defect | tests/integration/review.bats | 5ebb6a | failed for a different reason; Expectation text did not match the first failing assertion; corrected and rerun | f63a0f |
| 17 | 2026-10-16T05:01:57Z | T019 | VO-002 | red | test-one | VO-002 | fail | yes | assertion | tests/integration/review.bats | 5ebb6a | expected: $output == *MAJOR* | 725b2e |
| 18 | 2026-10-16T05:02:09Z | T021 | VO-002 | green | test-one | VO-002 | pass | yes | - | tests/integration/review.bats | 5ebb6a | - | 8cc161 |
| 19 | 2026-10-16T05:02:09Z | T021 | VO-003 | green | test-one | VO-003 | pass | yes | - | tests/integration/review.bats | 5ebb6a | - | 2e79d1 |
| 20 | 2026-10-16T05:02:31Z | T022 | VO-005 | red | test-one | VO-005 | fail | yes | assertion | tests/integration/polling.bats | fc2075 | expected: failed | c294c5 |
| 21 | 2026-10-16T05:02:39Z | T023 | VO-005 | green | test-one | VO-005 | pass | yes | - | tests/integration/polling.bats | fc2075 | - | d00d5b |
| 22 | 2026-10-16T05:02:54Z | T024 | VO-004 | red | test-one | VO-004 | fail | yes | assertion | tests/integration/clean.bats | ec0a21 | expected: failed | d3d3a1 |
| 23 | 2026-10-16T05:02:54Z | T025 | VO-004 | green | test-one | VO-004 | pass | yes | - | tests/integration/clean.bats | ec0a21 | - | 9d473f |
| 24 | 2026-10-16T05:03:07Z | T026 | VO-013 | red | test-one | VO-013 | fail | yes | assertion | tests/unit/severity.bats | 0b2e62 | expected: No such file | bad7ad |
| 25 | 2026-10-16T05:03:07Z | T027 | VO-013 | green | test-one | VO-013 | pass | yes | - | tests/unit/severity.bats | 0b2e62 | - | 297145 |
| 26 | 2026-10-16T05:03:21Z | T028 | VO-016 | red | test-one | VO-016 | fail | yes | assertion | tests/unit/sanitise.bats | 262937 | expected: No such file | 811d00 |
| 27 | 2026-10-16T05:03:22Z | T029 | VO-016 | green | test-one | VO-016 | fail | no | defect | tests/unit/sanitise.bats | 262937 | Implementation did not collapse the double space from CR+LF; test expectation correct | d16db7 |
| 28 | 2026-10-16T05:03:28Z | T029 | VO-016 | green | test-one | VO-016 | pass | yes | - | tests/unit/sanitise.bats | 262937 | - | 0174bd |
| 29 | 2026-10-16T05:03:39Z | T030 | VO-009 | red | test-one | VO-009 | fail | yes | assertion | tests/integration/continue.bats | 97d5d8 | expected: failed | 989961 |
| 30 | 2026-10-16T05:03:52Z | T031 | VO-009 | green | test-one | VO-009 | pass | yes | - | tests/integration/continue.bats | 97d5d8 | - | 42c852 |
| 31 | 2026-10-16T05:04:21Z | T040 | VO-014 | red | test-one | VO-014 | fail | yes | assertion | tests/integration/register.bats | e08736 | expected: failed | c78c1a |
| 32 | 2026-10-16T05:04:34Z | T041 | VO-014 | green | test-one | VO-014 | pass | yes | - | tests/integration/register.bats | e08736 | - | 5f0a56 |
| 33 | 2026-10-16T05:04:50Z | T046 | VO-007 | red | test-one | VO-007 | fail | yes | assertion | tests/integration/report-file.bats | 5610e5 | expected: failed | f1fdb2 |
| 34 | 2026-10-16T05:05:12Z | T047 | VO-007 | green | test-one | VO-007 | fail | no | defect | tests/integration/report-file.bats | 5610e5 | Implementation used rev-parse which fails on an unborn branch; switched to symbolic-ref | a15516 |
| 35 | 2026-10-16T05:05:27Z | T047 | VO-007 | green | test-one | VO-007 | pass | yes | - | tests/integration/report-file.bats | 5610e5 | - | 8154f7 |
| 36 | 2026-10-16T05:05:45Z | T048 | VO-008 | red | test-one | VO-008 | fail | yes | assertion | tests/integration/report-unique.bats | dfc362 | expected: failed | 452dad |
| 37 | 2026-10-16T05:05:59Z | T049 | VO-008 | green | test-one | VO-008 | pass | yes | - | tests/integration/report-unique.bats | dfc362 | - | d2e1ca |
| 38 | 2026-10-16T05:06:10Z | T050 | VO-027 | red | test-one | VO-027 | fail | yes | assertion | tests/integration/gitignore.bats | abe2d9 | expected: failed | 070498 |
| 39 | 2026-10-16T05:06:17Z | T051 | VO-027 | green | test-one | VO-027 | pass | yes | - | tests/integration/gitignore.bats | abe2d9 | - | 270328 |
| 40 | 2026-10-16T05:06:43Z | T032 | VO-010 | red | test-one | VO-010 | fail | yes | assertion | tests/integration/low-only.bats | 84b908 | expected: failed | fc2666 |
| 41 | 2026-10-16T05:06:44Z | T033 | VO-010 | green | test-one | VO-010 | pass | yes | - | tests/integration/low-only.bats | 84b908 | - | f427b1 |
| 42 | 2026-10-16T05:07:13Z | T034 | VO-011 | red | test-one | VO-011 | fail | yes | assertion | tests/integration/rounds.bats | 1c0d4b | expected: failed | 34f00a |
| 43 | 2026-10-16T05:07:22Z | T035 | VO-011 | green | test-one | VO-011 | pass | yes | - | tests/integration/rounds.bats | 1c0d4b | - | b0951d |
| 44 | 2026-10-16T05:07:50Z | T036 | VO-012 | red | test-one | VO-012 | fail | yes | assertion | tests/integration/round-reset.bats | 27cdb1 | expected: failed | bae231 |
| 45 | 2026-10-16T05:07:57Z | T037 | VO-012 | green | test-one | VO-012 | pass | yes | - | tests/integration/round-reset.bats | 27cdb1 | - | fd6df1 |
| 46 | 2026-10-16T05:08:33Z | T038 | VO-015 | red | test-one | VO-015 | fail | yes | assertion | tests/integration/cap.bats | 2d0430 | expected: failed | 283cf7 |
| 47 | 2026-10-16T05:08:44Z | T039 | VO-015 | green | test-one | VO-015 | pass | yes | - | tests/integration/cap.bats | 2d0430 | - | e6674f |
| 48 | 2026-10-16T05:09:19Z | T042 | VO-025 | red | test-one | VO-025 | fail | yes | assertion | tests/integration/create-project.bats | 06401b | expected: failed | 0ccf70 |
| 49 | 2026-10-16T05:09:35Z | T043 | VO-025 | green | test-one | VO-025 | pass | yes | - | tests/integration/create-project.bats | 06401b | - | 43785d |
| 50 | 2026-10-16T05:10:12Z | T044 | VO-026 | red | test-one | VO-026 | fail | yes | assertion | tests/integration/overlap.bats | 513c6d | expected: failed | e1e923 |
| 51 | 2026-10-16T05:10:21Z | T045 | VO-026 | green | test-one | VO-026 | pass | yes | - | tests/integration/overlap.bats | 513c6d | - | 37d41e |
| 52 | 2026-10-16T05:11:18Z | - | - | checkpoint | test-all | - | pass | yes | - | - | - | - | 5db880 |
| 53 | 2026-10-16T05:12:02Z | T052 | VO-017 | red | test-one | VO-017 | fail | yes | assertion | tests/integration/server-local.bats | fd7ee4 | expected: failed | 8df13c |
| 54 | 2026-10-16T05:12:19Z | T053 | VO-017 | green | test-one | VO-017 | pass | yes | - | tests/integration/server-local.bats | fd7ee4 | - | 814e61 |
| 55 | 2026-10-16T05:12:57Z | T054 | VO-018 | red | test-one | VO-018 | fail | yes | assertion | tests/integration/server-discovery.bats | e673d0 | expected: failed | 68597b |
| 56 | 2026-10-16T05:13:04Z | T055 | VO-018 | green | test-one | VO-018 | pass | yes | - | tests/integration/server-discovery.bats | e673d0 | - | 73ad1c |
| 57 | 2026-10-16T05:13:54Z | T057 | VO-019 | green | test-one | VO-019 | pass | yes | - | tests/integration/server-config.bats | ef813e | - | 02026c |
| 58 | 2026-10-16T05:14:03Z | T058 | VO-020 | red | test-one | VO-020 | fail | yes | assertion | tests/integration/server-none.bats | cee9b5 | expected: failed | 6fb15e |
| 59 | 2026-10-16T05:14:04Z | T059 | VO-020 | green | test-one | VO-020 | pass | yes | - | tests/integration/server-none.bats | cee9b5 | - | 7a2c92 |
| 60 | 2026-10-16T05:14:50Z | T060 | VO-030 | red | test-one | VO-030 | fail | yes | assertion | tests/integration/scanner-mount.bats | f3abf7 | expected: failed | a4abfc |
| 61 | 2026-10-16T05:15:03Z | T061 | VO-030 | green | test-one | VO-030 | pass | yes | - | tests/integration/scanner-mount.bats | f3abf7 | - | ae962a |
| 62 | 2026-10-16T05:16:17Z | - | - | checkpoint | test-all | - | pass | yes | - | - | - | - | 36dbd7 |
| 63 | 2026-10-16T05:16:19Z | T063 | VO-021 | red | test-one | VO-021 | fail | yes | assertion | tests/integration/unreachable.bats | 7ad04b | expected: failed | f3d67a |
| 64 | 2026-10-16T05:16:26Z | T064 | VO-021 | green | test-one | VO-021 | pass | yes | - | tests/integration/unreachable.bats | 7ad04b | - | 6830ba |
| 65 | 2026-10-16T05:17:13Z | T065 | VO-031 | red | test-one | VO-031 | fail | yes | assertion | tests/integration/no-docker.bats | 403be3 | expected: failed | 303e2d |
| 66 | 2026-10-16T05:17:20Z | T066 | VO-031 | green | test-one | VO-031 | pass | yes | - | tests/integration/no-docker.bats | 403be3 | - | 975076 |
| 67 | 2026-10-16T05:18:17Z | T067 | VO-022 | red | test-one | VO-022 | fail | yes | assertion | tests/integration/auth.bats | 322207 | expected: failed | fdb022 |
| 68 | 2026-10-16T05:18:36Z | T068 | VO-022 | green | test-one | VO-022 | pass | yes | - | tests/integration/auth.bats | 322207 | - | cfb820 |
| 69 | 2026-10-16T05:19:55Z | T068 | VO-022 | green | test-one | VO-022 | pass | yes | - | tests/integration/auth.bats | 322207 | - | f6524e |
| 70 | 2026-10-16T05:22:59Z | T069 | VO-006 | red | test-one | VO-006 | fail | yes | assertion | tests/integration/timeout.bats | f93727 | expected: failed | dd620a |
| 71 | 2026-10-16T05:23:12Z | T070 | VO-006 | green | test-one | VO-006 | pass | yes | - | tests/integration/timeout.bats | f93727 | - | ca6d2f |
| 72 | 2026-10-16T05:23:59Z | T071 | VO-023 | red | test-one | VO-023 | fail | yes | assertion | tests/integration/task-failed.bats | 76b2ff | expected: failed | 83a358 |
| 73 | 2026-10-16T05:24:10Z | T072 | VO-023 | green | test-one | VO-023 | pass | yes | - | tests/integration/task-failed.bats | 76b2ff | - | eb155e |
| 74 | 2026-10-16T05:25:07Z | T073 | VO-028 | red | test-one | VO-028 | fail | yes | assertion | tests/integration/unwritable.bats | fbb42a | expected: failed | 205237 |
| 75 | 2026-10-16T05:25:22Z | T074 | VO-028 | green | test-one | VO-028 | fail | no | defect | tests/integration/unwritable.bats | fbb42a | Hook stderr noise from failed writes polluted output and the unwritable-lock case; fixed by silencing stderr and tolerating an unwritable state folder | 219bae |
| 76 | 2026-10-16T05:25:54Z | T074 | VO-028 | green | test-one | VO-028 | pass | yes | - | tests/integration/unwritable.bats | fbb42a | - | 67fe50 |
| 77 | 2026-10-16T05:27:28Z | - | - | checkpoint | test-all | - | pass | yes | - | - | - | - | 4d1516 |
| 78 | 2026-10-16T05:35:11Z | - | - | checkpoint | test-all | - | pass | yes | - | - | - | - | f8560b |

## Exceptions

| ID | Time | Task | Obligations | Kind | Rationale | Alternative verification | Needs approval | Approved by |
|----|------|------|-------------|------|-----------|--------------------------|----------------|-------------|
| EX-01 | 2026-10-16T05:13:53Z | T056 | VO-019 | no-meaningful-red | Config-first resolution was already delivered in T053 (needed by earlier tests), so the VO-019 tests pass on first run | Mutation check: with the explicit-address branch disabled all three VO-019 tests fail; restored, they pass | no | - |

## Expectation changes

| ID | Time | Task | Files | Requirements | Justification | Alters behaviour | Approved by | New fingerprint |
|----|------|------|-------|--------------|---------------|------------------|-------------|-----------------|
| XC-01 | 2026-10-16T05:02:22Z | T021 | tests/integration/review.bats | FR-003 | Correction only: the VO-002 test's inclusion-list grep pattern had a trailing-space bug; the VO-003 test is unchanged | no | - | 5ebb6a |

## Decisions

| ID | Opened | Question | Tasks | Status | Answer | Decided by | Resolved |
|----|--------|----------|-------|--------|--------|------------|----------|
| DN-01 | 2026-10-16T04:46:31Z | sonar analyze (Vortex) returns 404 on this Community server; which analysis engine should the hook use? | T019, T021, T022, T023, T043 | resolved | Run sonarsource/sonar-scanner-cli via Docker on changed files only; host workspace path via devcontainer remoteEnv with docker cp fallback; CLI used for results | developer (confirmed in conversation) | 2026-10-16T04:58:12Z |
