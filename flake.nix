{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  outputs = {
    self,
    nixpkgs,
  }: let
    system = "x86_64-linux";
    pkgs = import nixpkgs {inherit system;};
    ipyevents = pkgs.python3Packages.callPackage ./pkgs/ipyevents.nix {};
    pythonEnv = pkgs.python3.withPackages (ps:
      with ps; [
        ipykernel
        numpy
        pandas
        matplotlib
        xarray
        netcdf4
        cftime
        scipy
        hvplot
        ipywidgets
        nbconvert
        ipycanvas
        plotly
        anywidget
        pillow
        comm
        ipython
        traitlets
        widgetsnbextension
      ]);

    kernelName = "GPGNIntro";
  in {
    devShells.${system}.default = pkgs.mkShell {
      packages = [
        pythonEnv
        pkgs.jupyter
        pkgs.pandoc
        pkgs.nodejs
        #ipyevents
        #latex
        pkgs.texliveFull
      ];
      shellHook = ''
        KERNEL_DIR="$HOME/.local/share/jupyter/kernels/${kernelName}"

        if [ ! -d "$KERNEL_DIR" ]; then
          echo "🏴‍☠️ Registering Jupyter kernel: ${kernelName}"
          python -m ipykernel install \
            --user \
            --name ${kernelName} \
            --display-name "Python (${kernelName})"
        fi
      '';
    };
  };
}
