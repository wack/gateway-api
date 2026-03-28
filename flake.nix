{
  description = "Development environment with mkdocs";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            uv
            python312
          ];
          
          shellHook = ''
            # Create and activate virtual environment using uv with specific Python version
            if [ ! -d ".venv" ]; then
              echo "Creating virtual environment with uv using Python 3.12..."
              uv venv .venv --python python3.12
            fi
            
            source .venv/bin/activate
            
            # Install requirements if they exist
            if [ -f "hack/mkdocs/image/requirements.txt" ]; then
              echo "Installing requirements..."
              uv pip install -r hack/mkdocs/image/requirements.txt
            fi
          '';
        };
      }
    );
}