setup() { source "$BATS_TEST_DIRNAME/../../lib/severity.sh"; }

@test "VO-013: Blocker is critical (must fix)" {
  run sr_tier BLOCKER; [ "$output" = critical ]
  run sr_tier_wording critical; [[ $output == "Must fix"* ]]
}

@test "VO-013: High and Medium are high (should fix unless it risks functionality)" {
  run sr_tier HIGH; [ "$output" = high ]
  run sr_tier MEDIUM; [ "$output" = high ]
  run sr_tier_wording high; [[ $output == "Should fix"*"risks existing functionality"* ]]
}

@test "VO-013: Low and Info are low (may fix)" {
  run sr_tier LOW; [ "$output" = low ]
  run sr_tier INFO; [ "$output" = low ]
  run sr_tier_wording low; [[ $output == "May fix"* ]]
}

@test "VO-013: the standard severity vocabulary maps the same way" {
  run sr_tier CRITICAL; [ "$output" = high ]
  run sr_tier MAJOR; [ "$output" = high ]
  run sr_tier MINOR; [ "$output" = low ]
}

@test "VO-013: lower-case input is accepted" {
  run sr_tier blocker; [ "$output" = critical ]
}
