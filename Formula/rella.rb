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
      url "https://github.com/Zovaris/rella/releases/download/v0.3.0/rella-macos-arm64"
      sha256 "902651729095d933120bed266208a7f5c0dfe07988a7c0eb06a27f19b13008f9"
    end
    on_intel do
      url "https://github.com/Zovaris/rella/releases/download/v0.3.0/rella-macos-x64"
      sha256 "1f14dc3b0169a7726b8217d83f1d62a609343b4982fea557cc6767f988c899fe"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Zovaris/rella/releases/download/v0.3.0/rella-linux-arm64"
      sha256 "68d7bf55bc08095af553568ae5ae4cf6ce13a6f408348a9e7a9dc78b25157637"
    end
    on_intel do
      url "https://github.com/Zovaris/rella/releases/download/v0.3.0/rella-linux-x64"
      sha256 "8ddd12599b3e14d3dc71e76622d249bdb4d66fd62dbd8be165f9068a6ebec2b9"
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
