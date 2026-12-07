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
      url "https://github.com/Zovaris/rella/releases/download/v0.2.0/rella-macos-arm64"
      sha256 "19d721f49cd247000f4cfb03cb7b1c2dc4a374aa4e1d69d1699e4a4c09b79a09"
    end
    on_intel do
      url "https://github.com/Zovaris/rella/releases/download/v0.2.0/rella-macos-x64"
      sha256 "8d0478114588b7e22428b2016a39942ce00427d890f29c4d22889783b90bacbf"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Zovaris/rella/releases/download/v0.2.0/rella-linux-arm64"
      sha256 "9cdffe5a0086632b153e046fcb85bffdb857ed4ed968af0d5078c3bf84d9437d"
    end
    on_intel do
      url "https://github.com/Zovaris/rella/releases/download/v0.2.0/rella-linux-x64"
      sha256 "a6341c48991fd180f32be6f4b4ab313a990d8268e99f75c688b1e5510c1187ac"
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
