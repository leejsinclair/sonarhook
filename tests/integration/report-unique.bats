load ../helpers/common

setup() {
  setup_project; start_server up
  ln -sf "$HELPERS/fake-date" "$BATS_TEST_TMPDIR/bin/date"
  mkdir -p src; printf 'x = 1\n' >src/a.py; echo OK >"$FAKE_DIR/gate"; echo '[]' >"$FAKE_DIR/issues.json"
}
teardown() { stop_server; }

review() { record_edit src/a.py; run_hook sonar-review-stop; }

@test "VO-008: two reviews in the same second keep both files" {
  export FAKE_NOW="2026-10-16 12:00:00"
  review; review
  files=(docs/.sonar-review/feedback/*.md)
  [ "${#files[@]}" -eq 2 ]
  [ -f docs/.sonar-review/feedback/20261016-120000.md ]
  [ -f docs/.sonar-review/feedback/20261016-120000-2.md ]
}

@test "VO-008: 50 consecutive reviews leave 50 files and change none of the earlier ones" {
  export FAKE_NOW="2026-10-16 12:00:00"
  for i in $(seq 1 50); do
    before=$(ls docs/.sonar-review/feedback 2>/dev/null | wc -l)
    [ "$i" -gt 1 ] && sums=$(cd docs/.sonar-review/feedback && md5sum -- * | sort)
    review
    [ "$(ls docs/.sonar-review/feedback | wc -l)" -eq $((before + 1)) ]
    if [ "$i" -gt 1 ]; then
      now=$(cd docs/.sonar-review/feedback && md5sum -- * | sort)
      # every earlier checksum line is still present unchanged
      [ -z "$(comm -23 <(echo "$sums") <(echo "$now"))" ]
    fi
  done
}
