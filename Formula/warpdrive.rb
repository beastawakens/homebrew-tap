class Warpdrive < Formula
  desc "Moves running coding agents to another machine when you close the lid"
  homepage "https://beastawakens.github.io/warpdrive/"
  url "https://github.com/beastawakens/warpdrive/releases/download/v0.8.0/warpdrive-0.8.0.tar.gz"
  sha256 "9c938cc0dafa7b79f7e635aff341bd9679989e1a97d4a9184d1d094c60d1cd78"
  license :cannot_represent # PolyForm Shield 1.0.0 (LICENSE.md) has no SPDX identifier

  depends_on :macos

  def install
    # Build before bin.install: it moves the script, and app/build.sh reads VERSION from it.
    system "app/build.sh" # needs swiftc from the Xcode Command Line Tools
    prefix.install "build/WarpDrive.app"
    (share/"warpdrive/herdr").install "herdr/warpdrive" # warpdrive herdr-mod install finds it from bin/../share
    bin.install "warpdrive"
  end

  service do
    run opt_prefix/"WarpDrive.app/Contents/MacOS/WarpDrive"
    keep_alive successful_exit: false # as the launchd template: a crash restarts, Quit stays quit
    # launchd gives agents only /usr/bin:/bin:/usr/sbin:/sbin; the app runs warpdrive through PATH.
    environment_variables PATH: std_service_path_env
    log_path var/"log/warpdrive.log"
    error_log_path var/"log/warpdrive.log"
  end

  def caveats
    <<~EOS
      Set up warpdrive once:
        warpdrive init --remote HOST --hc-machine NAME

      Start the menu bar app, and start it at login:
        brew services start warpdrive

      If you installed with install.sh before, remove its launchd agent first,
      or two copies of the app will run:
        ./install.sh --uninstall   (from the folder you installed from)
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/warpdrive --version")
  end
end
