class Rella < Formula
  desc "Scheduled development cache cleanup for Go, Rust, Node, Homebrew and pnpm"
  homepage "https://github.com/Zovaris/rella"
  license "MIT"

  livecheck do
    url :homepage
    strategy :github_latest
  end

  on_macos do
    on_arm do
      url "https://github.com/Zovaris/rella/releases/download/v0.4.1/rella-macos-arm64"
      sha256 "e6ac5d30f05bc2c51b90c9e4efb584309675b344722a0efab76906679b278205"
    end
    on_intel do
      url "https://github.com/Zovaris/rella/releases/download/v0.4.1/rella-macos-x64"
      sha256 "3ed4452e75640f202153f081c5ded2362d93a381b0ad34ac10b7df86857d7901"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Zovaris/rella/releases/download/v0.4.1/rella-linux-arm64"
      sha256 "18adb67b996ce33ea827ee5f511a600bac7dd9e8935bc6d1ab6b1b9669a06f79"
    end
    on_intel do
      url "https://github.com/Zovaris/rella/releases/download/v0.4.1/rella-linux-x64"
      sha256 "b9a575fd6843354c0a1e703718ccce4466598dd19f0fc8e6563e5b57a082206f"
    end
  end

  def install
    # The release pipeline publishes raw binaries (no tarball wrapper); install
    # under the canonical `rella` name regardless of the URL suffix.
    if OS.mac? && Hardware::CPU.arm?
      bin.install "rella-macos-arm64" => "rella"
    elsif OS.mac?
      bin.install "rella-macos-x64" => "rella"
    elsif Hardware::CPU.arm?
      bin.install "rella-linux-arm64" => "rella"
    else
      bin.install "rella-linux-x64" => "rella"
    end

    return unless OS.mac?

    system "codesign", "--force", "--sign", "-", bin/"rella"
    system "xattr", "-cr", bin/"rella"
  end

  def caveats
    return unless OS.mac?

    <<~EOS
      rella is not notarized. If macOS blocks the binary, run:

        codesign --force --sign - #{opt_bin}/rella
        xattr -cr #{opt_bin}/rella
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rella version")
  end
end
