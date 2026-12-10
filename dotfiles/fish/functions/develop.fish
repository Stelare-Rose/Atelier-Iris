function develop --wraps='nix develop -command /run/current-system/sw/bin/fish' --wraps='nix develop --command /run/current-system/sw/bin/fish' --description 'alias develop nix develop'
	if not nix develop --impure -c fish
    nix develop --impure path:/home/Stelare/Sync/Programming/Flakes/$argv[1] -c fish
  end
end
