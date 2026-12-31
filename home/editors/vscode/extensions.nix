{
  pkgs,
  ...
}:
{
  programs.vscode = {
    mutableExtensionsDir = false;
    profiles.default.extensions =
      (with pkgs.vscode-marketplace; [
        # Icons
        pkief.material-product-icons
        pkief.material-icon-theme

        # Rust
        rust-lang.rust-analyzer

        # Python
        astral-sh.ty
        ms-python.python
        charliermarsh.ruff

        # TOML
        tamasfe.even-better-toml

        # Svelte
        svelte.svelte-vscode

        # go
        golang.go

        # AI
        anthropic.claude-code
      ])
      ++ (with pkgs.vscode-extensions; [
        # Nix
        jnoortheen.nix-ide
        mkhl.direnv

        # Rust
        vadimcn.vscode-lldb

        # Typst
        myriad-dreamin.tinymist

        # Zig
        ziglang.vscode-zig

        # Git Blame
        eamodio.gitlens
      ]);
  };
}
