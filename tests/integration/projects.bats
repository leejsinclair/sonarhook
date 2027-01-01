load ../helpers/common

setup() { setup_project; start_server up; }
teardown() { stop_server; }

scan_line() { grep '^run ' "$FAKE_DIR/docker.log" | grep -- "-Dsonar.projectKey=$1 "; }

@test "VO-024: files are analysed under the project of their closest properties file" {
  mkdir -p pkg/a/src pkg/b other
  printf 'sonar.projectKey=proj-a\n' >pkg/a/sonar-project.properties
  printf 'sonar.projectName=No key here\n' >pkg/b/sonar-project.properties
  printf 'a = 1\n' >pkg/a/src/x.py; printf 'b = 2\n' >pkg/b/y.py; printf 'c = 3\n' >other/z.py
  record_edit pkg/a/src/x.py; record_edit pkg/b/y.py; record_edit other/z.py
  run_hook sonar-review-stop
  [ "$status" -eq 0 ]
  [ "$(grep -c '^run ' "$FAKE_DIR/docker.log")" -eq 3 ]

  # explicit key from the closest properties file; scan rooted at that project, file relative to it
  l=$(scan_line proj-a); [[ $l == *"$PROJECT/pkg/a:/usr/src"* ]]; [[ $l == *"-Dsonar.inclusions=src/x.py"* ]]
  # properties file without a key: the name of the folder holding it
  l=$(scan_line b); [[ $l == *"-Dsonar.inclusions=y.py"* ]]
  # no properties file: the repository root folder name, shared by all such files
  l=$(scan_line project); [[ $l == *"-Dsonar.inclusions=other/z.py"* ]]
  # results are read per project
  grep -q 'list issues -p proj-a' "$FAKE_DIR/sonar.log"
  grep -q 'list issues -p b' "$FAKE_DIR/sonar.log"
  grep -q 'list issues -p project' "$FAKE_DIR/sonar.log"
}

@test "VO-024: files without a properties file share one project" {
  mkdir -p one two; printf 'a = 1\n' >one/a.py; printf 'b = 2\n' >two/b.py
  record_edit one/a.py; record_edit two/b.py
  run_hook sonar-review-stop
  [ "$(grep -c '^run ' "$FAKE_DIR/docker.log")" -eq 1 ]
  l=$(scan_line project); [[ $l == *"-Dsonar.inclusions=one/a.py,two/b.py"* ]]
}
