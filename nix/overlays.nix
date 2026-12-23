# Overlays for packages that need newer versions than nixpkgs provides.
# Add overrides here when nixpkgs-unstable lags behind upstream releases.
final: prev: {
  # helm 4.2.0's nixpkgs derivation has a Darwin-only preCheck that runs
  # substituteInPlace on cmd/helm/*_test.go, but helm 4.x moved those files
  # to pkg/cmd/. The --replace-fail aborts the build on aarch64-darwin.
  # Skip the test phase until nixpkgs fixes the paths.
  kubernetes-helm = prev.kubernetes-helm.overrideAttrs (old: {
    doCheck = false;
  });

  # Chromium puts its SingletonSocket under $TMPDIR. Sandboxes with a private
  # /tmp (steam-run, Heroic, Steam) can't reach it there, so links opened from
  # them start a second browser on the locked profile instead of a new tab.
  brave =
    if prev.stdenv.hostPlatform.isLinux then
      prev.brave.overrideAttrs (old: {
        postFixup = (old.postFixup or "") + ''
          wrapProgram $out/bin/brave --run 'export TMPDIR="''${XDG_RUNTIME_DIR:-/tmp}"'
        '';
      })
    else
      prev.brave;
}
