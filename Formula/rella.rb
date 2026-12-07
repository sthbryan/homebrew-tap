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
      url "https://github.com/Zovaris/rella/releases/download/v0.1.0/rella-macos-arm64"
      sha256 "fabb158e2433358b72d514c10f686ae52ed6ad9dcf82b3bf46fdf4c54c346b9a"
    end
    on_intel do
      url "https://github.com/Zovaris/rella/releases/download/v0.1.0/rella-macos-x64"
      sha256 "8c616b1018d7799d928ecd9c09a04cd0afefaf1eb4b896b31c9cb8d2191c924a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Zovaris/rella/releases/download/v0.1.0/rella-linux-arm64"
      sha256 "00ba96ca6a78cc240deb96e9f7e14c59a448f67e09b99e70ac45b6d95c90bcfa"
    end
    on_intel do
      url "https://github.com/Zovaris/rella/releases/download/v0.1.0/rella-linux-x64"
      sha256 "9bfd7d156a1da9437dfd1586312463570e0a99d793764c496258d864cef201ff"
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
