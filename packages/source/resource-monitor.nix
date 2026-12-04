{
  rustPlatform,
  release,
  sourceUnwrapped,
}:
rustPlatform.buildRustPackage {
  pname = "t3code-resource-monitor";
  inherit (release) version;
  inherit (sourceUnwrapped) src;
  sourceRoot = "${sourceUnwrapped.src.name}/native/resource-monitor";
  cargoHash = release.cargoHash;
  noAuditTmpdir = true;
  # This test compares against the system's BSD ps and date: the Darwin sandbox
  # has no ps on PATH, and stdenv's GNU date reads `-r` as a reference file.
  checkFlags = [
    "--skip=mac_process_identities::reports_the_same_process_group_and_start_second_as_ps"
  ];
  meta = sourceUnwrapped.meta // {
    description = "Native resource monitor for T3 Code";
    mainProgram = "t3-resource-monitor";
  };
}
