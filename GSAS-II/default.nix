{
  pkgs,
}:
let
  version = "v5.11.2";
  src = pkgs.fetchFromGitHub {
    owner = "AdvancedPhotonSource";
    repo = "GSAS-II";
    tag = version;
    hash = "sha256-xebKbTyehWDgkhZig6RwD1VygwDxZ6YTW3VC/H7wR88=";
  };
in
pkgs.python3Packages.buildPythonApplication rec {
  inherit src;
  pname = "GSAS-II";
  version = "2.0.0";
  pyproject = true;

  build-system = with pkgs.python3Packages; [
    meson-python
    cython
    ninja
    numpy
    tomli
    pkgs.gfortran
  ];

  dependencies = with pkgs.python3Packages; [
    scipy
    pycifrw
    wxpython
    matplotlib
    pyopengl
  ];

}
