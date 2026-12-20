{pkgs, ...}: {
  home.packages = with pkgs; [
    #jan
    lmstudio
    # Both apps provide lms; prefer the LM Studio version on PATH.
    (lib.lowPrio lmstudio-bionic)
  ];
}
