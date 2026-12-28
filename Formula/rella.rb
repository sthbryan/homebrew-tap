class Rella < Formula
  desc "Scheduled development cache cleanup for Go, Rust, Node, Homebrew and pnpm"
  homepage "https://github.com/sthbryan/rella"
  license "MIT"

  livecheck do
    url :homepage
    strategy :github_latest
  end

  on_macos do
    on_arm do
      url "https://github.com/sthbryan/rella/releases/download/v0.5.0/rella-macos-arm64"
      sha256 "804fccc17f48d85b6c5ff0bfa97da205947c17a18d27a4c746436c0ead05dfd3"
    end
    on_intel do
      url "https://github.com/sthbryan/rella/releases/download/v0.5.0/rella-macos-x64"
      sha256 "2a79f33041e797d29121f8763deb8a01103b1ba4c6d2aeee38ddb16c669e1a09"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/sthbryan/rella/releases/download/v0.5.0/rella-linux-arm64"
      sha256 "f1c5a8951c0ec39c9810ece3a7c2486f640e8f81616f63c7e2edc5d85c0c5d9e"
    end
    on_intel do
      url "https://github.com/sthbryan/rella/releases/download/v0.5.0/rella-linux-x64"
      sha256 "ee77cf06f43ae6d4ea9982daf59fcfe854199ea82410d24875aaa63f5642d67d"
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
