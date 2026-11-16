{pkgs, ...}: {
  enable = true;
  enableSshSupport = true;
  enableFishIntegration = true;
  enableExtraSocket = true;
  grabKeyboardAndMouse = false;
  # Qt, not curses: curses draws on the tty gpg-agent last saw, so anything
  # without one (rust-analyzer, Claude's shells) gets
  # "agent refused operation" instead of a prompt.
  pinentry = {package = pkgs.pinentry-qt;};
}
