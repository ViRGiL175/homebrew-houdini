class Houdini < Formula
  desc "Hides the menu bar when the frontmost fullscreen app is playing in Now Playing"
  homepage "https://github.com/ViRGiL175/houdini"
  url "https://github.com/ViRGiL175/houdini/archive/refs/tags/v0.19.2-ax.2.tar.gz"
  version "0.19.2"
  revision 2
  sha256 "1c6b745b54752104453fd59c28d0dde2ffb29eb59b9ced1c4f9af7b2d869554a"
  license "MIT"

  depends_on macos: :sequoia

  def install
    # scripts/build.sh compiles the framework + binary and (via $PREFIX) stages:
    #   #{prefix}/bin/houdini
    #   #{prefix}/libexec/houdini/MediaRemoteAdapter.framework
    #   #{prefix}/libexec/houdini/vendor/
    ENV["PREFIX"] = prefix
    system "./scripts/build.sh"
  end

  # Keep-alive LaunchAgent. Logs go to the macOS unified log under
  # subsystem com.github.mgxv.houdini — stream with `houdini logs`.
  service do
    run opt_bin/"houdini"
    keep_alive true
  end

  def caveats
    <<~EOS
      Manual override
      ---------------------------------------------------------------
      ⌃⌥⌘M flips the menu bar against the daemon's decision until
      the next signal change. See the README for behavior and mode
      differences:

          https://github.com/mgxv/houdini#modes

      After each upgrade, restart the daemon — macOS treats the
      freshly-signed binary as a new identity:

          brew services restart houdini

    EOS
  end

  test do
    assert_match "houdini —", shell_output("#{bin}/houdini help")
  end
end
