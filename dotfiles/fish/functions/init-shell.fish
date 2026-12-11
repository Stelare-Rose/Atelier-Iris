function init-shell --description "Generate a devenv flake.nix with a tmux session"
    set -l name (basename $PWD)
    set -q argv[1]; and set name $argv[1]

    if test -e flake.nix
        echo "flake.nix already exists, not overwriting." >&2
        return 1
    end

    echo '{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    devenv = {
      url = "github:cachix/devenv";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, devenv }@inputs:
    let
      system = "x86_64-linux";
      name = "@NAME@";

      pkgs = import inputs.nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      devShells.${system}.default = devenv.lib.mkShell {
        inherit inputs pkgs;
        modules = [
          ({ pkgs, ... }: {
            packages = with pkgs; [
            ];
            
            name = name;

            enterShell = \'\'
              if ! tmux -L ${name} has-session -t ${name} 2>/dev/null; then
                tmux -L ${name} new-session -d -s ${name}
                tmux -L ${name} new-window -t ${name} -n services "devenv up"
                tmux -L ${name} set-window-option -t ${name}:services remain-on-exit on
                tmux -L ${name} select-window -t ${name}:^
              fi
              tmux -L ${name} attach -t ${name}
            \'\';
          })
        ];
      };
    };
}' | string replace -a @NAME@ $name >flake.nix

    echo "Created flake.nix for '$name'"
end
