{ runCommand, lib, writeShellApplication, writeText, xdg-utils, tailwindcss, google-fonts }:

let
  pname = "talks-beyond-cargo-culting";
  version = "0.1.0";

  fontFiles = {
    "Inter.ttf"               = "Inter[opsz,wght].ttf";
    "Inter-Italic.ttf"        = "Inter-Italic[opsz,wght].ttf";
    "PlayfairDisplay.ttf"     = "PlayfairDisplay[wght].ttf";
    "PlayfairDisplay-Italic.ttf" = "PlayfairDisplay-Italic[wght].ttf";
    "JetBrainsMono.ttf"       = "JetBrainsMono[wght].ttf";
    "JetBrainsMono-Italic.ttf" = "JetBrainsMono-Italic[wght].ttf";
  };

  fontsCss = writeText "fonts.css" ''
    @font-face { font-family: 'Inter';           font-style: normal; font-weight: 100 900; src: url('fonts/Inter.ttf') format('truetype'); }
    @font-face { font-family: 'Inter';           font-style: italic; font-weight: 100 900; src: url('fonts/Inter-Italic.ttf') format('truetype'); }
    @font-face { font-family: 'Playfair Display'; font-style: normal; font-weight: 100 900; src: url('fonts/PlayfairDisplay.ttf') format('truetype'); }
    @font-face { font-family: 'Playfair Display'; font-style: italic; font-weight: 100 900; src: url('fonts/PlayfairDisplay-Italic.ttf') format('truetype'); }
    @font-face { font-family: 'JetBrains Mono';  font-style: normal; font-weight: 100 900; src: url('fonts/JetBrainsMono.ttf') format('truetype'); }
    @font-face { font-family: 'JetBrains Mono';  font-style: italic; font-weight: 100 900; src: url('fonts/JetBrainsMono-Italic.ttf') format('truetype'); }
  '';

  tailwindCss = runCommand "${pname}-tailwind.css" {
    nativeBuildInputs = [ tailwindcss ];
  } ''
    cp ${../../tailwind.config.js} tailwind.config.js
    cp ${../../input.css} input.css
    cp ${../../talks-beyond-cargo-culting.html} talks-beyond-cargo-culting.html
    tailwindcss -c tailwind.config.js -i input.css -o $out --minify
  '';

  copyFontCmds = lib.concatStringsSep "\n" (lib.mapAttrsToList
    (dest: src: ''cp "${google-fonts}/share/fonts/truetype/${src}" "$out/share/${pname}/fonts/${dest}"'')
    fontFiles);

  assets = runCommand "${pname}-assets" {} ''
    mkdir -p $out/share/${pname}/{images,fonts}
    install -m644 ${../../talks-beyond-cargo-culting.html} $out/share/${pname}/index.html
    install -m644 ${tailwindCss}  $out/share/${pname}/tailwind.css
    install -m644 ${fontsCss}     $out/share/${pname}/fonts.css
    cp ${../../images}/*.png $out/share/${pname}/images/
    ${copyFontCmds}
  '';

  launcher = writeShellApplication {
    name = pname;
    runtimeInputs = [ xdg-utils ];
    text = ''exec xdg-open "${assets}/share/${pname}/index.html"'';
  };

in runCommand pname {
  inherit version;
  meta = {
    description = "Beyond Cargo-Culting: Reproducibility Reconsidered — slide deck";
    mainProgram = pname;
    platforms = lib.platforms.all;
  };
} ''
  mkdir -p $out
  cp -r ${assets}/share $out/share
  cp -r ${launcher}/bin $out/bin
''
