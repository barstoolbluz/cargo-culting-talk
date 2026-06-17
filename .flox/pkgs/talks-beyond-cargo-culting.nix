{ runCommand, lib }:

runCommand "talks-beyond-cargo-culting" {
  meta = {
    description = "Beyond Cargo-Culting: Reproducibility Reconsidered — slide deck";
    platforms = lib.platforms.all;
  };
} ''
  install -Dm644 ${../../talks-beyond-cargo-culting.html} \
    $out/share/talks-beyond-cargo-culting/index.html

  mkdir -p $out/share/talks-beyond-cargo-culting/images
  cp ${../../images}/*.png $out/share/talks-beyond-cargo-culting/images/
''
