{
  pkgs,
}:

let
  # Shared settings for all the diffpy packages
  diffpyBuild = [
    py.setuptools
    py.setuptools-git-versioning
  ];

  # pdffit2 wants GSL headers and libraries under one prefix
  gsl = pkgs.symlinkJoin {
    name = "gsl-joined";
    paths = [
      pkgs.gsl.out
      pkgs.gsl.dev
    ];
  };

  py = pkgs.python3Packages;

  xraydb = py.buildPythonPackage rec {
    pname = "xraydb";
    version = "4.6.2";
    pyproject = true;
    src = pkgs.fetchPypi {
      inherit pname version;
      hash = "sha256-bhE6mM7R9AGh/fODgCky5iDsQva6MluMsw5lODrsat8=";
    };
    build-system = [ py.setuptools ];
    dependencies = [
      py.numpy
      py.scipy
      py.sqlalchemy
      py.platformdirs
    ];
    # Only for desktop shortcuts, and not in nixpkgs
    pythonRemoveDeps = [ "pyshortcuts" ];
    pythonImportsCheck = [ "xraydb" ];
  };

  diffpy-utils = py.buildPythonPackage rec {
    pname = "diffpy_utils";
    version = "3.7.2";
    pyproject = true;
    src = pkgs.fetchPypi {
      inherit pname version;
      hash = "sha256-RjSGoQC6mBKZs7FsQKs5sOhDEtY0mIcOXRXgYIYUqyw=";
    };
    build-system = diffpyBuild;
    dependencies = [
      py.numpy
      py.scipy
      xraydb
    ];
  };

  diffpy-structure = py.buildPythonPackage rec {
    pname = "diffpy_structure";
    version = "3.5.1";
    pyproject = true;
    src = pkgs.fetchPypi {
      inherit pname version;
      hash = "sha256-Rh3pg/pAoMzYqQS9cCjMbWGbkLzKSKeKS0hzH7/6l80=";
    };
    build-system = diffpyBuild;
    dependencies = [
      py.numpy
      py.pycifrw
      diffpy-utils
    ];
  };

  diffpy-pdffit2 = py.buildPythonPackage rec {
    pname = "diffpy_pdffit2";
    version = "1.6.0";
    pyproject = true;
    src = pkgs.fetchPypi {
      inherit pname version;
      hash = "sha256-EaZUZvh5D1rHrkXy8/wNXRFtFW0nS8/Aed9lMSPQgOI=";
    };
    build-system = diffpyBuild;
    dependencies = [ diffpy-structure ];
    env.GSL_PATH = "${gsl}";
    postPatch = ''
      substituteInPlace setup.py \
      --replace-fail 'libraries = ["gsl"]' 'libraries = ["gsl", "gslcblas"]'
    '';
    # Fails the build if the C++ extension was silently skipped
    pythonImportsCheck = [ "diffpy.pdffit2.pdffit2" ];
  };
in
pkgs.python3Packages.buildPythonApplication rec {
  pname = "diffpy_pdfgui";
  version = "3.1.0";
  pyproject = true;

  src = pkgs.fetchPypi {
    inherit pname version;
    hash = "sha256-KsfDLyw2h6BjdX200DXU0wnIDwVJj0aKi5+nfJFGLC8=";
  };

  build-system = [
    pkgs.python3Packages.setuptools
    pkgs.python3Packages.setuptools-git-versioning
  ];

  dependencies = [
    py.numpy
    py.matplotlib
    py.wxpython
    diffpy-pdffit2
    diffpy-utils
    diffpy-structure
  ];

  meta.mainProgram = "pdfgui";
}
